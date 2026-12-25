import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:wallpaper/style/app_style.dart';
import 'package:wallpaper/style/app_theme.dart';

import '../../../database/model/images_model.dart';
import '../../../database/sqlite/cache_manager_for_img.dart';
import '../../../widgets/btns/k_fav_btn.dart';

class ImageCardTile extends StatefulWidget {
  const ImageCardTile({
    super.key,
    required this.item,
    required this.isFav,
    required this.heroTag,
    this.onClick,
    this.onFavClick,
  });

  final VoidCallback? onClick;
  final VoidCallback? onFavClick;
  final Photos item;
  final bool isFav;
  final String heroTag;

  @override
  State<ImageCardTile> createState() => _ImageCardTileState();
}

class _ImageCardTileState extends State<ImageCardTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final avgColor = AppStyle.parseAvgColor(widget.item.avgColor);
    final imageUrl = widget.item.src?.portrait ?? '';
    final photographer = widget.item.photographer?.trim();
    final hasDimensions =
        (widget.item.width ?? 0) > 0 && (widget.item.height ?? 0) > 0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onClick,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.32),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Avg-color tinted backdrop while image loads
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      avgColor,
                      Color.lerp(avgColor, Colors.black, 0.45) ?? avgColor,
                    ],
                  ),
                ),
              ),
              if (imageUrl.isNotEmpty)
                Hero(
                  tag: widget.heroTag,
                  child: Image(
                    image: CachedNetworkImageProvider(
                      imageUrl,
                      cacheManager: cacheManager(imageUrl),
                    ),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white38,
                        size: 28,
                      ),
                    ),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return AnimatedOpacity(
                          opacity: 1,
                          duration: const Duration(milliseconds: 250),
                          child: child,
                        );
                      }
                      final total = loadingProgress.expectedTotalBytes;
                      final value = total != null && total > 0
                          ? loadingProgress.cumulativeBytesLoaded / total
                          : null;
                      return Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            value: value,
                            color: Colors.white70,
                          ),
                        ),
                      );
                    },
                  ),
                ),

              // Subtle bottom gradient scrim for crisp text legibility
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.55, 1.0],
                      colors: [
                        Color(0x28000000),
                        Colors.transparent,
                        Color(0xCC0B0C0F),
                      ],
                    ),
                  ),
                ),
              ),

              // Favorite button in top-right corner
              Positioned(
                top: 10,
                right: 10,
                child: KFavBtn(
                  isFav: widget.isFav,
                  onPressed: widget.onFavClick,
                ),
              ),

              // Minimal photographer & resolution footer
              if ((photographer != null && photographer.isNotEmpty) ||
                  hasDimensions)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (photographer != null && photographer.isNotEmpty)
                        Text(
                          photographer,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyle.cardTitle,
                        ),
                      if (hasDimensions) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${widget.item.width} × ${widget.item.height}',
                          style: AppStyle.cardMeta,
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
