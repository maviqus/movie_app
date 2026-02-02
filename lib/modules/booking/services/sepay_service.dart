import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service để tích hợp thanh toán SePay
class SepayService {
  static const String _apiKey =
      'BNVABSTUD19DELFMAXIWLLX25YYDYTZ6RGBFIOAZECJZ3RFXKVLPQW0MC5GIFMRU';
  static const String _baseUrl = 'https://my.sepay.vn/userapi';

  /// Tạo QR code thanh toán
  /// Trả về URL của QR code hoặc transaction code
  Future<Map<String, dynamic>?> createPayment({
    required int amount,
    required String content, // Nội dung chuyển khoản (booking ID)
    String? accountNumber,
    String? bankCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/createQR'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'amount': amount,
          'content': content,
          if (accountNumber != null) 'accountNumber': accountNumber,
          if (bankCode != null) 'bankCode': bankCode,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'qrUrl': data['qrUrl'], // URL của QR code
          'transactionCode': data['transactionCode'],
          'content': content,
          'amount': amount,
        };
      } else {
        print('Error creating payment: ${response.body}');
        return {'success': false, 'error': 'Không thể tạo mã thanh toán'};
      }
    } catch (e) {
      print('Error creating payment: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Kiểm tra trạng thái thanh toán
  /// Trả về true nếu đã thanh toán thành công
  Future<Map<String, dynamic>> checkPaymentStatus({
    required String content, // Booking ID đã dùng làm content
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/transactions?content=$content'),
        headers: {'Authorization': 'Bearer $_apiKey'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final transactions = data['transactions'] as List;

        if (transactions.isNotEmpty) {
          final latestTransaction = transactions.first;
          return {
            'paid': true,
            'transactionId': latestTransaction['id'],
            'amount': latestTransaction['amount'],
            'paidAt': latestTransaction['created_at'],
          };
        } else {
          return {'paid': false};
        }
      } else {
        print('Error checking payment: ${response.body}');
        return {'paid': false, 'error': 'Không thể kiểm tra thanh toán'};
      }
    } catch (e) {
      print('Error checking payment: $e');
      return {'paid': false, 'error': e.toString()};
    }
  }

  /// Lấy lịch sử giao dịch
  Future<List<Map<String, dynamic>>> getTransactions({int limit = 10}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/transactions?limit=$limit'),
        headers: {'Authorization': 'Bearer $_apiKey'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['transactions'] ?? []);
      } else {
        print('Error getting transactions: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error getting transactions: $e');
      return [];
    }
  }
}
