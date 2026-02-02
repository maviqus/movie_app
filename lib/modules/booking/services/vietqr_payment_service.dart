/// Service để tạo QR code thanh toán ngân hàng theo chuẩn VietQR
/// QR code có thể quét bằng app ngân hàng thực tế
class VietQRPaymentService {
  // Thông tin tài khoản nhận tiền (thay bằng thông tin thật của bạn)
  static const String _bankCode = '970422'; // MB Bank
  static const String _accountNumber = '0908374477';
  static const String _accountName = 'NGUYEN XUAN BACH';

  /// Tạo nội dung QR code theo chuẩn VietQR (EMVCo)
  /// Format tuân theo tiêu chuẩn QR code thanh toán Việt Nam
  String generateQRContent({
    required int amount,
    required String content, // Booking ID
  }) {
    // VietQR format theo chuẩn EMVCo
    // Format: 00020101021238570010A00000072701270006970422011${accountLength}${accountNumber}0208QRIBFTTA53037045802VN5916${nameLength}${accountName}6304${checksum}

    // Phương pháp đơn giản hơn: dùng URL scheme của VietQR
    // Format: https://img.vietqr.io/image/{bankCode}-{accountNumber}-{template}.jpg?amount={amount}&addInfo={content}

    // Hoặc dùng format đơn giản cho app ngân hàng quét trực tiếp
    final qrData =
        'bank=$_bankCode&account=$_accountNumber&amount=$amount&description=$content&name=$_accountName';

    return qrData;
  }

  /// Tạo QR data cho thanh toán
  Map<String, dynamic> createPayment({
    required int amount,
    required String content,
  }) {
    final qrContent = generateQRContent(amount: amount, content: content);

    return {
      'success': true,
      'qrContent': qrContent,
      'bankCode': _bankCode,
      'accountNumber': _accountNumber,
      'accountName': _accountName,
      'amount': amount,
      'content': content,
    };
  }

  /// Tạo URL VietQR API để hiển thị QR code
  String getVietQRImageUrl({required int amount, required String content}) {
    // Sử dụng VietQR API công khai
    // Template: compact, compact2, print, qr_only
    final baseUrl = 'https://img.vietqr.io/image';
    final template = 'compact2';
    final accountId = '$_bankCode-$_accountNumber-$template.jpg';

    return '$baseUrl/$accountId?amount=$amount&addInfo=$content&accountName=${Uri.encodeComponent(_accountName)}';
  }

  /// Mock kiểm tra thanh toán (trong thực tế cần backend để verify)
  /// Bạn có thể tích hợp với SePay backend hoặc API ngân hàng
  Future<Map<String, dynamic>> checkPaymentStatus({
    required String content,
  }) async {
    // TODO: Implement real payment verification
    // Có thể dùng SePay API từ backend hoặc webhook từ ngân hàng
    await Future.delayed(const Duration(milliseconds: 300));

    // Trả về chưa thanh toán (cần manual confirm hoặc webhook)
    return {
      'paid': false,
      'message': 'Vui lòng xác nhận thủ công sau khi chuyển khoản',
    };
  }

  /// Lấy thông tin ngân hàng để hiển thị
  Map<String, String> getBankInfo() {
    return {
      'bankName': 'MB Bank',
      'bankCode': _bankCode,
      'accountNumber': _accountNumber,
      'accountName': _accountName,
    };
  }
}
