package com.example.wallpaper

import android.app.WallpaperManager
import android.graphics.BitmapFactory
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.wallpaper/wallpaper"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "setWallpaperFromFile") {
                    val filePath = call.argument<String>("filePath")
                    val location = call.argument<Int>("wallpaperLocation")
                        ?: WallpaperManager.FLAG_SYSTEM
                    if (filePath.isNullOrBlank()) {
                        result.error("INVALID_PATH", "Wallpaper file path is empty", null)
                        return@setMethodCallHandler
                    }
                    Thread {
                        try {
                            val bitmap = BitmapFactory.decodeFile(filePath)
                            if (bitmap == null) {
                                runOnUiThread {
                                    result.error("DECODE_FAILED", "Could not decode image file", null)
                                }
                                return@Thread
                            }
                            val wm = WallpaperManager.getInstance(applicationContext)
                            val applied = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                wm.setBitmap(bitmap, null, false, location) != 0
                            } else {
                                wm.setBitmap(bitmap)
                                true
                            }
                            bitmap.recycle()
                            runOnUiThread { result.success(applied) }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("SET_FAILED", e.message ?: "Failed to set wallpaper", null)
                            }
                        }
                    }.start()
                } else {
                    result.notImplemented()
                }
            }
    }
}
