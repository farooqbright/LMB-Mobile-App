import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/downloaded_file.dart';

abstract class ParentPdfOpener {
  Future<void> open(DownloadedFile file);
}

class FileParentPdfOpener implements ParentPdfOpener {
  const FileParentPdfOpener({
    this.channel = const MethodChannel('com.myskoolix.lmssystem/files'),
  });

  static const documentsFolder = 'Documents/Skoolix';

  final MethodChannel channel;

  @override
  Future<void> open(DownloadedFile file) async {
    try {
      if (Platform.isAndroid) {
        await channel.invokeMethod<String>('savePdfToDocuments', {
          'filename': file.filename,
          'bytes': file.bytes,
        });
        return;
      }

      await _writeLocalPdf(file);
    } on MissingPluginException {
      await _writeLocalPdf(file);
    } on PlatformException catch (error) {
      throw ApiException(
        (error.message ?? '').trim().isNotEmpty
            ? error.message!.trim()
            : AppStrings.downloadFailed,
      );
    }
  }

  Future<void> _writeLocalPdf(DownloadedFile file) async {
    final dir = await _skoolixDocumentsDir();
    var saved = File('${dir.path}/${file.filename}');
    if (saved.existsSync()) {
      final dot = file.filename.lastIndexOf('.');
      final stem = dot > 0 ? file.filename.substring(0, dot) : file.filename;
      final ext = dot > 0 ? file.filename.substring(dot) : '';
      var index = 1;
      do {
        saved = File('${dir.path}/$stem ($index)$ext');
        index++;
      } while (saved.existsSync());
    }
    await saved.writeAsBytes(file.bytes, flush: true);
  }

  Future<Directory> _skoolixDocumentsDir() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/Skoolix');
    await dir.create(recursive: true);
    return dir;
  }
}

Future<void> runParentPdfDownload({
  required BuildContext context,
  required Future<DownloadedFile> Function() download,
  required ParentPdfOpener opener,
  required void Function(bool busy) setBusy,
}) async {
  setBusy(true);
  try {
    final file = await download();
    await opener.open(file);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppStrings.pdfSavedToDocuments}/${file.filename}',
          ),
        ),
      );
    }
  } on ApiException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.downloadFailed)),
      );
    }
  } finally {
    setBusy(false);
  }
}
