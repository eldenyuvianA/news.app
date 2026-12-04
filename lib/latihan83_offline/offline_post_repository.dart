import '../core/api_exception.dart';
import '../latihan72_dio/post_repository.dart';
import '../models/post.dart';
import 'post_local_repository.dart';

/// Satu hasil yang dipancarkan stream: data + asal datanya.
class PostsResult {
  const PostsResult({
    required this.posts,
    required this.dariCache,
    this.updatedAt,
    this.pesanError,
  });

  final List<Post> posts;
  final bool dariCache;
  final DateTime? updatedAt;
  final String? pesanError; // API gagal tetapi cache tersedia
}

class OfflinePostRepository {
  OfflinePostRepository({required this.local, required this.remote});

  final PostLocalRepository local;
  final PostRepository remote; // dari Latihan 7.2

  Stream<PostsResult> watchPosts() async* {
    // 1. Tampilkan cache dulu (jika ada)
    final cached = local.getAll();
    if (cached.isNotEmpty) {
      yield PostsResult(
        posts: cached,
        dariCache: true,
        updatedAt: local.lastUpdated,
      );
    }

    try {
      // 2-3. Ambil dari API lalu simpan ke cache
      final fresh = await remote.getPosts();
      await local.saveAll(fresh);

      // 4. Pancarkan data terbaru (sudah berisi status favorit)
      yield PostsResult(
        posts: local.getAll(),
        dariCache: false,
        updatedAt: local.lastUpdated,
      );
    } on ApiException catch (e) {
      if (cached.isEmpty) rethrow; // tanpa cache tampilkan error
      yield PostsResult(
        posts: cached,
        dariCache: true,
        updatedAt: local.lastUpdated,
        pesanError: e.message,
      );
    }
  }
}