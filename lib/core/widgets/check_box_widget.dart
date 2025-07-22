import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CheckboxWidget extends StatefulWidget {
  final bool? initialValue;
  final ValueChanged<bool>? onChanged;
  final double borderRadius;
  final double borderWidth;
  final Color borderColor;
  final Color checkColor;
  final Color fillColor;
  final double? size;

  const CheckboxWidget({
    super.key,
    this.initialValue,
    this.onChanged,
    this.borderRadius = 8,
    this.borderWidth = 3,
    this.borderColor = const Color(0xffE21221),
    this.checkColor = Colors.white,
    this.fillColor = const Color(0xffE21221),
    this.size,
  });

  @override
  State<CheckboxWidget> createState() => _CheckboxWidgetState();
}

class _CheckboxWidgetState extends State<CheckboxWidget> {
  late bool _checked;

  @override
  void initState() {
    super.initState();
    _checked = widget.initialValue ?? false;
  }

  void _toggle() {
    setState(() {
      _checked = !_checked;
    });
    widget.onChanged?.call(_checked);
  }

  @override
  Widget build(BuildContext context) {
    final double boxSize = widget.size ?? 24.w;

    return InkWell(
      onTap: _toggle,
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Container(
        width: boxSize,
        height: boxSize,
        decoration: BoxDecoration(
          border: Border.all(
            color: widget.borderColor,
            width: widget.borderWidth,
          ),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          color: _checked ? widget.fillColor : Colors.transparent,
        ),
        child:
            _checked
                ? Icon(
                  Icons.check,
                  size: boxSize * 0.6,
                  color: widget.checkColor,
                )
                : null,
      ),
    );
  }
}
