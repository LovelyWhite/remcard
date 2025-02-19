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
  private static final MainActivity nativeLib = new MainActivity();

  private long initRecognizer(String modelFile) {
    return nativeLib.InitRecognizer(modelFile);
  }

  private void releaseRecognizer(long recognizerLock) {
    if (recognizerLock != 0) {
      nativeLib.ReleaseRecognizer(recognizerLock);
    }
  }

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
    } else if (call.method.equals("initRecognizer")) {
      try {
        String modelFile = AssetHelper.assetFilePath(context, "phonePokerOCR_model.dat");
        long recognizerLock = nativeLib.InitRecognizer(modelFile);
        result.success(recognizerLock);
      } catch (Exception e) {
        result.error("INIT_ERROR", e.getMessage(), null);
      }
    } else if (call.method.equals("releaseRecognizer")) {
      try {
        Long recognizerLock = call.argument("recognizerLock");
        if (recognizerLock == null) {
          result.error("RELEASE_ERROR", "Recognizer lock is null", null);
          return;
        }
        nativeLib.ReleaseRecognizer(recognizerLock);
        result.success(null);
      } catch (Exception e) {
        result.error("RELEASE_ERROR", e.getMessage(), null);
      }
    } else if (call.method.equals("recognizeImage")) {
      try {
        Long recognizerLock = call.argument("recognizerLock");
        if (recognizerLock == null) {
          result.error("RECOGNITION_ERROR", "Recognizer lock is null", null);
          return;
        }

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
        srcBitmap.recycle();
        result.success(recognitionResult);
      } catch (Exception e) {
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
