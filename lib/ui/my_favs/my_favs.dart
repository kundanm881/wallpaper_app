import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wallpaper/controllers/fav_controller/fav_controller.dart';
import 'package:wallpaper/database/model/images_model.dart';
import 'package:wallpaper/style/app_style.dart';
import 'package:wallpaper/style/app_theme.dart';

import '../home_page/widgets/image_card_tile.dart';
import '../wallpaper_view/wallpaper_view_page.dart';

class MyFavPage extends StatefulWidget {
  const MyFavPage({super.key});

  @override
  State<MyFavPage> createState() => _MyFavPageState();
}

class _MyFavPageState extends State<MyFavPage> {
  late final FavController favController;

  @override
  void initState() {
    super.initState();
    favController = Get.find<FavController>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GetBuilder<FavController>(
          init: favController,
          builder: (controller) {
            final favs = controller.favImages ?? [];
            return Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Row(
                    children: [
                      Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: () => Get.back(),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: AppColors.textPrimary,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text('Favorites', style: AppStyle.mainAppBar),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: Text(
                          '${favs.length} saved',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: favs.isEmpty
                      ? _EmptyFavorites(onExplore: () => Get.back())
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          physics: const BouncingScrollPhysics(),
                          itemCount: favs.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.62,
                          ),
                          itemBuilder: (context, index) {
                            final item = favs[index];
                            final photo = Photos(
                              id: item.id,
                              width: item.width,
                              height: item.height,
                              url: item.url,
                              avgColor: item.avgColor,
                              photographer: item.photographer,
                              photographerId: item.photographerId,
                              photographerUrl: item.photographerUrl,
                              src: Src(portrait: item.src.portrait),
                              liked: true,
                              alt: item.alt,
                            );
                            final heroTag = 'fav_${item.id}_${item.src.portrait}';

                            return ImageCardTile(
                              item: photo,
                              isFav: true,
                              heroTag: heroTag,
                              onClick: () => Get.to(
                                () => WallPagerView(
                                  photo: photo,
                                  heroTag: heroTag,
                                ),
                                transition: Transition.fadeIn,
                                duration: const Duration(milliseconds: 240),
                              ),
                              onFavClick: () =>
                                  controller.removeImage(id: item.id),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: AppColors.favorite.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.favorite.withOpacity(0.28),
                ),
              ),
              child: const Icon(
                Icons.favorite_border_rounded,
                color: AppColors.favorite,
                size: 34,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No favorites yet',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap the heart on any wallpaper you love to save it here for quick access.',
              textAlign: TextAlign.center,
              style: AppStyle.bodyMuted,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.explore_rounded, size: 18),
              label: const Text('Browse Wallpapers'),
            ),
          ],
        ),
      ),
    );
  }
}
