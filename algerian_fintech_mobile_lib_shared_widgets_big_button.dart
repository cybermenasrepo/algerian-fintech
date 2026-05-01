import 'package:flutter/material.dart';
import '../../core/constants/rural_theme.dart';

/// Large, accessible button — 64dp height, clear labels, icon-first design.
/// Rural users often navigate by icon before reading text.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.subLabel,
    this.color = RC.green,
    this.textColor = Colors.black,
    this.outlined = false,
    this.isLoading = false,
  });

  final String label;
  final String? subLabel;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final bool outlined;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: subLabel != null ? 72 : kBigTouchTarget,
      child: outlined ? _ghost() : _filled(),
    );
  }

  Widget _filled() => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kButtonRadius)),
          elevation: 0,
        ),
        child: _content(textColor),
      );

  Widget _ghost() => OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: RC.textPrimary,
          side: const BorderSide(color: RC.border2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kButtonRadius)),
        ),
        child: _content(RC.textPrimary),
      );

  Widget _content(Color textCol) {
    if (isLoading) {
      return SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation(textCol),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, color: textCol, size: 22),
          const SizedBox(width: 10),
        ],
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: textCol)),
            if (subLabel != null)
              Text(subLabel!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: textCol.withOpacity(0.7))),
          ],
        ),
      ],
    );
  }
}
