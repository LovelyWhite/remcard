import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rem_card/utils/toast_util.dart';

class ErrorUtil {
  static Future<void> reportErrorAndLog(FlutterErrorDetails details) async {
    // Print error to console
    FlutterError.dumpErrorToConsole(details);
    
    final errorMsg = {
      "exception": details.exceptionAsString(),
      "stackTrace": details.stack.toString(),
    };
    
    try {
      // Save error log to file
      final directory = await getExternalStorageDirectory();
      if (directory != null) {
        final remCardDir = Directory('${directory.path}/rem_card');
        if (!await remCardDir.exists()) {
          await remCardDir.create(recursive: true);
        }
        final logFile = File('${remCardDir.path}/error_log.txt');
        final timestamp = DateTime.now().toIso8601String();
        await logFile.writeAsString(
          '$timestamp - 全局异常:\n异常信息: ${errorMsg["exception"]}\n堆栈信息: ${errorMsg["stackTrace"]}\n\n',
          mode: FileMode.append,
        );
      }
      
      // Show error toast to user
      ToastUtil.error('程序出现异常，日志已记录，请点击我的 导出测试数据 发送给开发人员');
    } catch (e) {
      debugPrint('Error logging failed: $e');
    }
  }

  static FlutterErrorDetails makeDetails(Object error, StackTrace stackTrace) {
    return FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'rem_card',
      context: ErrorDescription('全局异常捕获'),
    );
  }
} 