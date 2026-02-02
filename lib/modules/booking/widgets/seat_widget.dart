import 'package:flutter/material.dart';
import 'package:movie_app/modules/booking/models/seat_model.dart';

/// Widget hiển thị một ghế ngồi
class SeatWidget extends StatelessWidget {
  final Seat seat;
  final VoidCallback? onTap;
  final double size;

  const SeatWidget({super.key, required this.seat, this.onTap, this.size = 36});

  Color get _backgroundColor {
    if (seat.isDisabled) return Colors.grey.shade300;

    switch (seat.status) {
      case SeatStatus.available:
        return Colors.white;
      case SeatStatus.selected:
        return const Color(0xffE21221); // Red
      case SeatStatus.locked:
        return Colors.amber;
      case SeatStatus.sold:
        return Colors.grey.shade500;
    }
  }

  Color get _borderColor {
    if (seat.isDisabled) return Colors.grey.shade400;

    switch (seat.type) {
      case SeatType.vip:
        return Colors.orange;
      case SeatType.couple:
        return Colors.pink;
      case SeatType.regular:
        return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: seat.status.isSelectable ? onTap : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: _backgroundColor,
          border: Border.all(
            color: _borderColor,
            width: seat.status == SeatStatus.selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child:
              seat.isDisabled
                  ? const Icon(Icons.close, size: 12, color: Colors.grey)
                  : Text(
                    seat.id, // Show seat ID like "A1", "B2"
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color:
                          seat.status == SeatStatus.selected
                              ? Colors.white
                              : Colors.grey.shade800,
                    ),
                  ),
        ),
      ),
    );
  }
}
