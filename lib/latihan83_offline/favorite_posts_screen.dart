import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/post.dart';
import 'offline_providers.dart';

class FavoritePostsScreen extends ConsumerWidget {
  const FavoritePostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = ref.watch(postLocalRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Post Favorit')),
      body: ValueListenableBuilder<Box<Post>>(
        valueListenable: local.listenable(),
        builder: (context, box, _) {
          final favorit = local.getFavorites();
          if (favorit.isEmpty) {
            return const Center(child: Text('Belum ada post favorit'));
          }
          return ListView.builder(
            itemCount: favorit.length,
            itemBuilder: (context, i) {
              final p = favorit[i];
              return ListTile(
                title: Text(p.title),
                subtitle: Text('Post #${p.id}'),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () => local.toggleFavorite(p.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}