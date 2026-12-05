All commands are bash (they work in Git Bash on Windows) and use variables, so you can paste them in order. `jq` is optional; it's only used to pull ids out of responses.

## 0. Variables

```bash
API=http://localhost:8080
CUST_PHONE=9876543210        # existing customer
DRV_PHONE=9123456780         # existing approved driver
OTHER_CUST_PHONE=9000000001  # a second customer, for negative tests
```

## 1. Log in

```bash
# Customer
curl -s -X POST $API/api/auth/send-otp -H 'Content-Type: application/json' \
  -d "{\"phone\":\"$CUST_PHONE\"}"
curl -s -X POST $API/api/auth/verify-otp -H 'Content-Type: application/json' \
  -d "{\"phone\":\"$CUST_PHONE\",\"code\":\"<OTP>\"}"
CUST=<token from response>

# Driver (the OTP is requested through the same send-otp endpoint)
curl -s -X POST $API/api/auth/send-otp -H 'Content-Type: application/json' \
  -d "{\"phone\":\"$DRV_PHONE\"}"
curl -s -X POST $API/api/driver/auth/verify-otp -H 'Content-Type: application/json' \
  -d "{\"phone\":\"$DRV_PHONE\",\"otp\":\"<OTP>\"}"
DRV=<token from response>
```

## 2. Push tokens (so devices ring)

```bash
curl -s -X POST $API/api/notifications/fcm-token -H "Authorization: Bearer $DRV" -H 'Content-Type: application/json' \
  -d "{\"phone\":\"$DRV_PHONE\",\"fcm_token\":\"<driver-device-fcm-token>\",\"type\":\"driver\"}"

curl -s -X POST $API/api/notifications/fcm-token -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' \
  -d "{\"phone\":\"$CUST_PHONE\",\"fcm_token\":\"<customer-device-fcm-token>\",\"type\":\"customer\"}"
```

## 3. Get a ride to `accepted`

The pickup and drop points must be inside an active service area.

```bash
# Driver online + location
curl -s -X POST $API/api/driver/online-status -H "Authorization: Bearer $DRV" -H 'Content-Type: application/json' \
  -d "{\"phone\":\"$DRV_PHONE\",\"is_online\":true}"
curl -s -X POST $API/api/driver/location/update -H "Authorization: Bearer $DRV" -H 'Content-Type: application/json' \
  -d "{\"phone\":\"$DRV_PHONE\",\"latitude\":28.6139,\"longitude\":77.2090}"

# Customer requests + matches
curl -s -X POST $API/api/ride/request -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' \
  -d "{\"phone\":\"$CUST_PHONE\",\"pickup_lat\":28.6139,\"pickup_lng\":77.2090,\"pickup_address\":\"CP\",\"drop_lat\":28.5355,\"drop_lng\":77.3910,\"drop_address\":\"Noida\",\"distance_km\":18,\"vehicle\":\"auto\",\"fare\":250,\"payment_method\":\"cash\",\"for_self\":true}"
RIDE=<ride_id from response>

curl -s -X POST $API/api/ride/match -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' \
  -d "{\"ride_id\":$RIDE}"

# Driver accepts
curl -s -X POST $API/api/driver/ride/accept -H "Authorization: Bearer $DRV" -H 'Content-Type: application/json' \
  -d "{\"ride_id\":$RIDE,\"driver_phone\":\"$DRV_PHONE\"}"
```

## 4. Voice: happy path

```bash
# Customer → driver: initiate (201, status ringing, media present)
curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' \
  -d "{\"booking_type\":\"ride\",\"booking_id\":$RIDE}" | tee /tmp/call.json
CALL=$(jq -r .data.call_id /tmp/call.json)
# Join as the customer: paste .data.media.url + .data.media.token into https://meet.livekit.io (Custom)

# Driver accepts (200, status active, driver media)
curl -s -X POST $API/api/v1/voice/calls/$CALL/accept -H "Authorization: Bearer $DRV"

# Details (either side)
curl -s $API/api/v1/voice/calls/$CALL -H "Authorization: Bearer $CUST"

# Refresh token (caller: ringing/active, callee: active)
curl -s -X POST $API/api/v1/voice/calls/$CALL/token -H "Authorization: Bearer $DRV"

# End (no body = hangup)
curl -s -X POST $API/api/v1/voice/calls/$CALL/end -H "Authorization: Bearer $CUST"
# End with a reason
curl -s -X POST $API/api/v1/voice/calls/$CALL/end -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' \
  -d '{"reason":"connection_lost"}'
# End again → 200, same final state
curl -s -X POST $API/api/v1/voice/calls/$CALL/end -H "Authorization: Bearer $DRV"
```

## 5. Other outcomes

```bash
# Driver → customer
curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $DRV" -H 'Content-Type: application/json' \
  -d "{\"booking_type\":\"ride\",\"booking_id\":$RIDE}"

# Driver → booker on a ride booked for someone else
curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $DRV" -H 'Content-Type: application/json' \
  -d "{\"booking_type\":\"ride\",\"booking_id\":$RIDE,\"recipient\":\"booker\"}"

# Reject (callee only) → declined
CALL=$(curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' \
  -d "{\"booking_type\":\"ride\",\"booking_id\":$RIDE}" | jq -r .data.call_id)
curl -s -X POST $API/api/v1/voice/calls/$CALL/reject -H "Authorization: Bearer $DRV"

# Missed: initiate, wait ~35s, then check → status missed
CALL=$(curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' \
  -d "{\"booking_type\":\"ride\",\"booking_id\":$RIDE}" | jq -r .data.call_id)
sleep 40; curl -s $API/api/v1/voice/calls/$CALL -H "Authorization: Bearer $CUST"

# Caller cancels while ringing → cancelled/caller_cancelled
CALL=$(curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' \
  -d "{\"booking_type\":\"ride\",\"booking_id\":$RIDE}" | jq -r .data.call_id)
curl -s -X POST $API/api/v1/voice/calls/$CALL/end -H "Authorization: Bearer $CUST"

# Parcel call
curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' \
  -d '{"booking_type":"parcel","booking_id":<PARCEL_ID>}'
```

## 6. History

```bash
curl -s "$API/api/v1/voice/calls/history" -H "Authorization: Bearer $CUST"
curl -s "$API/api/v1/voice/calls/history?page=1&limit=5" -H "Authorization: Bearer $CUST"
curl -s "$API/api/v1/voice/calls/history?booking_type=ride&booking_id=$RIDE" -H "Authorization: Bearer $DRV"
curl -s "$API/api/v1/voice/calls/history?status=ended,missed" -H "Authorization: Bearer $CUST"
# 400s
curl -s "$API/api/v1/voice/calls/history?booking_id=$RIDE" -H "Authorization: Bearer $CUST"   # INVALID_BOOKING_FILTER
curl -s "$API/api/v1/voice/calls/history?status=foo" -H "Authorization: Bearer $CUST"          # INVALID_STATUS_FILTER
curl -s "$API/api/v1/voice/calls/history?page=abc" -H "Authorization: Bearer $CUST"            # INVALID_PAGINATION
```

## 7. Negative and authorization checks

```bash
# No token → 401
curl -s -X POST $API/api/v1/voice/calls/initiate -H 'Content-Type: application/json' -d "{\"booking_type\":\"ride\",\"booking_id\":$RIDE}"

# Bad input → 400
curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' -d '{"booking_type":"taxi","booking_id":1}'
curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' -d '{"booking_type":"ride","booking_id":0}'
curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $DRV"  -H 'Content-Type: application/json' -d "{\"booking_type\":\"ride\",\"booking_id\":$RIDE,\"recipient\":\"x\"}"
curl -s -X POST $API/api/v1/voice/calls/$CALL/end -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' -d '{"reason":"max_duration"}'

# Second live call on the same ride → 409 CALL_IN_PROGRESS (run initiate twice)
# Caller tries to accept → 403 NOT_CALLEE
curl -s -X POST $API/api/v1/voice/calls/$CALL/accept -H "Authorization: Bearer $CUST"
# Callee asks for a token before accepting → 409 CALL_NOT_ACTIVE
curl -s -X POST $API/api/v1/voice/calls/$CALL/token -H "Authorization: Bearer $DRV"
# Malformed id → 404
curl -s $API/api/v1/voice/calls/abc -H "Authorization: Bearer $CUST"
# Another customer (log in as OTHER_CUST_PHONE → $OTHER) → 404
curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $OTHER" -H 'Content-Type: application/json' -d "{\"booking_type\":\"ride\",\"booking_id\":$RIDE}"
curl -s $API/api/v1/voice/calls/$CALL -H "Authorization: Bearer $OTHER"

# Wrong method → 405
curl -s $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $CUST"
```

## 8. Booking lifecycle

```bash
# Complete the ride during an active call → call ends within ~5s with booking_closed
curl -s -X POST $API/api/driver/ride/reached-pickup -H "Authorization: Bearer $DRV" -H 'Content-Type: application/json' -d "{\"ride_id\":$RIDE,\"driver_phone\":\"$DRV_PHONE\"}"
curl -s -X POST $API/api/driver/ride/pickup -H "Authorization: Bearer $DRV" -H 'Content-Type: application/json' -d "{\"ride_id\":$RIDE,\"driver_phone\":\"$DRV_PHONE\",\"otp\":\"<pickup_otp>\"}"
curl -s -X POST $API/api/driver/ride/start -H "Authorization: Bearer $DRV" -H 'Content-Type: application/json' -d "{\"ride_id\":$RIDE,\"driver_phone\":\"$DRV_PHONE\"}"
curl -s -X POST $API/api/driver/ride/complete -H "Authorization: Bearer $DRV" -H 'Content-Type: application/json' -d "{\"ride_id\":$RIDE,\"driver_phone\":\"$DRV_PHONE\",\"payment_method\":\"cash\"}"
sleep 6; curl -s $API/api/v1/voice/calls/$CALL -H "Authorization: Bearer $CUST"   # ended / booking_closed

# Customer cancels the ride while a call is ringing → cancelled / booking_closed
curl -s -X POST $API/api/ride/cancel -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' -d "{\"ride_id\":$RIDE,\"reason\":\"test\"}"

# Call on a completed or cancelled ride → 409 BOOKING_NOT_CALLABLE
curl -s -X POST $API/api/v1/voice/calls/initiate -H "Authorization: Bearer $CUST" -H 'Content-Type: application/json' -d "{\"booking_type\":\"ride\",\"booking_id\":$RIDE}"
```

## 9. Webhooks

```bash
# Unsigned → 401 WEBHOOK_UNAUTHORIZED
curl -s -X POST $API/api/v1/voice/webhooks/livekit -H 'Content-Type: application/webhook+json' -d '{"event":"room_finished"}'
# Fake signature → 401
curl -s -X POST $API/api/v1/voice/webhooks/livekit -H 'Authorization: abc.def.ghi' -d '{}'
# Wrong method → 405
curl -s $API/api/v1/voice/webhooks/livekit
```
