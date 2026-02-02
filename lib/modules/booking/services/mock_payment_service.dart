import 'dart:async';

/// Mock Payment Service for web platform
/// Replaces SePay to avoid CORS issues on web
class MockPaymentService {
  /// Tạo QR code thanh toán (mock)
  Future<Map<String, dynamic>?> createPayment({
    required int amount,
    required String content,
    String? accountNumber,
    String? bankCode,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Always return success with mock data
    return {
      'success': true,
      'qrUrl': 'https://via.placeholder.com/300?text=QR+Code+Mock',
      'transactionCode': 'MOCK${DateTime.now().millisecondsSinceEpoch}',
      'content': content,
      'amount': amount,
    };
  }

  /// Kiểm tra trạng thái thanh toán (mock)
  /// Auto-confirm after 3 seconds for testing
  Future<Map<String, dynamic>> checkPaymentStatus({
    required String content,
  }) async {
    // Simulate checking
    await Future.delayed(const Duration(milliseconds: 300));

    // Always return paid for testing
    return {
      'paid': true,
      'transactionId': 'MOCK_TX_${DateTime.now().millisecondsSinceEpoch}',
      'amount': 80000,
      'paidAt': DateTime.now().toIso8601String(),
    };
  }

  /// Lấy lịch sử giao dịch (mock)
  Future<List<Map<String, dynamic>>> getTransactions({int limit = 10}) async {
    return [];
  }
}
