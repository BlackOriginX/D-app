import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rider_app/common/constants/app_urls.dart';
import 'package:rider_app/common/widgets/t_text.dart';
import 'package:rider_app/driver_features/wallet/screens/money_added_screen.dart';
import 'package:rider_app/service/api_client.dart';

/// Wallet top-up: add-money (order) -> Razorpay checkout -> verify-payment.
///
/// A paid but unverified payment is saved on the phone first, so a network
/// failure after payment is retried the next time the wallet loads.
const _pendingKey = 'wallet_pending_verify';
const _timeout = Duration(seconds: 20);

class _TopUpError implements Exception {
  _TopUpError(this.message, {this.retryable = false});
  final String message;
  final bool retryable;
}

Future<Map<String, dynamic>> _post(String url, Map<String, Object> body) async {
  final int status;
  Map<String, dynamic> json = {};
  try {
    final response = await apiClient
        .post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    status = response.statusCode;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) json = Map<String, dynamic>.from(decoded);
    } catch (_) {}
  } catch (_) {
    throw _TopUpError('Could not reach the server', retryable: true);
  }
  if (status < 200 ||
      status >= 300 ||
      json['success'] == false ||
      json['status'] == 'error') {
    final message = '${json['message'] ?? json['error'] ?? ''}'.trim();
    throw _TopUpError(
      message.isEmpty ? 'Server error ($status)' : message,
      retryable: status >= 500 || status == 401 || status == 429,
    );
  }
  final data = json['data'];
  return data is Map ? Map<String, dynamic>.from(data) : json;
}

/// Opens Razorpay checkout and returns the three values verify-payment needs.
Future<Map<String, String>> _checkout(Map<String, Object> options) async {
  final razorpay = Razorpay();
  final result = Completer<Map<String, String>>();
  razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
    if (result.isCompleted) return;
    result.complete({
      'razorpay_order_id': r.orderId ?? '${options['order_id']}',
      'razorpay_payment_id': r.paymentId ?? '',
      'razorpay_signature': r.signature ?? '',
    });
  });
  razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
    if (result.isCompleted) return;
    result.completeError(_TopUpError('Payment was not completed.'));
  });
  try {
    razorpay.open(options);
    return await result.future;
  } finally {
    razorpay.clear();
  }
}

/// Verifies the saved payment, if any. Returns true when it got verified.
Future<bool> retryPendingTopUp() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_pendingKey);
  if (saved == null) return false;
  try {
    final pending = Map<String, dynamic>.from(jsonDecode(saved) as Map);
    // Another driver logged in on this phone: leave it for its owner.
    if (pending.remove('phone') != prefs.getString('user_phone')) return false;
    await _post(AppUrls.walletVerifyPayment, pending.cast<String, Object>());
    await prefs.remove(_pendingKey);
    return true;
  } on _TopUpError catch (e) {
    // A clear "no" from the server will not change on a retry.
    if (!e.retryable) await prefs.remove(_pendingKey);
    return false;
  } catch (e) {
    debugPrint('[WALLET] pending verify failed: $e');
    return false;
  }
}

/// Runs the whole top-up. [method] is `upi` or `card`.
Future<void> startWalletTopUp(
  BuildContext context, {
  required int amount,
  required String method,
  String? upiId,
  Route<dynamic>? returnFrom,
}) async {
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final addMoneyRoute = returnFrom ?? ModalRoute.of(context);

  // Blocks taps and Back while the payment is in progress.
  final loader = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
  navigator.push(loader);

  var paid = false;
  String? error;
  try {
    final order = await _post(AppUrls.walletAddMoney, {
      'amount': amount,
      'payment_method': method,
    });
    final orderId = '${order['order_id'] ?? ''}';
    final key = '${order['key'] ?? ''}';
    final paise = num.tryParse('${order['amount_paise']}')?.toInt() ?? 0;
    if (orderId.isEmpty || !key.startsWith('rzp_') || paise <= 0) {
      throw _TopUpError('Payment could not be started.');
    }
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('user_phone') ?? '';
    final payment = await _checkout({
      'key': key,
      'order_id': orderId,
      'amount': paise,
      'currency': '${order['currency'] ?? 'INR'}',
      'name': 'Torkk',
      'description': 'Wallet top-up',
      'prefill': <String, String>{
        'contact': phone,
        'method': method,
        'vpa': ?upiId,
      },
    });
    paid = true;
    await prefs.setString(
      _pendingKey,
      jsonEncode({...payment, 'phone': phone}),
    );
    await _post(AppUrls.walletVerifyPayment, payment.cast<String, Object>());
    await prefs.remove(_pendingKey);
  } on _TopUpError catch (e) {
    error = paid
        ? 'Payment received but not confirmed yet. Check your wallet again '
              'shortly; do not pay again.'
        : e.message;
    // Rejected for good by the server: retrying would not help.
    if (paid && !e.retryable) {
      error = 'Payment could not be verified. Please contact support.';
      (await SharedPreferences.getInstance()).remove(_pendingKey);
    }
  } catch (e) {
    debugPrint('[WALLET] top-up failed: $e');
    error = 'Payment could not be completed.';
  }

  if (loader.isActive) navigator.removeRoute(loader);
  if (error != null) {
    messenger.showSnackBar(
      SnackBar(content: TText(error), duration: const Duration(seconds: 6)),
    );
    // After a payment, go back to the wallet so it is not paid twice.
    if (!paid) return;
  }
  if (addMoneyRoute != null && addMoneyRoute.isActive) {
    // Close the UPI screen (if open) and Add Money: back to the wallet.
    navigator.popUntil((route) => route == addMoneyRoute);
    navigator.pop();
  }
  if (error == null) {
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const MoneyAddedScreen()),
    );
  }
}
