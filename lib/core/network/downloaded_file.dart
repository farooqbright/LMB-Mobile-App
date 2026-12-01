import 'dart:typed_data';

class DownloadedFile {
  const DownloadedFile({
    required this.bytes,
    required this.filename,
  });

  final Uint8List bytes;
  final String filename;

  static String filenameFrom(String? header, {String fallback = 'document.pdf'}) {
    final value = (header ?? '').trim();
    var name = fallback;
    if (value.isNotEmpty) {
      final utf8Name = RegExp(
        r"filename\*=(?:UTF-8'')?([^;]+)",
        caseSensitive: false,
      ).firstMatch(value);
      final plain = RegExp(
        r'filename="?([^";]+)"?',
        caseSensitive: false,
      ).firstMatch(value);
      final raw = utf8Name?.group(1) ?? plain?.group(1);
      if (raw != null && raw.trim().isNotEmpty) {
        name = Uri.decodeFull(raw.trim());
      }
    }
    return sanitizeFilename(name, fallback: fallback);
  }

  static String sanitizeFilename(String name, {String fallback = 'document.pdf'}) {
    var value = name.trim().replaceAll(RegExp(r'[/\\?%*:|"<>]'), '-');
    if (value.isEmpty) value = fallback;
    if (!value.toLowerCase().endsWith('.pdf')) {
      value = '$value.pdf';
    }
    return value;
  }
}
