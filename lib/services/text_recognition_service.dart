import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/statement_reader.dart';

/// Reads the text in a photo on the device (v4 phase 7, receipt scan).
/// Implemented with Apple's Vision in the iOS and macOS runners
/// (`TextRecognitionPlugin`). Android's only on-device route is ML Kit,
/// which brings Google's usage logging, so Android, web, Windows and Linux
/// report unavailable and the scan button stays hidden.
abstract class TextRecognitionService {
  Future<bool> isAvailable();

  /// The image's lines, top to bottom, recognized in [languageTags] first;
  /// null when it couldn't be read.
  Future<List<String>?> recognize(String imagePath, List<String> languageTags);

  /// A statement PDF, screenshot or photo as pages of positioned text: a
  /// PDF's own text where it has some, Vision for scanned pages and images,
  /// and both for a page whose own text looked jumbled. A locked PDF is
  /// opened with [password], used once and never kept; without it, or with
  /// a wrong one, it reads as [DocumentRead.locked].
  /// Null when the file can't be read.
  Future<DocumentRead?> readDocument(String path, List<String> languageTags, {String? password});
}

/// A document read by [TextRecognitionService.readDocument].
class DocumentRead {
  final List<DocPage> pages;

  /// The PDF needs its password.
  final bool locked;

  /// Pages past the most read in one go, left out.
  final int pagesNotRead;

  const DocumentRead(this.pages, {this.pagesNotRead = 0}) : locked = false;

  const DocumentRead.locked()
      : pages = const [],
        pagesNotRead = 0,
        locked = true;
}

class NoTextRecognition implements TextRecognitionService {
  const NoTextRecognition();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<List<String>?> recognize(String imagePath, List<String> languageTags) async => null;

  @override
  Future<DocumentRead?> readDocument(String path, List<String> languageTags, {String? password}) async => null;
}

class PlatformTextRecognition implements TextRecognitionService {
  const PlatformTextRecognition();

  static const _channel = MethodChannel('com.devlabtechnologies.qima/text_recognition');

  @override
  Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      return await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      debugPrint('TextRecognition: isAvailable failed: $e');
      return false;
    }
  }

  @override
  Future<List<String>?> recognize(String imagePath, List<String> languageTags) async {
    try {
      return await _channel.invokeListMethod<String>('recognize', {'path': imagePath, 'languages': languageTags});
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('TextRecognition: recognize failed: $e');
      return null;
    }
  }

  @override
  Future<DocumentRead?> readDocument(String path, List<String> languageTags, {String? password}) async {
    try {
      final read = await _channel.invokeMapMethod<Object?, Object?>('readDocument', {
        'path': path,
        'languages': languageTags,
        'password': ?password,
      });
      if (read == null) return null;
      if (read['locked'] == true) return const DocumentRead.locked();
      return DocumentRead([
        for (final p in (read['pages'] as List? ?? const []).whereType<Map<Object?, Object?>>())
          DocPage(
            [for (final t in (p['tokens'] as List? ?? const [])) DocToken.fromJson(t as Map<dynamic, dynamic>)],
            recognized: p['ocr'] is List ? [for (final t in p['ocr'] as List) DocToken.fromJson(t as Map<dynamic, dynamic>)] : null,
          ),
      ], pagesNotRead: (read['pagesNotRead'] as num?)?.toInt() ?? 0);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('TextRecognition: readDocument failed: $e');
      return null;
    }
  }
}

/// A receipt's lines as one line of text for the Add field: blank lines
/// dropped, the rest joined with " · " so each stays a separate phrase for
/// the parser.
String receiptText(List<String> lines) => lines.map((l) => l.trim()).where((l) => l.isNotEmpty).join(' · ');
