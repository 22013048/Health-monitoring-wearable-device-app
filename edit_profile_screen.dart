import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // For image picking
import 'dart:io'; // For FileImage

class EditProfileScreen extends StatefulWidget {
  final String initialUsername; // Initial username
  final String initialProfileImageUrl; // Initial profile image URL

  // Constructor to accept initial values
  const EditProfileScreen({
    Key? key,
    required this.initialUsername,
    required this.initialProfileImageUrl,
  }) : super(key: key);

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late String _profileImageUrl;
  late TextEditingController _usernameController;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _profileImageUrl = widget.initialProfileImageUrl;
    _usernameController = TextEditingController(text: widget.initialUsername);
  }

  // Pick an image from gallery or camera
  Future<void> _pickImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profileImageUrl = pickedFile.path; // Update the profile image URL
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Profile Image
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 60,
                backgroundImage:
                    FileImage(File(_profileImageUrl)), // Display the image
              ),
            ),
            const SizedBox(height: 16),
            // Username Field
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // Save Changes Button
            ElevatedButton(
              onPressed: () {
                // Save the changes and navigate back to the previous screen
                Navigator.pop(context, {
                  'username': _usernameController.text,
                  'profileImageUrl': _profileImageUrl,
                });
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
