import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:wallpaper/style/app_theme.dart';

class KFavBtn extends StatelessWidget {
  const KFavBtn({
    super.key,
    required this.onPressed,
    required this.isFav,
    this.size = 34,
    this.iconSize = 17,
  });

  final VoidCallback? onPressed;
  final bool isFav;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: isFav
              ? AppColors.favorite.withOpacity(0.22)
              : AppColors.glassPill,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Container(
              height: size,
              width: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isFav
                      ? AppColors.favorite.withOpacity(0.55)
                      : Colors.white.withOpacity(0.22),
                  width: 1,
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey<bool>(isFav),
                  color: isFav ? AppColors.favorite : Colors.white,
                  size: iconSize,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
