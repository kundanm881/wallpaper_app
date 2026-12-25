import 'package:get/get.dart';
import 'package:wallpaper/database/model/images_model.dart';
import 'package:wallpaper/database/model/my_fav_images.model.dart';
import 'package:wallpaper/database/sqlite/app_db.dart';

class FavController extends GetxController {
  AppDb? _db;
  List<FavImageModel>? favImages;

  FavController() {
    _getAppDb();
  }

  Future<void> _getAppDb() async {
    _db = await AppDb.init;
    await _getAllImages();
  }

  Future<void> _getAllImages() async {
    final db = _db;
    if (db == null) return;
    final img = await db.getAllFavs();
    favImages = _cnv(img);
    update();
  }

  bool isFav(int? id) {
    if (id == null || favImages == null) return false;
    return favImages!.any((element) => element.id == id);
  }

  int get favCount => favImages?.length ?? 0;

  Future<void> toggleFav(Photos photo) async {
    final id = photo.id;
    if (id == null) return;
    if (isFav(id)) {
      photo.liked = false;
      await removeImage(id: id);
    } else {
      photo.liked = true;
      await addImage(photos: photo);
    }
  }

  Future<void> addImage({required Photos photos}) async {
    _db ??= await AppDb.init;
    await _db!.insertFav(photo: photos);
    await _getAllImages();
  }

  Future<void> removeImage({required int id}) async {
    _db ??= await AppDb.init;
    await _db!.removeFav(id: id);
    await _getAllImages();
  }

  List<FavImageModel> _cnv(dynamic images) {
    final List<FavImageModel> faveimg = [];
    for (final element in images) {
      faveimg.add(FavImageModel.fromJson(element));
    }
    return faveimg;
  }
}
