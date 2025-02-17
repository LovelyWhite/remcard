package com.example.flutter_image_card_info;

import androidx.annotation.NonNull;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;
import com.example.myapplication.MainActivity;

/** FlutterImageCardInfoPlugin */
public class FlutterImageCardInfoPlugin implements FlutterPlugin, MethodCallHandler {
  /// The MethodChannel that will the communication between Flutter and native Android
  ///
  /// This local reference serves to register the plugin with the Flutter Engine and unregister it
  /// when the Flutter Engine is detached from the Activity
  private MethodChannel channel;
  private Context context;
  private long recognizerLock = 0;
  private static final MainActivity nativeLib = new MainActivity();

  @Override
  public void onAttachedToEngine(@NonNull FlutterPluginBinding flutterPluginBinding) {
    try {
      context = flutterPluginBinding.getApplicationContext();
      channel = new MethodChannel(flutterPluginBinding.getBinaryMessenger(), "flutter_image_card_info");
      channel.setMethodCallHandler(this);
    } catch (Exception e) {
      System.err.println("Failed to initialize plugin: " + e);
    }
  }

  @Override
  public void onMethodCall(@NonNull MethodCall call, @NonNull Result result) {
    if (call.method.equals("getPlatformVersion")) {
      result.success("Android " + android.os.Build.VERSION.RELEASE);
    } else if (call.method.equals("recognizeImage")) {
      try {
        String modelFile = AssetHelper.assetFilePath(context, "phonePokerOCR_model.dat");
        recognizerLock = nativeLib.InitRecognizer(modelFile);

        byte[] imageData = call.argument("imageData");
        if (imageData == null) {
          result.error("IMAGE_ERROR", "Image data is null", null);
          return;
        }

        Bitmap srcBitmap = BitmapFactory.decodeByteArray(imageData, 0, imageData.length);
        if (srcBitmap == null) {
          result.error("IMAGE_ERROR", "Failed to decode image data", null);
          return;
        }

        String recognitionResult = nativeLib.RecognizerNativeLibCallByBitmap(srcBitmap, recognizerLock);
        nativeLib.ReleaseRecognizer(recognizerLock);
        srcBitmap.recycle();
        result.success(recognitionResult);
      } catch (Exception e) {
        if (recognizerLock != 0) {
          nativeLib.ReleaseRecognizer(recognizerLock);
        }
        result.error("RECOGNITION_ERROR", e.getMessage(), null);
      }
    } else {
      result.notImplemented();
    }
  }
  @Override
  public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
    channel.setMethodCallHandler(null);
  }
}
