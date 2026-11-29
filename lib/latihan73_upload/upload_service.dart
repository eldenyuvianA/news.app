import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/dio_error.dart';

class UploadService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.escuelajs.co/api/v1',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  /// Mengunggah [file] lalu mengembalikan URL foto di server.
  Future<String> uploadFoto(
    File file, {
    void Function(double progress)? onProgress,
  }) async {
    final namaFile = file.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      // nama field harus 'file' sesuai dokumentasi API
      'file': await MultipartFile.fromFile(file.path, filename: namaFile),
    });

    try {
      final res = await _dio.post(
        '/files/upload',
        data: formData,
        onSendProgress: (terkirim, total) {
          if (total > 0) onProgress?.call(terkirim / total);
        },
      );
      return res.data!['location'] as String;
    } on DioException catch (e) {
      debugPrint(
        'Upload DioException: type=${e.type}, status=${e.response?.statusCode}, message=${e.message}, error=${e.error}',
      );
      throw mapDioError(e);
    }
  }
}