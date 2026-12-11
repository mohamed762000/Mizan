import 'dart:typed_data';

import 'package:image_picker/image_picker.dart' show XFile;

import '../../l10n/gen/app_localizations.dart';

/// Why a picked file was refused before it was read.
enum FileProblem { type, size }

class FileRejected implements Exception {
  const FileRejected(this.problem, {this.maxBytes = 0});
  final FileProblem problem;
  final int maxBytes;
  int get maxMegabytes => maxBytes ~/ (1024 * 1024);
  @override
  String toString() => 'FileRejected($problem)';
}

/// Size and type limits for files the person picks (security checklist).
/// Every picked file is checked here before any of it is read into memory.
abstract final class FileLimits {
  static const statementBytes = 10 * 1024 * 1024;
  static const backupBytes = 200 * 1024 * 1024;
  static const imageBytes = 25 * 1024 * 1024;

  static const statementExtensions = {'xlsx', 'csv', 'txt'};
  static const backupExtensions = {'mizanbak'};
  static const imageExtensions = {'jpg', 'jpeg', 'png', 'heic', 'heif', 'webp'};

  /// Throws [FileRejected] unless [name] has one of [extensions] and the
  /// file is at most [maxBytes]. Nothing is read when the check fails.
  static Future<void> check(XFile file, String name, {required Set<String> extensions, required int maxBytes}) async {
    final dot = name.lastIndexOf('.');
    final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
    if (!extensions.contains(ext)) throw const FileRejected(FileProblem.type);
    final size = await file.length();
    if (size <= 0 || size > maxBytes) throw FileRejected(FileProblem.size, maxBytes: maxBytes);
  }

  /// [check], then read the bytes.
  static Future<Uint8List> read(XFile file, String name, {required Set<String> extensions, required int maxBytes}) async {
    await check(file, name, extensions: extensions, maxBytes: maxBytes);
    return file.readAsBytes();
  }

  /// XLSX files are ZIP archives: they start with "PK".
  static bool looksLikeXlsx(Uint8List bytes) => bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;

  /// Text files have no NUL bytes; a binary file renamed to .csv is refused.
  static bool looksLikeText(Uint8List bytes) => !bytes.take(64 * 1024).contains(0);
}

/// The message shown when a picked file is refused.
String fileRejectedText(AppLocalizations l, FileRejected e) => switch (e.problem) {
      FileProblem.type => l.fileWrongType,
      FileProblem.size => l.fileTooBig(e.maxMegabytes),
    };
