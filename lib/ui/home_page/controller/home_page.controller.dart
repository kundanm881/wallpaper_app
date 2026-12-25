import 'package:get/get.dart';
import 'package:kd_utils/api_service/api_enum.dart';

import '../../../controllers/fav_controller/fav_controller.dart';
import '../../../database/model/images_model.dart';
import '../../../repo/wallpaper_repo.dart';

class HomePageController extends GetxController {
  static const List<String> categories = [
    'Curated',
    'Nature',
    'Minimal',
    'Abstract',
    'Dark',
    'City',
    'Space',
    'Ocean',
  ];

  final FavController favController = Get.find<FavController>();
  ImagesModel? data;
  String? error;
  ApiState apiState = ApiState.loading;
  ApiState? loadMoreState;
  String? loadError;

  String selectedCategory = 'Curated';
  String searchQuery = '';
  bool _isLoadingMore = false;

  bool get isSearching => searchQuery.trim().isNotEmpty;

  Future<void> likeAndDislike({required Photos photos}) async {
    await favController.toggleFav(photos);
  }

  Future<void> selectCategory(String category) async {
    if (selectedCategory == category && !isSearching) return;
    selectedCategory = category;
    searchQuery = '';
    await loadImage();
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    searchQuery = trimmed;
    if (trimmed.isEmpty) {
      selectedCategory = 'Curated';
    }
    await loadImage();
  }

  Future<void> clearSearch() async {
    if (searchQuery.isEmpty) return;
    searchQuery = '';
    selectedCategory = 'Curated';
    await loadImage();
  }

  Future<ImagesModel?> _fetchPage(int page) {
    if (isSearching) {
      return WallPaperRepository.getWallPaparsBySearch(
        query: searchQuery,
        nextPage: page,
      );
    }
    if (selectedCategory != 'Curated') {
      return WallPaperRepository.getWallPaparsBySearch(
        query: selectedCategory.toLowerCase(),
        nextPage: page,
      );
    }
    return WallPaperRepository.getWallpapersByCurated(nextPage: page);
  }

  Future<void> loadImage() async {
    apiState = ApiState.loading;
    loadMoreState = null;
    loadError = null;
    error = null;
    update();

    await _fetchPage(1).then((value) {
      data = value;
      apiState = ApiState.success;
    }).onError((err, stackTrace) {
      error = err.toString();
      apiState = ApiState.error;
    });
    update();
  }

  Future<void> loadMore() async {
    if (data == null || _isLoadingMore || apiState != ApiState.success) return;
    if (data!.nextPage == null) return;

    _isLoadingMore = true;
    loadMoreState = ApiState.loading;
    loadError = null;
    update();

    await _fetchPage((data!.page ?? 1) + 1).then((value) {
      if (value != null && value.photos != null) {
        data?.page = value.page;
        data?.photos?.addAll(value.photos!);
        data?.nextPage = value.nextPage;
      }
      loadMoreState = ApiState.success;
    }).onError((err, stackTrace) {
      loadError = err.toString();
      loadMoreState = ApiState.error;
    });

    _isLoadingMore = false;
    update();
  }
}
