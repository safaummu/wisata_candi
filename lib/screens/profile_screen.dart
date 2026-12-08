import 'dart:io';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = false;
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;
  late Color iconColor;

  String? _profileImagePath;

  final ImagePicker _picker = ImagePicker();

  // Memuat status login
  void _checkSignInStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      isSignedIn = prefs.getBool("isSignedIn") ?? false;
    });
  }

  // Memuat identitas pengguna
  void _identitas() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    final savedFullName = prefs.getString("fullname") ?? "";
    final savedUserName = prefs.getString("username") ?? "";

    final keyString = prefs.getString('key') ?? '';
    final ivString = prefs.getString('iv') ?? '';

    if (keyString.isEmpty || ivString.isEmpty) return;

    final encrypt.Key key = encrypt.Key.fromBase64(keyString);
    final iv = encrypt.IV.fromBase64(ivString);

    final encrypter = encrypt.Encrypter(
      encrypt.AES(key),
    );

    final decryptedFullName =
        encrypter.decrypt64(savedFullName, iv: iv);

    final decryptedUserName =
        encrypter.decrypt64(savedUserName, iv: iv);

    if (!mounted) return;

    setState(() {
      fullName = decryptedFullName;
      userName = decryptedUserName;
    });
  }

  // Memuat foto profil dari SharedPreferences
  void _loadProfileImage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _profileImagePath = prefs.getString('profile_image_path');
    });
  }

  // Menampilkan pilihan kamera dan galeri
  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Mengambil gambar dari kamera atau galeri
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image == null) return;

      SharedPreferences prefs =
          await SharedPreferences.getInstance();

      await prefs.setString(
        'profile_image_path',
        image.path,
      );

      if (!mounted) return;

      setState(() {
        _profileImagePath = image.path;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil gambar: $e'),
        ),
      );
    }
  }

  // Sign In
  void signIn() {
    Navigator.pushNamed(context, "/signin");
  }

  // Sign Out
  void signOut() async {
    SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.setBool('isSignedIn', false);

    if (!mounted) return;

    setState(() {
      isSignedIn = false;
      userName = '';
      fullName = '';
    });
  }

  @override
  void initState() {
    super.initState();

    _checkSignInStatus();
    _identitas();
    _loadProfileImage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 150),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundImage:
                                _profileImagePath != null
                                    ? FileImage(
                                        File(_profileImagePath!),
                                      )
                                    : const AssetImage(
                                        'assets/placeholder_image.png',
                                      ),
                          ),
                        ),
                        if (isSignedIn)
                          IconButton(
                            onPressed: _showImageSourceOptions,
                            icon: Icon(
                              Icons.camera_alt,
                              color: Colors.deepPurple[50],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                Row(
                  children: [
                    SizedBox(
                      width:
                          MediaQuery.of(context).size.width / 3,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Pengguna',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ': $userName',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                Row(
                  children: [
                    SizedBox(
                      width:
                          MediaQuery.of(context).size.width / 3,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Nama',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ': $fullName',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),

                Row(
                  children: [
                    SizedBox(
                      width:
                          MediaQuery.of(context).size.width / 3,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.favorite,
                            color: Colors.red,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Favorite',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ': $favoriteCandiCount',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),

                isSignedIn
                    ? TextButton(
                        onPressed: signOut,
                        child: const Text('Sign Out'),
                      )
                    : TextButton(
                        onPressed: signIn,
                        child: const Text('Sign In'),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
