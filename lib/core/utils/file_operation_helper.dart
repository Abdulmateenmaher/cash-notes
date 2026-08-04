import 'dart:io' show Platform, Directory, File, Process;
import 'dart:convert' show utf8;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

/// Utility class for file operations including opening files and folders
class FileOperationHelper {
  
  /// Open file explorer/manager to the specified directory
  static Future<void> openDirectory(String directoryPath) async {
    try {
      print('Opening directory: $directoryPath');
      
      final directory = Directory(directoryPath);
      if (!await directory.exists()) {
        throw Exception('Directory does not exist: $directoryPath');
      }
      
      if (Platform.isAndroid) {
        await _openAndroidDirectory(directoryPath);
      } else if (Platform.isIOS) {
        await _openIOSDirectory(directoryPath);
      } else {
        await _openDesktopDirectory(directoryPath);
      }
    } catch (e) {
      print('Error opening directory: $e');
      // Show fallback instructions
      _showDirectoryFallbackDialog(directoryPath, e.toString());
    }
  }
  
  /// Open a specific file with default app
  static Future<void> openFile(String filePath) async {
    try {
      print('Opening file: $filePath');
      
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File does not exist: $filePath');
      }
      
      if (Platform.isAndroid) {
        await _openAndroidFile(filePath);
      } else if (Platform.isIOS) {
        await _openIOSFile(filePath);
      } else {
        await _openDesktopFile(filePath);
      }
    } catch (e) {
      print('Error opening file: $e');
      // Show fallback instructions
      _showFileFallbackDialog(filePath, e.toString());
    }
  }
  
  /// Open directory using Android methods
  static Future<void> _openAndroidDirectory(String directoryPath) async {
    try {
      // Method 1: Try to use the system's open command if available
      final result = await Process.run('am', [
        'start',
        '-a',
        'android.intent.action.VIEW',
        '-d',
        'file://$directoryPath',
        '-t',
        'inode/directory'
      ], runInShell: true);
      
      if (result.exitCode == 0) {
        print('Opened directory using Android intent');
        return;
      }
      
      // Method 2: Try to open with a generic file manager intent
      final result2 = await Process.run('am', [
        'start',
        '-a',
        'android.intent.action.VIEW',
        '-d',
        'file://$directoryPath'
      ], runInShell: true);
      
      if (result2.exitCode == 0) {
        print('Opened directory using generic intent');
        return;
      }
      
      // If both methods fail, throw to trigger fallback
      throw Exception('Unable to open directory with Android intents');
      
    } catch (e) {
      print('Android directory opening failed: $e');
      rethrow;
    }
  }
  
  /// Open file using Android methods
  static Future<void> _openAndroidFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File does not exist: $filePath');
      }
      
      final fileExtension = extension(filePath).toLowerCase();
      
      // Determine MIME type
      String mimeType;
      switch (fileExtension) {
        case '.pdf':
          mimeType = 'application/pdf';
          break;
        case '.xlsx':
        case '.xls':
          mimeType = 'application/vnd.ms-excel';
          break;
        case '.csv':
          mimeType = 'text/csv';
          break;
        default:
          mimeType = '*/*';
          break;
      }
      
      // Method 1: Try to open with MIME type intent
      final result = await Process.run('am', [
        'start',
        '-a',
        'android.intent.action.VIEW',
        '-d',
        'file://$filePath',
        '-t',
        mimeType
      ], runInShell: true);
      
      if (result.exitCode == 0) {
        print('Opened file using MIME type intent');
        return;
      }
      
      // Method 2: Try to open with generic VIEW action
      final result2 = await Process.run('am', [
        'start',
        '-a',
        'android.intent.action.VIEW',
        '-d',
        'file://$filePath'
      ], runInShell: true);
      
      if (result2.exitCode == 0) {
        print('Opened file using generic intent');
        return;
      }
      
      // If both methods fail, throw to trigger fallback
      throw Exception('Unable to open file with Android intents');
      
    } catch (e) {
      print('Android file opening failed: $e');
      rethrow;
    }
  }
  
  /// Open directory using iOS methods
  static Future<void> _openIOSDirectory(String directoryPath) async {
    try {
      final directory = Directory(directoryPath);
      if (!await directory.exists()) {
        throw Exception('Directory does not exist: $directoryPath');
      }
      
      // For iOS, we can try to use URL schemes
      // Since we can't directly access the Files app programmatically,
      // we'll try to open the parent directory or provide guidance
      
      // Try to open with a URL scheme
      final url = 'file://$directoryPath';
      final result = await Process.run('open', [url], runInShell: true);
      
      if (result.exitCode == 0) {
        print('Opened directory using iOS URL scheme');
        return;
      }
      
      // If URL scheme fails, throw to trigger fallback
      throw Exception('Unable to open directory with iOS methods');
      
    } catch (e) {
      print('iOS directory opening failed: $e');
      rethrow;
    }
  }
  
  /// Open file using iOS methods
  static Future<void> _openIOSFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File does not exist: $filePath');
      }
      
      // For iOS, try to open the file directly
      final result = await Process.run('open', [filePath], runInShell: true);
      
      if (result.exitCode == 0) {
        print('Opened file using iOS open command');
        return;
      }
      
      // If direct opening fails, throw to trigger fallback
      throw Exception('Unable to open file with iOS methods');
      
    } catch (e) {
      print('iOS file opening failed: $e');
      rethrow;
    }
  }
  
  /// Open directory on desktop platforms
  static Future<void> _openDesktopDirectory(String directoryPath) async {
    final directory = Directory(directoryPath);
    if (!await directory.exists()) {
      throw Exception('Directory does not exist: $directoryPath');
    }
    
    try {
      String command;
      if (Platform.isWindows) {
        command = 'explorer "$directoryPath"';
      } else if (Platform.isMacOS) {
        command = 'open "$directoryPath"';
      } else {
        // Linux
        command = 'xdg-open "$directoryPath"';
      }
      
      // Execute the command
      final parts = command.split(' ');
      final executable = parts[0];
      final arguments = parts.length > 1 ? parts.sublist(1) : <String>[];
      
      await Process.run(executable, arguments);
      print('Opened directory with command: $command');
    } catch (e) {
      print('Desktop directory open failed: $e');
      throw Exception('Unable to automatically open directory. Please navigate to: $directoryPath');
    }
  }
  
  /// Open file on desktop platforms
  static Future<void> _openDesktopFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('File does not exist: $filePath');
    }
    
    try {
      String command;
      if (Platform.isWindows) {
        command = 'start "" "$filePath"';
      } else if (Platform.isMacOS) {
        command = 'open "$filePath"';
      } else {
        // Linux
        command = 'xdg-open "$filePath"';
      }
      
      // Execute the command
      final parts = command.split(' ');
      final executable = parts[0];
      final arguments = parts.length > 1 ? parts.sublist(1) : <String>[];
      
      await Process.run(executable, arguments);
      print('Opened file with command: $command');
    } catch (e) {
      print('Desktop file open failed: $e');
      throw Exception('Unable to automatically open file. Please open with appropriate application: ${basename(filePath)}');
    }
  }
  
  /// Show directory fallback dialog when automatic opening fails
  static void _showDirectoryFallbackDialog(String directoryPath, String error) {
    // This will be handled by the caller to show appropriate UI
    throw Exception('FALLBACK_DIRECTORY_GUIDANCE|$directoryPath|$error');
  }
  
  /// Show file fallback dialog when automatic opening fails
  static void _showFileFallbackDialog(String filePath, String error) {
    final fileName = basename(filePath);
    final fileExtension = extension(filePath).toLowerCase();
    // This will be handled by the caller to show appropriate UI
    throw Exception('FALLBACK_FILE_GUIDANCE|$filePath|$fileName|$fileExtension|$error');
  }
  
  /// Get parent directory path from file path
  static String getDirectoryFromFilePath(String filePath) {
    return dirname(filePath);
  }
  
  /// Get file name from full path
  static String getFileName(String filePath) {
    return basename(filePath);
  }
  
  /// Show success message for file operations
  static void showSuccessMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }
  
  /// Show error message for file operations
  static void showErrorMessage(BuildContext context, String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error: $error'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
      ),
    );
  }
  
  /// Show informational message with directory path and copy functionality
  static void showDirectoryInfoMessage(BuildContext context, String directoryPath) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Files saved to: $directoryPath'),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: 'Copy Path',
          textColor: Colors.white,
          onPressed: () {
            Clipboard.setData(ClipboardData(text: directoryPath));
            showSuccessMessage(context, 'Directory path copied to clipboard');
          },
        ),
      ),
    );
  }
  
  /// Create enhanced export success snackbar with folder and file actions
  static void showExportSuccessSnackbar(BuildContext context, String filePath) {
    final directoryPath = getDirectoryFromFilePath(filePath);
    final fileName = getFileName(filePath);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Export successful!\nFile: $fileName\nLocation: $directoryPath',
          style: const TextStyle(fontSize: 14),
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 10),
        action: SnackBarAction(
          label: 'Open Folder',
          textColor: Colors.white,
          onPressed: () async {
            try {
              await openDirectory(directoryPath);
              showSuccessMessage(context, 'Opening folder...');
            } catch (e) {
              _handleOpenOperationResult(context, e.toString(), 'folder');
            }
          },
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  /// Show export success snackbar with file open action only
  static void showExportSuccessWithFileAction(BuildContext context, String filePath) {
    final fileName = getFileName(filePath);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Export successful!\nFile: $fileName',
          style: const TextStyle(fontSize: 14),
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: 'Open File',
          textColor: Colors.white,
          onPressed: () async {
            try {
              await openFile(filePath);
              showSuccessMessage(context, 'Opening file...');
            } catch (e) {
              _handleOpenOperationResult(context, e.toString(), 'file');
            }
          },
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  /// Show export success snackbar with both folder and file actions
  static void showExportSuccessWithBothActions(BuildContext context, String filePath) {
    final directoryPath = getDirectoryFromFilePath(filePath);
    final fileName = getFileName(filePath);
    
    // Create a snackbar with custom content that includes both actions
    final snackBar = SnackBar(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Export successful!',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text('File: $fileName'),
          const SizedBox(height: 2),
          Text('Location: $directoryPath', style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ],
      ),
      backgroundColor: Colors.green,
      duration: const Duration(seconds: 12),
      behavior: SnackBarBehavior.floating,
      action: SnackBarAction(
        label: 'Actions',
        textColor: Colors.white,
        onPressed: () {
          // Show a dialog with both action options
          _showActionDialog(context, filePath, directoryPath, fileName);
        },
      ),
    );
    
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
  
  /// Handle the result of open operations and provide appropriate feedback
  static void _handleOpenOperationResult(BuildContext context, String error, String operationType) {
    if (error.startsWith('FALLBACK_DIRECTORY_GUIDANCE|')) {
      final parts = error.substring('FALLBACK_DIRECTORY_GUIDANCE|'.length).split('|');
      final directoryPath = parts[0];
      final errorDetails = parts.length > 1 ? parts[1] : '';
      _showDirectoryFallbackDialogUI(context, directoryPath, operationType, errorDetails);
    } else if (error.startsWith('FALLBACK_FILE_GUIDANCE|')) {
      final parts = error.substring('FALLBACK_FILE_GUIDANCE|'.length).split('|');
      if (parts.length >= 3) {
        final filePath = parts[0];
        final fileName = parts[1];
        final fileExtension = parts[2];
        final errorDetails = parts.length > 3 ? parts[3] : '';
        _showFileFallbackDialogUI(context, filePath, fileName, fileExtension, operationType, errorDetails);
      }
    } else {
      // Handle other errors normally
      showErrorMessage(context, error);
    }
  }
  
  /// Show directory fallback dialog when automatic opening fails
  static void _showDirectoryFallbackDialogUI(BuildContext context, String directoryPath, String operationType, String errorDetails) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Open $operationType'.toUpperCase()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Unable to automatically open the folder.',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              if (errorDetails.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Error: $errorDetails', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
              const SizedBox(height: 12),
              const Text('Please manually navigate to:'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  directoryPath,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
              const SizedBox(height: 8),
              if (Platform.isAndroid) ...[
                const Text('💡 On Android: Open your Files app, My Files, or any file manager'),
                const Text('💡 Then navigate to the "Documents" folder and look for "Cash Notes"'),
              ] else if (Platform.isIOS) ...[
                const Text('💡 On iOS: Open the Files app and go to "Browse"'),
                const Text('💡 Look for "Cash Notes" folder in your documents'),
              ] else ...[
                const Text('💡 On desktop: Use your file explorer to navigate to this location'),
              ],
            ],
          ),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copy Path'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: directoryPath));
                Navigator.pop(context);
                showSuccessMessage(context, 'Directory path copied to clipboard');
              },
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
  
  /// Show file fallback dialog when automatic opening fails
  static void _showFileFallbackDialogUI(BuildContext context, String filePath, String fileName, String fileExtension, String operationType, String errorDetails) {
    String appSuggestion;
    
    switch (fileExtension) {
      case '.pdf':
        appSuggestion = 'PDF viewer (Adobe Reader, Google PDF Viewer, Samsung PDF Viewer)';
        break;
      case '.xlsx':
      case '.xls':
        appSuggestion = 'Spreadsheet app (Excel, Google Sheets, WPS Office, Polaris Office)';
        break;
      case '.csv':
        appSuggestion = 'Spreadsheet app (Google Sheets, WPS Office) or text editor';
        break;
      default:
        appSuggestion = 'appropriate app based on file type';
        break;
    }
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Open $operationType'.toUpperCase()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Unable to automatically open the file.',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              if (errorDetails.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Error: $errorDetails', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
              const SizedBox(height: 12),
              Text('File: $fileName'),
              const SizedBox(height: 8),
              Text('Recommended app: $appSuggestion'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  filePath,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 10),
                ),
              ),
              const SizedBox(height: 8),
              const Text('💡 Tip: Copy the file path and use it in your file manager or app chooser'),
            ],
          ),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copy Path'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: filePath));
                Navigator.pop(context);
                showSuccessMessage(context, 'File path copied to clipboard');
              },
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
  
  /// Show action dialog with folder and file options
  static void _showActionDialog(BuildContext context, String filePath, String directoryPath, String fileName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Export Actions'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.folder, color: Colors.blue),
                title: const Text('Open Folder'),
                subtitle: Text(directoryPath),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    await openDirectory(directoryPath);
                    showSuccessMessage(context, 'Opening folder...');
                  } catch (e) {
                    _handleOpenOperationResult(context, e.toString(), 'folder');
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.file_open, color: Colors.orange),
                title: const Text('Open File'),
                subtitle: Text(fileName),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    await openFile(filePath);
                    showSuccessMessage(context, 'Opening file...');
                  } catch (e) {
                    _handleOpenOperationResult(context, e.toString(), 'file');
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy, color: Colors.purple),
                title: const Text('Copy File Path'),
                subtitle: Text(filePath),
                onTap: () async {
                  Navigator.pop(context);
                  await Clipboard.setData(ClipboardData(text: filePath));
                  showSuccessMessage(context, 'File path copied to clipboard');
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}