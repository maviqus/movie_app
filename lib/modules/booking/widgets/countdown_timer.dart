import 'package:flutter/material.dart';

/// Widget hiển thị countdown timer cho booking
class CountdownTimer extends StatelessWidget {
  final int remainingSeconds;
  final TextStyle? textStyle;

  const CountdownTimer({
    super.key,
    required this.remainingSeconds,
    this.textStyle,
  });

  String get _formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isUrgent = remainingSeconds < 120; // < 2 phút

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isUrgent ? Colors.red.shade50 : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            color: isUrgent ? Colors.red : Colors.blue,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'Thời gian còn lại:',
            style: TextStyle(
              color: isUrgent ? Colors.red.shade900 : Colors.blue.shade900,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formattedTime,
            style:
                (textStyle ??
                    TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isUrgent ? Colors.red : Colors.blue,
                    )),
          ),
        ],
      ),
    );
  }
}
