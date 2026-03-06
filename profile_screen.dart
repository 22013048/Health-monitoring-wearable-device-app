import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // For image picking
import 'dart:io'; // For FileImage

class ProfileScreen extends StatefulWidget {
  final String profileImageUrl; // Initial profile image URL
  final String username; // Initial username

  const ProfileScreen({
    Key? key,
    required this.profileImageUrl,
    required this.username,
  }) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _profileImageUrl;
  late TextEditingController _usernameController;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _profileImageUrl = widget.profileImageUrl;
    _usernameController = TextEditingController(text: widget.username);
  }

  // Pick an image from gallery or camera
  Future<void> _pickImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profileImageUrl = pickedFile
            .path; // Update the profile image URL with the picked file
      });
    }
  }

  // Remove the profile image (set it to a default image)
  void _removeProfileImage() {
    setState(() {
      _profileImageUrl = 'assets/default_profile.png'; // Default profile image
    });
  }

  // Save the changes and pass updated profile data back
  void _saveProfile() {
    Navigator.pop(context, {
      'username': _usernameController.text,
      'profileImageUrl': _profileImageUrl,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap:
                  _pickImage, // When the image is clicked, the user can pick a new image
              child: CircleAvatar(
                radius: 60,
                backgroundImage: _profileImageUrl.isNotEmpty
                    ? FileImage(File(
                        _profileImageUrl)) // If there's a profile image, show it
                    : null,
                child: _profileImageUrl.isEmpty
                    ? const Icon(
                        Icons.person,
                        size: 60, // Icon size for the default profile icon
                        color: Colors.white,
                      ) // Default icon when no image is available
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            // Remove profile image button
            ElevatedButton(
              onPressed: _removeProfileImage,
              child: const Text('Remove Profile Image'),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.red, // Corrected parameter name for backgroundColor
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saveProfile,
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
