import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wallpaper/controllers/fav_controller/fav_controller.dart';
import 'package:wallpaper/style/app_style.dart';
import 'package:wallpaper/style/app_theme.dart';
import 'package:wallpaper/ui/my_favs/my_favs.dart';

class HomeDrawer extends StatelessWidget {
  const HomeDrawer({
    super.key,
    required this.scaffoldKey,
  });

  final GlobalKey<ScaffoldState> scaffoldKey;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 288,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
          border: Border(
            right: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Branded Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF1F2536),
                        Color(0xFF14161C),
                      ],
                    ),
                    border: Border.all(color: AppColors.borderStrong, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.accent.withOpacity(0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.wallpaper_rounded,
                          color: AppColors.accent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Walls',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Handpicked HD photography powered by Pexels.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),
                const Padding(
                  padding: EdgeInsets.only(left: 6, bottom: 10),
                  child: Text('LIBRARY', style: AppStyle.sectionLabel),
                ),

                _DrawerItem(
                  icon: Icons.explore_rounded,
                  iconColor: AppColors.accent,
                  title: 'Explore',
                  subtitle: 'Curated & search',
                  onTap: () => _closeAndRun(() {}),
                ),
                const SizedBox(height: 8),
                GetBuilder<FavController>(
                  builder: (favController) {
                    final count = favController.favCount;
                    return _DrawerItem(
                      icon: Icons.favorite_rounded,
                      iconColor: AppColors.favorite,
                      title: 'Favorites',
                      subtitle: count == 1 ? '1 saved wallpaper' : '$count saved wallpapers',
                      trailing: count > 0
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.favorite.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.favorite,
                                ),
                              ),
                            )
                          : null,
                      onTap: () => _closeAndRun(
                        () => Get.to(() => const MyFavPage()),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 22),
                const Padding(
                  padding: EdgeInsets.only(left: 6, bottom: 10),
                  child: Text('APP', style: AppStyle.sectionLabel),
                ),

                _DrawerItem(
                  icon: Icons.info_outline_rounded,
                  iconColor: AppColors.textSecondary,
                  title: 'About Walls',
                  subtitle: 'Version 1.0.0',
                  onTap: () => _closeAndRun(() {
                    showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.surfaceElevated,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        title: const Text(
                          'About Walls',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        content: const Text(
                          'A clean wallpaper gallery built with Flutter, GetX, SQLite favorites, and the Pexels API.',
                          style: AppStyle.bodyMuted,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),

                const Spacer(),
                const Divider(),
                const SizedBox(height: 14),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Walls App',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      'v1.0.0',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _closeAndRun(VoidCallback postCallback) {
    if (scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Get.back();
      postCallback();
    }
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceElevated.withOpacity(0.55),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
