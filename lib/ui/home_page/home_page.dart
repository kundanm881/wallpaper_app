import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kd_utils/api_service/api_enum.dart';
import 'package:wallpaper/controllers/fav_controller/fav_controller.dart';
import 'package:wallpaper/style/app_style.dart';
import 'package:wallpaper/style/app_theme.dart';
import 'package:wallpaper/ui/home_page/controller/home_page.controller.dart';
import 'package:wallpaper/ui/my_favs/my_favs.dart';

import '../wallpaper_view/wallpaper_view_page.dart';
import 'home_page_state.dart';
import 'widgets/drawer.dart';
import 'widgets/image_card_tile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends HomePageState {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: pageScaffoldKey,
      drawer: HomeDrawer(scaffoldKey: pageScaffoldKey),
      body: SafeArea(
        child: GetBuilder<HomePageController>(
          init: homePageController,
          builder: (controller) {
            return RefreshIndicator(
              color: AppColors.accent,
              backgroundColor: AppColors.surfaceElevated,
              onRefresh: () async => controller.loadImage(),
              child: CustomScrollView(
                controller: pageScrollController,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  // Top Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      child: Row(
                        children: [
                          _HeaderIconBtn(
                            icon: Icons.menu_rounded,
                            onTap: () =>
                                pageScaffoldKey.currentState?.openDrawer(),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      'Walls',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.8,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  controller.isSearching
                                      ? 'Results for "${controller.searchQuery}"'
                                      : 'Curated HD wallpapers',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GetBuilder<FavController>(
                            builder: (favController) {
                              final count = favController.favCount;
                              return _FavoritesPill(
                                count: count,
                                onTap: () => Get.to(() => const MyFavPage()),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Search Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _SearchBar(
                        controller: searchController,
                        isSearching: controller.isSearching,
                        onSubmitted: (value) {
                          FocusScope.of(context).unfocus();
                          controller.search(value);
                        },
                        onClear: () {
                          searchController.clear();
                          FocusScope.of(context).unfocus();
                          controller.clearSearch();
                        },
                      ),
                    ),
                  ),

                  // Category Filter Chips
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 60,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        itemCount: HomePageController.categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = HomePageController.categories[index];
                          final isSelected = !controller.isSearching &&
                              controller.selectedCategory == category;
                          return _CategoryChip(
                            label: category,
                            isSelected: isSelected,
                            onTap: () {
                              searchController.clear();
                              FocusScope.of(context).unfocus();
                              controller.selectCategory(category);
                              if (pageScrollController.hasClients) {
                                pageScrollController.animateTo(
                                  0,
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeOutCubic,
                                );
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  // Content Grid / States
                  ..._buildContentSlivers(controller),

                  // Bottom Spacing
                  const SliverToBoxAdapter(child: SizedBox(height: 28)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildContentSlivers(HomePageController controller) {
    if (controller.apiState == ApiState.loading) {
      return [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.62,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _SkeletonCard(index: index),
              childCount: 6,
            ),
          ),
        ),
      ];
    }

    if (controller.apiState == ApiState.error) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _StateMessage(
            icon: Icons.wifi_off_rounded,
            iconColor: AppColors.error,
            title: 'Couldn\'t load wallpapers',
            subtitle: controller.error ?? 'Please check your connection and try again.',
            actionLabel: 'Retry',
            onAction: () => controller.loadImage(),
          ),
        ),
      ];
    }

    final photos = controller.data?.photos ?? [];
    if (photos.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _StateMessage(
            icon: Icons.search_off_rounded,
            iconColor: AppColors.accent,
            title: 'No wallpapers found',
            subtitle: 'Try a different keyword or switch back to Curated.',
            actionLabel: 'Show Curated',
            onAction: () {
              searchController.clear();
              controller.selectCategory('Curated');
            },
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.62,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final item = photos[index];
              final heroTag = 'home_${item.id ?? index}_${item.src?.portrait ?? ''}';
              return GetBuilder<FavController>(
                builder: (favController) {
                  final isFav = favController.isFav(item.id);
                  return ImageCardTile(
                    item: item,
                    isFav: isFav,
                    heroTag: heroTag,
                    onClick: () => Get.to(
                      () => WallPagerView(photo: item, heroTag: heroTag),
                      transition: Transition.fadeIn,
                      duration: const Duration(milliseconds: 240),
                    ),
                    onFavClick: () => controller.likeAndDislike(photos: item),
                  );
                },
              );
            },
            childCount: photos.length,
          ),
        ),
      ),
      if (controller.loadMoreState == ApiState.loading)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            ),
          ),
        )
      else if (controller.loadMoreState == ApiState.error)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Center(
              child: Text(
                controller.loadError ?? 'No more wallpapers',
                style: AppStyle.bodyMuted.copyWith(fontSize: 13),
              ),
            ),
          ),
        ),
    ];
  }
}

class _HeaderIconBtn extends StatelessWidget {
  const _HeaderIconBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Icon(icon, color: AppColors.textPrimary, size: 22),
        ),
      ),
    );
  }
}

class _FavoritesPill extends StatelessWidget {
  const _FavoritesPill({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.favorite_rounded,
                size: 16,
                color: AppColors.favorite,
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatefulWidget {
  const _SearchBar({
    required this.controller,
    required this.isSearching,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool isSearching;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleChange);
  }

  void _handleChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showClear = widget.controller.text.isNotEmpty || widget.isSearching;
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          const Icon(
            Icons.search_rounded,
            color: AppColors.textMuted,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: widget.controller,
              textInputAction: TextInputAction.search,
              onSubmitted: widget.onSubmitted,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
              ),
              cursorColor: AppColors.accent,
              decoration: const InputDecoration(
                hintText: 'Search mountains, neon, minimal...',
                hintStyle: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (showClear)
            IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
              onPressed: widget.onClear,
              tooltip: 'Clear search',
            )
          else
            const SizedBox(width: 10),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: isSelected ? AppStyle.chipActive : AppStyle.chipInactive,
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard({required this.index});

  final int index;

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final base = Color.lerp(
          AppColors.surface,
          AppColors.surfaceElevated,
          t,
        )!;
        return Container(
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border, width: 1),
          ),
        );
      },
    );
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: iconColor.withOpacity(0.28)),
            ),
            child: Icon(icon, color: iconColor, size: 30),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppStyle.bodyMuted,
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: onAction,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
