import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profile Camera App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4267B2),
          surface: const Color(0xFFF7F8FA),
        ),
        useMaterial3: true,
      ),
      home: const ProfileScreen(),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _profileImageKey = 'profile_image_path';

  final ImagePicker picker = ImagePicker();
  String? profileImagePath;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  // Memuat path foto yang tersimpan dan membuang path yang file-nya sudah hilang.
  Future<void> _loadProfileImage() async {
    try {
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final String? savedPath = preferences.getString(_profileImageKey);

      if (savedPath == null || savedPath.isEmpty) {
        return;
      }

      if (await File(savedPath).exists()) {
        if (!mounted) return;
        setState(() {
          profileImagePath = savedPath;
        });
      } else {
        await preferences.remove(_profileImageKey);
      }
    } catch (error) {
      debugPrint('Gagal memuat foto profil: $error');
      _showMessage('Foto profil tersimpan tidak dapat dimuat.');
    }
  }

  // Menyimpan hanya lokasi file, bukan isi gambarnya.
  Future<void> _saveProfileImage(String imagePath) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final bool saved = await preferences.setString(_profileImageKey, imagePath);

    if (!saved) {
      throw StateError('SharedPreferences gagal menyimpan path foto.');
    }
  }

  Future<void> _showPicker() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Image Source',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _getImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _getImage(ImageSource.camera);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      final XFile? pickedImage = await picker.pickImage(source: source);

      // Membatalkan picker tidak mengubah foto yang sedang digunakan.
      if (pickedImage == null) {
        return;
      }

      final File imageFile = File(pickedImage.path);
      if (!await imageFile.exists()) {
        throw FileSystemException(
          'File gambar tidak ditemukan',
          pickedImage.path,
        );
      }

      if (!mounted) return;
      setState(() {
        profileImagePath = pickedImage.path;
      });

      try {
        await _saveProfileImage(pickedImage.path);
      } catch (error) {
        debugPrint('Gagal menyimpan path foto profil: $error');
        _showMessage(
          'Foto diperbarui, tetapi gagal disimpan untuk sesi berikutnya.',
        );
      }
    } catch (error) {
      debugPrint('Gagal mengambil atau membaca gambar: $error');
      _showMessage('Gambar tidak dapat diambil atau dibaca. Coba lagi.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildProfilePhoto() {
    final String? imagePath = profileImagePath;
    final File? imageFile =
        imagePath != null &&
            imagePath.isNotEmpty &&
            File(imagePath).existsSync()
        ? File(imagePath)
        : null;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 76,
          backgroundColor: const Color(0xFFE2E6ED),
          child: imageFile != null
              ? ClipOval(
                  child: Image.file(
                    imageFile,
                    width: 144,
                    height: 144,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.person,
                        size: 76,
                        color: Color(0xFF778196),
                      );
                    },
                  ),
                )
              : const Icon(Icons.person, size: 76, color: Color(0xFF778196)),
        ),
        Positioned(
          right: -2,
          bottom: 2,
          child: Material(
            color: Theme.of(context).colorScheme.primary,
            shape: const CircleBorder(),
            elevation: 3,
            child: IconButton(
              key: const Key('profile_camera_button'),
              onPressed: _showPicker,
              tooltip: 'Ubah foto profil',
              color: Colors.white,
              icon: const Icon(Icons.camera_alt),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  _buildProfilePhoto(),
                  const SizedBox(height: 24),
                  Text(
                    'Alexandra Morgan',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Mobile Application Development Student',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: Colors.black54),
                  ),
                  const SizedBox(height: 28),
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: Color(0xFFE8EAF0)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          _buildInfoRow(
                            Icons.email_outlined,
                            'Email',
                            'alexandra.morgan@example.com',
                          ),
                          const Divider(height: 1),
                          _buildInfoRow(
                            Icons.school_outlined,
                            'Program',
                            'Mobile Application Development',
                          ),
                          const Divider(height: 1),
                          _buildInfoRow(
                            Icons.location_on_outlined,
                            'Location',
                            'Jakarta, Indonesia',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
