import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/api_exception.dart';
import 'upload_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _maksByte = 2 * 1024 * 1024; // 2 MB
  final _picker = ImagePicker();
  final _service = UploadService();

  String? _fotoUrl;
  File? _preview;
  double? _progress;

  void _snack(String pesan, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(pesan),
      backgroundColor: error ? Colors.red : null,
    ));
  }

  Future<void> _pickImage() async {
    final sumber = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (sumber == null) return;
    final XFile? dipilih = await _picker.pickImage(source: sumber);
    if (dipilih == null) return;

    final ukuran = await dipilih.length();
    if (!mounted) return;

    if (ukuran > _maksByte) {
      final mb = (ukuran / (1024 * 1024)).toStringAsFixed(1);
      _snack('Ukuran foto $mb MB, maksimal 2 MB', error: true);
      return;
    }

    setState(() => _preview = File(dipilih.path));
  }

  Future<void> _uploadImage(File imageFile) async {
    setState(() => _progress = 0);
    try {
      final url = await _service.uploadFoto(
        imageFile,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      if (!mounted) return;
      setState(() {
        _fotoUrl = url;
        _preview = null;
      });
      _snack('Foto profil berhasil diperbarui');
    } on ApiException catch (e) {
      if (mounted) _snack(e.message, error: true);
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  Widget _avatar() {
    const d = 120.0;
    if (_preview != null) {
      return ClipOval(
        child: Image.file(_preview!, width: d, height: d, fit: BoxFit.cover),
      );
    }
    return CircleAvatar(
      radius: d / 2,
      backgroundImage: _fotoUrl != null ? NetworkImage(_fotoUrl!) : null,
      child: _fotoUrl == null ? const Icon(Icons.person, size: 56) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    return Scaffold(
      appBar: AppBar(title: const Text('Latihan 7.3 — Upload Foto')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(child: _avatar()),
          const SizedBox(height: 16),
          const Text(
            'ELDEN YUVIAN AL-HADIST',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Text('eldenyuvian@gmail.com', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          if (progress != null) ...[
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 8),
            Text(
              'Mengunggah ${(progress * 100).toStringAsFixed(0)}%',
              textAlign: TextAlign.center,
            ),
          ] else if (_preview != null)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _preview = null),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _uploadImage(_preview!),
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            )
          else
            FilledButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Ganti Foto'),
            ),
        ],
      ),
    );
  }
}