import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_html/html.dart' as html;
import 'package:file_picker/file_picker.dart';
import 'package:platform/platform.dart';
import 'package:image/image.dart' as img;
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';

import '../../ui/widgets/notifications/app_notification.dart';
import 'image_helper.dart';

/// Converts raw ARGB pixels to (optionally resized) PNG bytes. Top-level so
/// it can run in a background isolate via [compute].
Uint8List _encode32BitPng(
  ({Uint32List pixels, int width, int height, int? exportWidth, int? exportHeight}) args,
) {
  img.Image image = img.Image.fromBytes(
    width: args.width,
    height: args.height,
    bytes: ImageHelper.fixColorChannels(args.pixels).buffer,
    numChannels: 4,
  );
  if (args.exportWidth != null && args.exportHeight != null) {
    image = img.copyResize(
      image,
      width: args.exportWidth!,
      height: args.exportHeight!,
    );
  }
  return Uint8List.fromList(img.encodePng(image));
}

class FileUtils {
  final BuildContext context;

  FileUtils(this.context);

  Future<void> saveJpg(Uint8List bytes) async {
    final img.Image jpgImage = img.decodeImage(bytes)!;
    final jpg = img.encodeJpg(jpgImage, quality: 90);

    final fileName = 'pixelart_${DateTime.now().millisecondsSinceEpoch}.jpg';

    saveImage(jpg, fileName);

    AppNotification.success(
      context,
      'Image saved as $fileName',
    );
  }

  /// Returns false when nothing was written (cancelled dialog, failed save).
  Future<bool> save32Bit(
    Uint32List pixels,
    int width,
    int height, {
    double? exportWidth,
    double? exportHeight,
  }) async {
    final png = await compute(_encode32BitPng, (
      pixels: pixels,
      width: width,
      height: height,
      exportWidth: exportWidth?.toInt(),
      exportHeight: exportHeight?.toInt(),
    ));

    final fileName = 'pixelart_${DateTime.now().millisecondsSinceEpoch}.png';

    final saved = await saveImage(png, fileName);

    AppNotification.success(
      context,
      'Image saved as $fileName',
    );
    return saved;
  }

  Future<bool> save(String name, String contents) async {
    return saveBinaryFile(Uint8List.fromList(utf8.encode(contents)), name);
  }

  Future<bool> saveProjectBytes(String name, Uint8List bytes) async {
    return saveBinaryFile(bytes, name);
  }

  Future<Uint8List?> readProjectFileBytes() async {
    final completer = Completer<Uint8List?>();
    if (kIsWeb) {
      final html.InputElement input = html.document.createElement('input') as html.InputElement
        ..type = 'file'
        ..accept = '.pxv'
        ..style.display = 'none';

      input.onChange.listen((event) {
        final html.File file = input.files!.first;
        final reader = html.FileReader();
        reader.readAsArrayBuffer(file);
        reader.onLoadEnd.listen((event) {
          final result = reader.result;
          if (result is Uint8List) {
            completer.complete(result);
          } else if (result is ByteBuffer) {
            completer.complete(result.asUint8List());
          } else if (result is List<int>) {
            completer.complete(Uint8List.fromList(result));
          } else {
            completer.complete(null);
          }
        });
      });
      html.document.body!.children.add(input);
      input.click();
    } else {
      // 'pxv' has no registered MIME type, so Android's file picker rejects it
      // as a custom filter. Pick any file and validate the extension instead.
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );

      final path = result?.files.single.path;
      if (path == null) {
        completer.complete(null);
      } else if (!path.toLowerCase().endsWith('.pxv')) {
        completer.completeError(
          const FormatException('Please select a .pxv project file.'),
        );
      } else {
        completer.complete(await File(path).readAsBytes());
      }
    }

    return completer.future;
  }

  Future<String?> readProjectFileContents() async {
    final bytes = await readProjectFileBytes();
    if (bytes == null) return null;
    return utf8.decode(bytes, allowMalformed: true);
  }

  /// Picks any file (.pxv, Aseprite or image) and returns its name and bytes.
  /// Extension filtering is left to the caller: 'pxv' has no registered MIME
  /// type, so Android's picker rejects it as a custom filter.
  Future<({String name, Uint8List bytes})?> pickImportableFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: kIsWeb,
    );
    final file = result?.files.single;
    if (file == null) return null;

    final bytes = kIsWeb ? file.bytes : await File(file.path!).readAsBytes();
    if (bytes == null) return null;
    return (name: file.name, bytes: bytes);
  }

  Future<img.Image?> pickImageFile() async {
    final completer = Completer<img.Image?>();

    if (kIsWeb) {
      final html.InputElement input = html.document.createElement('input') as html.InputElement
        ..type = 'file'
        ..accept = 'image/*'
        ..style.display = 'none';

      input.onChange.listen((event) {
        final html.File file = input.files!.first;
        final reader = html.FileReader();
        reader.readAsArrayBuffer(file);
        reader.onLoadEnd.listen((event) {
          final Uint8List bytes = Uint8List.fromList(
            reader.result as List<int>,
          );
          completer.complete(img.decodeImage(bytes));
        });
      });
      html.document.body!.children.add(input);
      input.click();
    } else {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );

      if (result != null) {
        final File file = File(result.files.single.path!);
        final bytes = img.decodeImage(await file.readAsBytes());

        completer.complete(bytes);
      }
    }

    return completer.future;
  }

  /// Returns false when nothing was written (cancelled dialog, failed save).
  Future<bool> saveImage(Uint8List imageData, String fileName) async {
    if (kIsWeb) {
      _downloadFileWeb(imageData, fileName);
      return true;
    } else {
      const platform = LocalPlatform();

      if (platform.isMacOS || platform.isWindows || platform.isLinux) {
        return _saveWithFilePicker(imageData, fileName);
      } else if (platform.isIOS || platform.isAndroid) {
        return _saveToGallery(imageData, fileName);
      } else {
        await _saveToDocuments(imageData, fileName);
        return true;
      }
    }
  }

  /// Saves an arbitrary binary file without routing mobile data through the
  /// image gallery. Use this for archives and other non-image exports.
  /// Returns false when the desktop save dialog is cancelled.
  Future<bool> saveBinaryFile(Uint8List data, String fileName) async {
    if (kIsWeb) {
      _downloadFileWeb(data, fileName);
      return true;
    }

    const platform = LocalPlatform();
    if (platform.isMacOS || platform.isWindows || platform.isLinux) {
      return _saveWithFilePicker(data, fileName);
    } else {
      await _saveToDocuments(data, fileName);
      return true;
    }
  }

  Future<bool> saveUIImage(ui.Image image, String fileName) async {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();

    return saveImage(pngBytes, fileName);
  }

  Future<bool> _saveWithFilePicker(Uint8List jpg, String fileName) async {
    String? outputFile = await FilePicker.platform.saveFile(
      dialogTitle: 'Please select an output file:',
      fileName: fileName,
    );

    if (outputFile == null) {
      return false;
    }

    final File file = File(outputFile);
    await file.writeAsBytes(jpg);
    return true;
  }

  void _downloadFileWeb(Uint8List bytes, String fileName) {
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.document.createElement('a') as html.AnchorElement
      ..href = url
      ..style.display = 'none'
      ..download = fileName;
    html.document.body!.children.add(anchor);
    anchor.click();
    html.document.body!.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
  }

  Future<bool> _saveToGallery(Uint8List jpg, String fileName) async {
    final result = await ImageGallerySaverPlus.saveImage(
      jpg,
      name: fileName,
      quality: 100,
    );
    return result is Map && result['isSuccess'] == true;
  }

  Future<void> _saveToDocuments(Uint8List jpg, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName';
    await File(filePath).writeAsBytes(jpg);
  }
}
