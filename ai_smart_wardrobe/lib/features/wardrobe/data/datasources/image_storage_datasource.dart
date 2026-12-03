import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/error/exceptions.dart';

/// Saves clothing photos and reads them back.
///
/// Mobile: JPEG files in the app's documents folder. Web: a `data:` URI kept
/// with the item (fine for a handful of photos; move to cloud storage later).
abstract class ImageStorageDataSource {
  Future<String> store(Uint8List bytes);

  Future<Uint8List> read(String imagePath);
}

class ImageStorageDataSourceImpl implements ImageStorageDataSource {
  @override
  Future<String> store(Uint8List bytes) async {
    try {
      if (kIsWeb) {
        return 'data:image/jpeg;base64,${base64Encode(bytes)}';
      }
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/wardrobe');
      await folder.create(recursive: true);
      final file = File(
        '${folder.path}/${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } on Object {
      throw const CacheException('Could not save the photo.');
    }
  }

  @override
  Future<Uint8List> read(String imagePath) async {
    try {
      if (imagePath.startsWith('assets/')) {
        final data = await rootBundle.load(imagePath);
        return data.buffer.asUint8List();
      }
      if (imagePath.startsWith('data:')) {
        return UriData.parse(imagePath).contentAsBytes();
      }
      return await File(imagePath).readAsBytes();
    } on Object {
      throw const CacheException('Could not open the photo.');
    }
  }
}
