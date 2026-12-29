import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:picell/core/services/in_app_review_service.dart';
import 'package:picell/core/utils/file_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeInAppReview implements InAppReview {
  int requests = 0;
  int storeOpens = 0;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> requestReview() async => requests++;

  @override
  Future<void> openStoreListing({String? appStoreId, String? microsoftStoreId}) async => storeOpens++;
}

class _FakeFilePicker extends FilePicker {
  _FakeFilePicker(this.path);

  final String? path;

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async =>
      path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeInAppReview store;
  late InAppReviewService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = _FakeInAppReview();
    service = InAppReviewService(inAppReview: store);
  });

  test('does not ask before a project exists', () async {
    expect(await service.shouldRequestReview(), isFalse);
  });

  test('asks on the first export, then not again on the next one', () async {
    await service.incrementProjectCount();
    expect(await service.shouldRequestReview(), isTrue);

    await service.requestReview();
    expect(await service.shouldRequestReview(), isFalse);
  });

  test('macOS uses the native sheet instead of opening the store', () async {
    await service.requestReview();
    expect(store.requests, 1);
    expect(store.storeOpens, 0);
  }, skip: !Platform.isMacOS);

  group('saveImage reports whether a file was written', () {
    Future<bool?> save(WidgetTester tester, String? path) async {
      FilePicker.platform = _FakeFilePicker(path);
      late BuildContext context;
      await tester.pumpWidget(Builder(builder: (c) {
        context = c;
        return const SizedBox();
      }));
      return tester.runAsync(() => FileUtils(context).saveImage(Uint8List.fromList([1, 2, 3]), 'a.png'));
    }

    testWidgets('false when the dialog is cancelled', (tester) async {
      expect(await save(tester, null), isFalse);
    });

    testWidgets('true when saved', (tester) async {
      final dir = Directory.systemTemp.createTempSync('review_export');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/a.png';
      expect(await save(tester, path), isTrue);
      expect(File(path).lengthSync(), 3);
    });
  }, skip: Platform.isAndroid || Platform.isIOS);
}
