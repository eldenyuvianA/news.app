import 'package:flutter/material.dart'; 
import 'package:flutter_riverpod/flutter_riverpod.dart'; 
  
import '../widgets/error_view.dart'; 
import 'cached_post_card.dart'; 
import 'favorite_posts_screen.dart'; 
import 'offline_banner.dart'; 
import 'offline_post_repository.dart'; 
import 'offline_providers.dart'; 
  
class OfflinePostListScreen extends ConsumerWidget { 
  const OfflinePostListScreen({super.key}); 
  
  @override 
  Widget build(BuildContext context, WidgetRef ref) { 
    // Kembali online → muat ulang otomatis 
    ref.listen<AsyncValue<bool>>(connectivityProvider, (prev, next) { 
      if (prev?.value == false && next.value == true) { 
        ref.invalidate(postsStreamProvider); 
        ScaffoldMessenger.of(context).showSnackBar( 
          const SnackBar( 
            content: Text('Koneksi kembali, memuat data terbaru'), 
            backgroundColor: Colors.green, 
          ), 
        ); 
      } 
    }); 
  
    final postsAsync = ref.watch(postsStreamProvider); 
  
    return Scaffold( 
      appBar: AppBar( 
        title: const Text('Latihan 8.3 · Offline'), 
        actions: [ 
          IconButton( 
            tooltip: 'Favorit', 
            icon: const Icon(Icons.favorite), 
            onPressed: () => Navigator.push( 
              context, 
              MaterialPageRoute( 
                builder: (_) => const FavoritePostsScreen(), 
              ), 
            ), 
          ), 
        ], 
      ), 
      body: Column( 
        children: [ 
          const OfflineBanner(), 
          Expanded( 
             child: postsAsync.when( 
              loading: () => 
                  const Center(child: CircularProgressIndicator()), 
              error: (e, _) => ErrorView( 
                pesan: '$e', 
                onRetry: () => ref.invalidate(postsStreamProvider), 
              ), 
              data: (hasil) => RefreshIndicator( 
                onRefresh: () async { 
                  try { 
                    await ref.refresh(postsStreamProvider.future); 
                  } catch (_) { 
                    // error ditampilkan oleh ErrorView 
                  } 
                }, 
                child: ListView.builder( 
                  itemCount: hasil.posts.length + 1, 
                  itemBuilder: (context, i) { 
                    if (i == 0) return _StatusData(hasil: hasil); 
                    return CachedPostCard( 
                      post: hasil.posts[i - 1], 
                      dariCache: hasil.dariCache, 
                    ); 
                  }, 
                ), 
              ), 
            ), 
          ), 
        ], 
      ), 
    ); 
  } 
} 
  
class _StatusData extends StatelessWidget { 
  const _StatusData({required this.hasil}); 
  
  final PostsResult hasil; 
  
  @override 
  Widget build(BuildContext context) { 
    final waktu = hasil.updatedAt?.toLocal().toString().split('.').first; 
    final teks = hasil.dariCache 
        ? 'Menampilkan data cache (diperbarui ${waktu ?? '-'})' 
        : 'Data terbaru dari server'; 
    return Padding( 
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), 
      child: Column( 
        crossAxisAlignment: CrossAxisAlignment.start, 
        children: [ 
          Row( 
            children: [ 
              Icon( 
                hasil.dariCache ? Icons.history : Icons.cloud_done, 
                size: 18, 
              ), 
              const SizedBox(width: 8), 
              Expanded(child: Text(teks)), 
            ], 
          ), 
          if (hasil.pesanError != null) 
            Text( 
              'Gagal memperbarui: ${hasil.pesanError}',
               style: const TextStyle(color: Colors.orange), 
            ), 
        ], 
      ), 
    ); 
  } 
} 