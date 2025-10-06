import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io' show Platform;

class PermissionService {
  /// Request storage permission for Android
  static Future<bool> requestStoragePermission() async {
    try {
      print('Requesting storage permission...');
      
      // Check if we're on Android
      if (Platform.isAndroid) {
        print('Running on Android platform');
        
        // Get Android version info
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        print('Android SDK version: ${androidInfo.version.sdkInt}');
        
        // For Android 10+ (SDK 29+), we need to handle scoped storage differently
        if (androidInfo.version.sdkInt >= 29) {
          print('Android 10+ detected (SDK ${androidInfo.version.sdkInt}), using manage external storage permission');
          
          // Check if we have manage external storage permission
          var status = await Permission.manageExternalStorage.status;
          print('Current manage external storage permission status: $status');
          
          // If already granted, return true
          if (status.isGranted) {
            print('Manage external storage permission already granted');
            return true;
          }
          
          // If permanently denied, open app settings
          if (status.isPermanentlyDenied) {
            print('Manage external storage permission permanently denied, opening app settings');
            await openAppSettings();
            return false;
          }
          
          // Request permission
          print('Requesting manage external storage permission from user...');
          status = await Permission.manageExternalStorage.request();
          print('Permission request result: $status');
          
          // If granted, return true
          if (status.isGranted) {
            return true;
          }
          
          // If not granted, try regular storage permission as fallback
          print('Manage external storage permission not granted, trying regular storage permission');
        }
        
        // Check current permission status
        var status = await Permission.storage.status;
        print('Current storage permission status: $status');
        
        // If already granted, return true
        if (status.isGranted) {
          print('Storage permission already granted');
          return true;
        }
        
        // If permanently denied, open app settings
        if (status.isPermanentlyDenied) {
          print('Storage permission permanently denied, opening app settings');
          await openAppSettings();
          return false;
        }
        
        // Request permission
        print('Requesting storage permission from user...');
        status = await Permission.storage.request();
        print('Permission request result: $status');
        
        return status.isGranted;
      }
      
      // For other platforms, return true as no special permission is needed
      print('Not running on Android, no special permission needed');
      return true;
    } catch (e, stackTrace) {
      print('Error in requestStoragePermission: $e');
      print('Stack trace: $stackTrace');
      // In case of any error, we'll try to proceed anyway
      return true;
    }
  }
}