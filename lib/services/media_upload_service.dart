import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:kussiya/secrets.dart';

class MediaUploadService {
  MediaUploadService._();
  static final instance = MediaUploadService._();

  /// Photos 5ක් දක්වා WebP compress කරලා Cloudinary CDN එකට upload කරනවා
  Future<List<String>> uploadPostImages(List<XFile> files) async {
    final urls = <String>[];
    for (final file in files.take(5)) {
      final compressed = await FlutterImageCompress.compressWithFile(
        file.path,
        minWidth: 1080,
        minHeight: 1080,
        quality: 75,
        format: CompressFormat.webp,
      );
      if (compressed == null) continue;

      final uri = Uri.https('api.cloudinary.com', '/v1_1/${AppSecrets.cloudinaryCloudName}/image/upload');
      final req = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = AppSecrets.cloudinaryUploadPreset
        ..fields['folder'] = 'kussiya_posts'
        ..files.add(http.MultipartFile.fromBytes('file', compressed, filename: 'post.webp'));

      final res = await req.send();
      if (res.statusCode == 200) {
        final body = await res.stream.bytesToString();
        final url = jsonDecode(body)['secure_url'] as String?;
        if (url != null) urls.add(url);
      } else {
        debugPrint('Cloudinary error: ${res.statusCode}');
      }
    }
    return urls;
  }
}