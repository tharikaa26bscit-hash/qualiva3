import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class QualivaLogo extends StatelessWidget {
  const QualivaLogo({
    super.key,
    this.size = 76,
    this.inverted = false,
  });

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final Color background = inverted ? Colors.white : AppColors.primary;
    final Color foreground = inverted ? AppColors.primaryDark : Colors.white;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: (inverted ? Colors.black : AppColors.primary)
                .withOpacity(0.18),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Icon(
        Icons.verified_rounded,
        size: size * 0.56,
        color: foreground,
      ),
    );
  }
}
