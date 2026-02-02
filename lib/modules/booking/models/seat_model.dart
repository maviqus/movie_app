/// Enum cho loại ghế
enum SeatType {
  regular,
  vip,
  couple;

  String get displayName {
    switch (this) {
      case SeatType.regular:
        return 'Ghế thường';
      case SeatType.vip:
        return 'Ghế VIP';
      case SeatType.couple:
        return 'Ghế đôi';
    }
  }
}

/// Enum cho trạng thái ghế
enum SeatStatus {
  /// Available: chưa ai chọn
  available,

  /// Selected: đang chọn (bởi user hiện tại)
  selected,

  /// Locked: đang giữ bởi user khác
  locked,

  /// Sold: đã bán
  sold;

  /// Cho phép click để chọn/bỏ chọn ghế
  bool get isSelectable =>
      this == SeatStatus.available || this == SeatStatus.selected;
}

/// Model cho ghế ngồi
class Seat {
  final String id; // Ví dụ: "A5"
  final String row; // Ví dụ: "A"
  final int column; // Ví dụ: 5
  final SeatType type;
  final SeatStatus status;
  final int price;
  final bool isDisabled; // Ghế bảo trì/không tồn tại

  Seat({
    required this.id,
    required this.row,
    required this.column,
    required this.type,
    required this.status,
    required this.price,
    this.isDisabled = false,
  });

  Seat copyWith({
    String? id,
    String? row,
    int? column,
    SeatType? type,
    SeatStatus? status,
    int? price,
    bool? isDisabled,
  }) {
    return Seat(
      id: id ?? this.id,
      row: row ?? this.row,
      column: column ?? this.column,
      type: type ?? this.type,
      status: status ?? this.status,
      price: price ?? this.price,
      isDisabled: isDisabled ?? this.isDisabled,
    );
  }
}

/// Model cho thông tin ghế đã chọn trong booking
class BookedSeat {
  final String seatId;
  final String type;
  final int price;

  BookedSeat({required this.seatId, required this.type, required this.price});

  factory BookedSeat.fromJson(Map<String, dynamic> json) {
    return BookedSeat(
      seatId: json['seatId'] ?? '',
      type: json['type'] ?? 'regular',
      price: json['price'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'seatId': seatId, 'type': type, 'price': price};
  }
}
