import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wallpaper/style/app_theme.dart';

class AppUtils {
  AppUtils._();

  static void showSnackBar({
    required String message,
    IconData icon = Icons.info_outline_rounded,
    Color iconColor = AppColors.accent,
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
    Get.showSnackbar(
      GetSnackBar(
        messageText: Row(
          children: [
            Icon(icon, color: iconColor, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.surfaceElevated,
        borderColor: AppColors.borderStrong,
        borderWidth: 1,
        borderRadius: 16,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        snackStyle: SnackStyle.FLOATING,
      ),
    );
  }
}
