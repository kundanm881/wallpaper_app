import 'package:flutter/services.dart';

class WallpaperService {
  WallpaperService._();

  static const int homeScreen = 1;
  static const int lockScreen = 2;
  static const int bothScreens = 3;

  static const MethodChannel _channel =
      MethodChannel('com.example.wallpaper/wallpaper');

  static Future<bool> setWallpaperFromFile(
    String filePath,
    int location,
  ) async {
    final result = await _channel.invokeMethod<bool>(
      'setWallpaperFromFile',
      {
        'filePath': filePath,
        'wallpaperLocation': location,
      },
    );
    return result ?? false;
  }
}
