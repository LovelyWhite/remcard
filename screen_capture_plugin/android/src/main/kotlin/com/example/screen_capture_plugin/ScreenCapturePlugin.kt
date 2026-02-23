package com.example.screen_capture_plugin

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.Surface
import android.view.WindowManager
import androidx.core.app.ActivityCompat.startActivityForResult
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry
import java.io.ByteArrayOutputStream
import android.graphics.Bitmap
import android.graphics.Matrix
import android.graphics.PixelFormat
import android.os.HandlerThread
import android.content.res.Configuration
import kotlin.math.roundToInt

/** ScreenCapturePlugin */
class ScreenCapturePlugin: FlutterPlugin, MethodCallHandler, ActivityAware, PluginRegistry.ActivityResultListener {
  /// The MethodChannel that will the communication between Flutter and native Android
  ///
  /// This local reference serves to register the plugin with the Flutter Engine and unregister it
  /// when the Flutter Engine is detached from the Activity
  private lateinit var channel : MethodChannel
  private lateinit var context: Context
  private var activity: Activity? = null
  private var mediaProjection: MediaProjection? = null
  private var virtualDisplay: VirtualDisplay? = null
  private var imageReader: ImageReader? = null
  private var screenCaptureIntent: Intent? = null
  private var screenWidth: Int = 0
  private var screenHeight: Int = 0
  private var screenDensity: Int = 0
  private var captureHandler: Handler? = null
  private var captureThread: HandlerThread? = null
  private var isCapturing = false
  private var captureInterval: Long = 1000 // Default 1 second
  private var foregroundServiceIntent: Intent? = null
  private var pendingResult: Result? = null
  private var isLandscape: Boolean = false

  private val SCREEN_CAPTURE_REQUEST_CODE = 1000

  // MediaProjection callback
  private val mediaProjectionCallback = object : MediaProjection.Callback() {
    override fun onStop() {
      super.onStop()
      // 停止捕获并释放资源
      if (isCapturing) {
        stopScreenCapture(object : MethodChannel.Result {
          override fun success(result: Any?) {
            // 处理成功
          }
          
          override fun error(code: String, message: String?, details: Any?) {
            // 处理错误
          }
          
          override fun notImplemented() {
            // 处理未实现
          }
        })
      }
    }
  }

  override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    channel = MethodChannel(flutterPluginBinding.binaryMessenger, "screen_capture_plugin")
    channel.setMethodCallHandler(this)
    context = flutterPluginBinding.applicationContext
  }

  override fun onMethodCall(call: MethodCall, result: Result) {
    when (call.method) {
      "startScreenCapture" -> {
        if (isCapturing) {
          result.success(true)
          return
        }
        captureInterval = (call.argument<Double>("interval")!! * 1000).roundToInt().toLong()
        pendingResult = result
        requestScreenCapture()
      }
      "stopScreenCapture" -> {
        stopScreenCapture(result)
      }
      else -> {
        result.notImplemented()
      }
    }
  }

  private fun startForegroundService() {
    foregroundServiceIntent = Intent(context, ScreenCaptureService::class.java)
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
      ContextCompat.startForegroundService(context, foregroundServiceIntent!!)
    } else {
      context.startService(foregroundServiceIntent)
    }
  }

  private fun stopForegroundService() {
    if (foregroundServiceIntent != null) {
      context.stopService(foregroundServiceIntent)
      foregroundServiceIntent = null
    }
  }

  private fun requestScreenCapture() {
    if (activity == null) {
      pendingResult?.error("NO_ACTIVITY", "Activity is not available", null)
      pendingResult = null
      return
    }

    startForegroundService()

    val mediaProjectionManager = context.getSystemService(Context.MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
    val intent = mediaProjectionManager.createScreenCaptureIntent()
    screenCaptureIntent = intent
    startActivityForResult(activity!!, intent, SCREEN_CAPTURE_REQUEST_CODE, null)
  }

  private fun startCapture() {
    if (screenCaptureIntent == null || activity == null) return

    val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    val display = windowManager.defaultDisplay
    
    // 检测当前屏幕方向
    isLandscape = context.resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
    
    // 根据屏幕方向设置宽高
    if (isLandscape) {
      // 横屏模式，确保宽度大于高度
      screenWidth = Math.max(display.width, display.height)
      screenHeight = Math.min(display.width, display.height)
    } else {
      // 竖屏模式，确保高度大于宽度
      screenWidth = Math.min(display.width, display.height)
      screenHeight = Math.max(display.width, display.height)
    }
    
    screenDensity = context.resources.displayMetrics.densityDpi

    val mediaProjectionManager = context.getSystemService(Context.MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
    mediaProjection = mediaProjectionManager.getMediaProjection(Activity.RESULT_OK, screenCaptureIntent!!)

    // 在创建 VirtualDisplay 之前注册 callback
    mediaProjection?.registerCallback(mediaProjectionCallback, null)

    // 创建ImageReader时使用正确的宽高
    imageReader = ImageReader.newInstance(screenWidth, screenHeight, PixelFormat.RGBA_8888, 2)
    
    virtualDisplay = mediaProjection?.createVirtualDisplay(
      "ScreenCapture",
      screenWidth,
      screenHeight,
      screenDensity,
      DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
      imageReader?.surface,
      null,
      null
    )

    captureThread = HandlerThread("ScreenCaptureThread")
    captureThread?.start()
    captureHandler = Handler(captureThread!!.looper)

    isCapturing = true
    startPeriodicCapture()
  }

  private fun startPeriodicCapture() {
    if (!isCapturing) return

    captureHandler?.postDelayed({
      try {
        val image = imageReader?.acquireLatestImage()
        if (image != null) {
          val planes = image.planes
          val buffer = planes[0].buffer
          val pixelStride = planes[0].pixelStride
          val rowStride = planes[0].rowStride
          val rowPadding = rowStride - pixelStride * screenWidth

          // 创建位图
          val bitmap = Bitmap.createBitmap(
            screenWidth + rowPadding / pixelStride,
            screenHeight,
            Bitmap.Config.ARGB_8888
          )
          bitmap.copyPixelsFromBuffer(buffer)
          image.close()

          // 裁剪位图
          val croppedBitmap = Bitmap.createBitmap(bitmap, 0, 0, screenWidth, screenHeight)
          bitmap.recycle()
          
          // 检查当前屏幕方向是否与创建时不同
          val currentOrientation = context.resources.configuration.orientation
          val currentIsLandscape = currentOrientation == Configuration.ORIENTATION_LANDSCAPE
          
          // 如果方向发生变化，重新创建VirtualDisplay
          if (currentIsLandscape != isLandscape) {
            // 停止当前捕获
            virtualDisplay?.release()
            imageReader?.close()
            
            // 重新开始捕获
            startCapture()
            return@postDelayed
          }

          val stream = ByteArrayOutputStream()
          croppedBitmap.compress(Bitmap.CompressFormat.JPEG, 100, stream)
          croppedBitmap.recycle()

          val byteArray = stream.toByteArray()
          
          Handler(Looper.getMainLooper()).post {
            channel.invokeMethod("onScreenCapture", byteArray)
          }
        }
      } catch (e: Exception) {
        e.printStackTrace()
      }
      
      if (isCapturing) {
        startPeriodicCapture()
      }
    }, captureInterval)
  }

  private fun stopScreenCapture(result: Result) {
    isCapturing = false
    captureHandler?.removeCallbacksAndMessages(null)
    captureThread?.quit()
    virtualDisplay?.release()
    imageReader?.close()
    
    // 取消注册 callback
    mediaProjection?.unregisterCallback(mediaProjectionCallback)
    mediaProjection?.stop()
    
    mediaProjection = null
    virtualDisplay = null
    imageReader = null
    captureHandler = null
    captureThread = null
    
    stopForegroundService()
    
    result.success(null)
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setMethodCallHandler(null)
  }

  override fun onAttachedToActivity(binding: ActivityPluginBinding) {
    activity = binding.activity
    binding.addActivityResultListener(this)
  }

  override fun onDetachedFromActivityForConfigChanges() {
    activity = null
  }

  override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
    activity = binding.activity
    binding.addActivityResultListener(this)
  }

  override fun onDetachedFromActivity() {
    activity = null
  }

  override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
    if (requestCode == SCREEN_CAPTURE_REQUEST_CODE) {
      if (resultCode == Activity.RESULT_OK && data != null) {
        screenCaptureIntent = data
        startCapture()
        pendingResult?.success(true)
      } else {
        stopForegroundService()
        pendingResult?.success(false)
      }
      pendingResult = null
      return true
    }
    return false
  }
}
