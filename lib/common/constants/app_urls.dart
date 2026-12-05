/// Centralized repository of all API and external URLs used in the application.
class AppUrls {
  AppUrls._();

  // ---------------------------------------------------------------------------
  // Base Configurations
  // ---------------------------------------------------------------------------
  // HTTPS: Apple and Google both prefer it, and plain http to an IP address
  // can get an app questioned in review. The old address (same backend) is
  // kept below in case it is needed again:
  // static const String baseUrl = 'http://3.110.156.16:8080';
  static const String baseUrl = 'https://api.torkk.in';
  static const String apiBase = '$baseUrl/api';

  /// Converts the HTTP/HTTPS [baseUrl] to WS/WSS format for WebSocket connections.
  /// The chat WebSocket stays on the old address: it is not confirmed that the
  /// https domain forwards WebSockets.
  static String get wsBase => 'ws://3.110.156.16:8080';

  /// Gemini API Key passed via `--dart-define=GEMINI_API_KEY=...`
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

  // ---------------------------------------------------------------------------
  // ONBOARDING APIs (login, KYC, vehicle, bank, face, profile submission)
  // Every call to these URLs prints before/after lines starting with
  // `ONB_API` (see service/onboarding_api_log.dart). Filter the console by it.
  // ---------------------------------------------------------------------------

  // 1. Login (OTP)
  static const String sendOtp = '$apiBase/auth/send-otp';
  static const String verifyOtp = '$apiBase/driver/auth/verify-otp';

  // 2. Vehicle type selection
  static const String updateVehicleType = '$apiBase/driver/update-vehicle';

  // 3. KYC: Aadhaar + PAN, DigiLocker, Driving Licence, Vehicle RC
  static const String verifyAadhaar = '$apiBase/driver/verify-aadhaar';
  static const String digilockerStart = '$apiBase/kyc/driver/digilocker/start';
  static const String digilockerDownload =
      '$apiBase/kyc/driver/digilocker/fetch';
  static const String verifyDl = '$apiBase/driver/verify-dl';
  static const String verifyRc = '$apiBase/driver/verify-rc';

  // 4. KYC: Vehicle photos and insurance
  static const String vehicleInfo = '$apiBase/driver/vehicle/info';
  static const String vehiclePhotos = '$apiBase/driver/vehicle/photos';
  static String vehiclePhotoReplace(String type) =>
      '$vehiclePhotos/${Uri.encodeComponent(type)}';
  static const String vehicleInsurance = '$apiBase/driver/vehicle/insurance';

  // 5. KYC: Face verification
  static const String kycLiveness = '$apiBase/kyc/liveness';

  // 6. KYC: Bank details
  static const String bankDetails = '$apiBase/driver/bank-details';
  static const String findIfsc = '$apiBase/bank/find-ifsc';

  // 7. Profile review and submission
  static const String driverRegister = '$apiBase/driver/register';
  static const String updateProfile = '$apiBase/driver/profile';
  static const String uploadProfilePhoto = '$apiBase/driver/upload-photo';

  // ---------------------------------------------------------------------------
  // Service Area (Delhi NCR launch)
  // ---------------------------------------------------------------------------
  // Service-area check (Delhi NCR launch) and the "Notify me" sign-up.
  static const String locationCheck = '$baseUrl/api/v1/location/check';
  static const String locationNotifyMe = '$baseUrl/api/v1/location/notify-me';

  // ---------------------------------------------------------------------------
  // Driver Registration & Profile Endpoints
  // ---------------------------------------------------------------------------
  static const String driverSchedule = '$apiBase/driver/schedule';

  static const String chatStart = '$apiBase/chat/start';
  static const String chatMessage = '$apiBase/chat/message';
  static String chatHistory(String conversationId) =>
      '$apiBase/chat/${Uri.encodeComponent(conversationId)}/history';
  static const String updateContact = '$apiBase/driver/profile/contact';
  static const String updateLocation = '$apiBase/driver/update-location';
  static const String onlineStatus = '$apiBase/driver/online-status';
  static const String reportIssue = '$apiBase/driver/report-issue';

  // Emergency contacts
  static String emergencyContacts(String phone) =>
      '$apiBase/user/emergency-contacts?phone=${Uri.encodeComponent(phone)}';
  static const String saveEmergencyContacts =
      '$apiBase/user/emergency-contacts/save';

  // Coins
  static const String coinsAccount = '$apiBase/coins/account';
  static String coinsLedger(String type, {int limit = 20}) =>
      '$apiBase/coins/ledger?type=${Uri.encodeComponent(type)}&limit=$limit';
  static const String coinsEarningRules = '$apiBase/driver/coins/earning-rules';
  static const String coinsMilestones = '$apiBase/driver/coins/milestones';
  static const String coinsDailyMissions =
      '$apiBase/driver/coins/daily-missions';
  static const String scratchCardAvailable =
      '$apiBase/coins/scratch-cards/available';
  static String scratchCardClaim(String cardId) =>
      '$apiBase/coins/scratch-cards/${Uri.encodeComponent(cardId)}/claim';

  // SOS
  static const String sosStart = '$apiBase/safety/sos';
  static const String sosStop = '$apiBase/safety/stop-sos';

  // Support tickets
  static const String supportCategories = '$apiBase/driver/support/categories';
  static String supportProblems(String categoryId) =>
      '$supportCategories/${Uri.encodeComponent(categoryId)}/problems';
  static const String supportTickets = '$apiBase/support/tickets';
  static String supportTicket(String ticketId) =>
      '$supportTickets/${Uri.encodeComponent(ticketId)}';
  static String supportTicketFollowUp(String ticketId) =>
      '${supportTicket(ticketId)}/follow-up';
  static String supportTicketReopen(String ticketId) =>
      '${supportTicket(ticketId)}/reopen';

  static String driverProfile(String phone) =>
      '$apiBase/driver/profile?phone=${Uri.encodeComponent(phone)}';

  static const String payoutSummary = '$apiBase/driver/payouts/summary';
  static const String voiceCalls = '$apiBase/v1/voice/calls';
  static String voiceCall(String callId, [String action = '']) =>
      '$voiceCalls/${Uri.encodeComponent(callId)}'
      '${action.isEmpty ? '' : '/$action'}';
  static const String walletAddMoney = '$apiBase/driver/wallet/add-money';
  static const String walletVerifyPayment =
      '$apiBase/driver/wallet/verify-payment';
  static const String walletWithdraw = '$apiBase/driver/wallet/withdraw';
  static const String walletWithdrawals = '$apiBase/driver/wallet/withdrawals';

  /// Paged statement; [from] / [to] are yyyy-mm-dd and optional.
  static String walletTransactions({
    int limit = 20,
    int offset = 0,
    String? from,
    String? to,
  }) {
    final q = StringBuffer('limit=$limit&offset=$offset');
    if (from != null && from.isNotEmpty) q.write('&from=$from');
    if (to != null && to.isNotEmpty) q.write('&to=$to');
    return '$apiBase/driver/wallet/transactions?$q';
  }

  /// GET: available balance (older endpoint). Driver comes from the token.
  static const String walletBalance = '$apiBase/driver/wallet/balance';

  static String driverWallet(String phone) =>
      '$apiBase/driver/wallet?phone=${Uri.encodeComponent(phone)}';

  static String driverEarnings(String phone) =>
      '$apiBase/driver/earnings?phone=${Uri.encodeComponent(phone)}';

  static String driverTrips(String phone) =>
      '$apiBase/driver/trips?phone=${Uri.encodeComponent(phone)}';

  /// `type`: current | completed | cancelled | scheduled.
  static String driverOrders({required String type}) =>
      '$apiBase/driver/orders?type=${Uri.encodeComponent(type)}';

  /// `type`: ride | parcel.
  static String driverOrderDetail({required Object id, required String type}) =>
      '$apiBase/driver/orders/${Uri.encodeComponent(id.toString())}?type=${Uri.encodeComponent(type)}';

  static String transactionDetails(String transactionId) =>
      '$apiBase/driver/wallet/transactions/${Uri.encodeComponent(transactionId)}';

  static String transactionHistory(String phone) =>
      '$apiBase/driver/wallet/transactions?phone=${Uri.encodeComponent(phone)}';

  // ---------------------------------------------------------------------------
  // Ride Management Endpoints
  // ---------------------------------------------------------------------------
  static const String acceptRide = '$apiBase/driver/accept-ride';
  static const String startRide = '$apiBase/driver/start-ride';
  static const String pickupCustomer = '$apiBase/driver/pickup-customer';
  static const String completeRide = '$apiBase/driver/complete-ride';
  static const String deleteAccount = '$apiBase/driver/account';
  static const String cancelRide = '$apiBase/driver/cancel-ride';
  static const String reached = '$apiBase/driver/reached';
  static const String setPaymentMethod = '$apiBase/driver/set-payment-method';

  /// The server creates the UPI QR (Razorpay) for a ride: POST {"ride_id": 123}.
  static const String paymentQr = 'https://api.torkk.in/api/ride/payment/qr';

  static String activeRides({required String driverPhone, String city = ''}) {
    if (city.isEmpty) {
      return '$apiBase/driver/rides/active?driver_phone=${Uri.encodeComponent(driverPhone)}';
    }
    return '$apiBase/driver/rides/active?driver_phone=${Uri.encodeComponent(driverPhone)}&city=${Uri.encodeComponent(city)}';
  }

  static String rideDetail({
    required int rideId,
    required String driverPhone,
  }) =>
      '$apiBase/driver/ride?ride_id=$rideId&driver_phone=${Uri.encodeComponent(driverPhone)}';

  // ---------------------------------------------------------------------------
  // FCM & Push Notifications
  // ---------------------------------------------------------------------------
  /// POST {fcm_token, type}. The driver is identified by the Bearer token.
  static const String fcmToken = '$apiBase/notifications/fcm-token';

  // Driver notifications (list, read state and preferences).
  static const String notificationPreferences =
      '$apiBase/driver/notification-preferences';
  static String driverNotifications({int page = 1, int limit = 20}) =>
      '$apiBase/driver/notifications?page=$page&limit=$limit';
  static String notificationRead(String id) =>
      '$apiBase/driver/notifications/${Uri.encodeComponent(id)}/read';

  // ---------------------------------------------------------------------------
  // Realtime WebSocket Endpoints
  // ---------------------------------------------------------------------------
  static String chatWebSocket({required String phone, String rideId = '0'}) =>
      '$wsBase/ws/chat?phone=${Uri.encodeComponent(phone)}&ride_id=$rideId';

  // ---------------------------------------------------------------------------
  // Third-Party & External Services
  // ---------------------------------------------------------------------------
  static String geminiGenerateContent(String apiKey) =>
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent?key=$apiKey';

  static String googleReverseGeocode({
    required double lat,
    required double lng,
    required String apiKey,
  }) =>
      'https://maps.googleapis.com/maps/api/geocode/json'
      '?latlng=$lat,$lng&key=$apiKey';

  static String googleDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
    required String apiKey,
  }) =>
      'https://maps.googleapis.com/maps/api/directions/json'
      '?origin=$originLat,$originLng'
      '&destination=$destLat,$destLng'
      '&mode=driving'
      '&key=$apiKey';

  static String osrmRoute({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) =>
      'https://router.project-osrm.org/route/v1/driving/'
      '$originLng,$originLat;'
      '$destLng,$destLat'
      '?overview=full&geometries=polyline';

  static String googleMapsNavigation({
    required double destLat,
    required double destLng,
  }) =>
      'https://www.google.com/maps/dir/?api=1&destination=$destLat,$destLng&travelmode=driving';

  static String googleMapsSearch({required double lat, required double lng}) =>
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

  static String upiQrCode({
    required String upiAddress,
    required String customerName,
    required dynamic amount,
  }) =>
      'https://api.qrserver.com/v1/create-qr-code/?size=250x250&data=upi://pay?pa=$upiAddress&pn=${Uri.encodeComponent(customerName)}&am=$amount&cu=INR';
}

/// Alias for developers preferring `ApiUrls`
typedef ApiUrls = AppUrls;
