import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_wallpaper_manager/flutter_wallpaper_manager.dart';
import 'package:get/get.dart';
import 'package:wallpaper/database/network/api/app_api.dart';
import 'package:wallpaper/style/app_style.dart';
import 'package:wallpaper/style/app_theme.dart';
import 'package:wallpaper/utils/apputils.dart';
import 'package:wallpaper/widgets/btns/k_fav_btn.dart';

import '../../controllers/fav_controller/fav_controller.dart';
import '../../database/model/images_model.dart';
import '../../database/sqlite/cache_manager_for_img.dart';

class WallPagerView extends StatefulWidget {
  const WallPagerView({
    super.key,
    required this.photo,
    this.heroTag,
  });

  final Photos photo;
  final String? heroTag;

  @override
  State<WallPagerView> createState() => _WallPagerViewState();
}

class _WallPagerViewState extends State<WallPagerView> {
  late final FavController favController;
  bool _showControls = true;
  bool _isApplying = false;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    favController = Get.find<FavController>();
  }

  Future<void> _downloadWallpaper() async {
    final url = widget.photo.src?.portrait;
    if (url == null || url.isEmpty || _isDownloading) return;

    setState(() => _isDownloading = true);
    try {
      final file = await AppApi2().downloadImage(url: url);
      AppUtils.showSnackBar(
        message: 'Saved to ${file.path.split('/').last}',
        icon: Icons.check_circle_rounded,
        iconColor: AppColors.success,
      );
    } catch (error) {
      AppUtils.showSnackBar(
        message: error.toString(),
        icon: Icons.error_outline_rounded,
        iconColor: AppColors.error,
      );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  Future<void> _applyWallpaper(int location, String label) async {
    final url = widget.photo.src?.portrait;
    if (url == null || url.isEmpty || _isApplying) return;

    setState(() => _isApplying = true);
    try {
      final file = await AppApi2().downloadImage(url: url);
      final ok = await WallpaperManager.setWallpaperFromFile(
        file.path,
        location,
      );
      if (ok) {
        AppUtils.showSnackBar(
          message: 'Applied to $label',
          icon: Icons.wallpaper_rounded,
          iconColor: AppColors.success,
        );
      } else {
        AppUtils.showSnackBar(
          message: 'Could not set wallpaper',
          icon: Icons.error_outline_rounded,
          iconColor: AppColors.error,
        );
      }
    } catch (error) {
      AppUtils.showSnackBar(
        message: error.toString(),
        icon: Icons.error_outline_rounded,
        iconColor: AppColors.error,
      );
    } finally {
      if (mounted) setState(() => _isApplying = false);
    }
  }

  void _openApplySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Set Wallpaper',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Choose where you want to apply this wallpaper.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              _ApplyOptionTile(
                icon: Icons.home_rounded,
                title: 'Home screen',
                subtitle: 'Set as your main background',
                onTap: () {
                  Navigator.of(ctx).pop();
                  _applyWallpaper(WallpaperManager.HOME_SCREEN, 'Home screen');
                },
              ),
              const SizedBox(height: 10),
              _ApplyOptionTile(
                icon: Icons.lock_rounded,
                title: 'Lock screen',
                subtitle: 'Show on your locked display',
                onTap: () {
                  Navigator.of(ctx).pop();
                  _applyWallpaper(WallpaperManager.LOCK_SCREEN, 'Lock screen');
                },
              ),
              const SizedBox(height: 10),
              _ApplyOptionTile(
                icon: Icons.smartphone_rounded,
                title: 'Both screens',
                subtitle: 'Apply to home and lock screens',
                onTap: () {
                  Navigator.of(ctx).pop();
                  _applyWallpaper(WallpaperManager.BOTH_SCREEN, 'both screens');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openInfoSheet() {
    final photo = widget.photo;
    final avgColor = AppStyle.parseAvgColor(photo.avgColor);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Wallpaper Details',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _InfoRow(
                label: 'Photographer',
                value: photo.photographer?.isNotEmpty == true
                    ? photo.photographer!
                    : 'Unknown',
              ),
              const SizedBox(height: 12),
              _InfoRow(
                label: 'Resolution',
                value: (photo.width != null && photo.height != null)
                    ? '${photo.width} × ${photo.height} px'
                    : 'HD',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const SizedBox(
                    width: 110,
                    child: Text(
                      'Color tone',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: avgColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white30),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    photo.avgColor ?? '—',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              if (photo.alt != null && photo.alt!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                _InfoRow(label: 'Caption', value: photo.alt!.trim()),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photo;
    final avgColor = AppStyle.parseAvgColor(photo.avgColor);
    final imageUrl = photo.src?.portrait ?? '';
    final heroTag = widget.heroTag ?? imageUrl;
    final caption = (photo.alt != null && photo.alt!.trim().isNotEmpty)
        ? photo.alt!.trim()
        : (photo.photographer ?? 'Wallpaper');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => setState(() => _showControls = !_showControls),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed Wallpaper Image
            Container(
              color: avgColor,
              child: imageUrl.isNotEmpty
                  ? Hero(
                      tag: heroTag,
                      child: Image(
                        image: CachedNetworkImageProvider(
                          imageUrl,
                          cacheManager: cacheManager(imageUrl),
                        ),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white54,
                            size: 40,
                          ),
                        ),
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          final total = loadingProgress.expectedTotalBytes;
                          final value = total != null && total > 0
                              ? loadingProgress.cumulativeBytesLoaded / total
                              : null;
                          return Center(
                            child: CircularProgressIndicator(
                              value: value,
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          );
                        },
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // Top & bottom scrims when controls are visible
            AnimatedOpacity(
              opacity: _showControls ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              child: IgnorePointer(
                ignoring: true,
                child: Column(
                  children: [
                    Container(
                      height: 150,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xAA000000), Colors.transparent],
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      height: 220,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Color(0xDD0B0C0F), Colors.transparent],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Top Floating Bar
            AnimatedPositioned(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              top: _showControls ? MediaQuery.of(context).padding.top + 10 : -80,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  _GlassCircleBtn(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Get.back(),
                  ),
                  const Spacer(),
                  _GlassCircleBtn(
                    icon: Icons.info_outline_rounded,
                    onTap: _openInfoSheet,
                  ),
                  const SizedBox(width: 10),
                  GetBuilder<FavController>(
                    init: favController,
                    builder: (controller) {
                      final isFav = controller.isFav(photo.id);
                      return KFavBtn(
                        isFav: isFav,
                        size: 42,
                        iconSize: 20,
                        onPressed: () => controller.toggleFav(photo),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Bottom Floating Glass Dock
            AnimatedPositioned(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              bottom:
                  _showControls ? MediaQuery.of(context).padding.bottom + 18 : -180,
              left: 16,
              right: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.glassFill,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: AppColors.borderStrong,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    caption,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.3,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    photo.photographer?.isNotEmpty == true
                                        ? 'Photo by ${photo.photographer}'
                                        : 'Pexels curated',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (photo.width != null && photo.height != null)
                              Container(
                                margin: const EdgeInsets.only(left: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  '${photo.width}×${photo.height}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            // Save / Download Button
                            Material(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(100),
                              child: InkWell(
                                onTap: _isDownloading ? null : _downloadWallpaper,
                                borderRadius: BorderRadius.circular(100),
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.borderStrong,
                                    ),
                                  ),
                                  child: Center(
                                    child: _isDownloading
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.download_rounded,
                                            color: AppColors.textPrimary,
                                            size: 22,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Apply Wallpaper Primary Pill
                            Expanded(
                              child: SizedBox(
                                height: 50,
                                child: ElevatedButton.icon(
                                  onPressed: _isApplying ? null : _openApplySheet,
                                  icon: _isApplying
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: AppColors.primaryDark,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.wallpaper_rounded,
                                          size: 19,
                                        ),
                                  label: Text(
                                    _isApplying ? 'Applying...' : 'Apply Wallpaper',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassCircleBtn extends StatelessWidget {
  const _GlassCircleBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: AppColors.glassPill,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.22),
                  width: 1,
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}

class _ApplyOptionTile extends StatelessWidget {
  const _ApplyOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: AppColors.accent, size: 21),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
