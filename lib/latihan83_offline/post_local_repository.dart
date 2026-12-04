import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/post.dart';

class PostLocalRepository {
  static const boxName = 'posts';
  static const metaBoxName = 'meta';
  static const _kUpdatedAt = 'posts_updated_at';

  Box<Post> get _box => Hive.box<Post>(boxName);
  Box get _meta => Hive.box(metaBoxName);

  List<Post> getAll() =>
      _box.values.toList()..sort((a, b) => a.id.compareTo(b.id));

  List<Post> getFavorites() => getAll().where((p) => p.isFavorite).toList();

  /// Simpan hasil API; status favorit lama dipertahankan.
  Future<void> saveAll(List<Post> posts) async {
    final data = {
      for (final p in posts)
        p.id: p.copyWith(
          isFavorite: _box.get(p.id)?.isFavorite ?? false,
        ),
    };
    await _box.putAll(data); // key = id post
    await _meta.put(_kUpdatedAt, DateTime.now().toIso8601String());
  }

  Future<void> toggleFavorite(int id) async {
    final post = _box.get(id);
    if (post == null) return;
    await _box.put(id, post.copyWith(isFavorite: !post.isFavorite));
  }

  Future<void> clearAll() async {
    await _box.clear();
    await _meta.delete(_kUpdatedAt);
  }

  DateTime? get lastUpdated {
    final raw = _meta.get(_kUpdatedAt) as String?;
    return raw == null ? null : DateTime.tryParse(raw);
  }

  /// Untuk ValueListenableBuilder; keys membatasi item yang didengar.
  ValueListenable<Box<Post>> listenable({List<int>? keys}) =>
      _box.listenable(keys: keys);
}