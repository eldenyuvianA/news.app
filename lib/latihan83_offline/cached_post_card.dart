import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/post.dart';
import 'offline_providers.dart';

class CachedPostCard extends ConsumerWidget {
  const CachedPostCard({
    super.key,
    required this.post,
    required this.dariCache,
  });

  final Post post;
  final bool dariCache;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = ref.watch(postLocalRepositoryProvider);
    final labelColor = dariCache ? Colors.orange : Colors.green;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text(
          post.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: labelColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                dariCache ? 'dari cache' : 'terbaru',
                style: TextStyle(fontSize: 11, color: labelColor),
              ),
            ),
          ],
        ),
        // hanya ikon ini yang rebuild saat favorit berubah
        trailing: ValueListenableBuilder<Box<Post>>(
          valueListenable: local.listenable(keys: [post.id]),
          builder: (context, box, _) {
            final fav = box.get(post.id)?.isFavorite ?? false;
            return IconButton(
              tooltip: fav ? 'Hapus dari favorit' : 'Tambah ke favorit',
              icon: Icon(
                fav ? Icons.favorite : Icons.favorite_border,
                color: fav ? Colors.red : null,
              ),
              onPressed: () => local.toggleFavorite(post.id),
            );
          },
        ),
      ),
    );
  }
}