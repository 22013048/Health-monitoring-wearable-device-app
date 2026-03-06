import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // Add this for persistent storage of the token

class SettingsScreen extends StatefulWidget {
  final String email;

  const SettingsScreen({Key? key, required this.email}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool useMockData = true;
  bool notificationsEnabled = true;
  bool darkModeEnabled = false;
  bool deckModeEnabled = false;
  double lightIntensity = 50;
  String selectedLanguage = 'English';
  String profilePicture = 'assets/default_profile.png';
  List<String> languages = [
    'English',
    'French',
    'Spanish',
    'German',
    'Chinese'
  ];

  String apiBaseUrl = 'http://127.0.0.1:5000'; // Replace with your backend URL
  String? jwtToken; // Declare a variable for JWT token

  @override
  void initState() {
    super.initState();
    _loadToken(); // Load token when the screen is initialized
    fetchSettings();
  }

  // Load JWT token from SharedPreferences
  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      jwtToken = prefs.getString('jwt_token'); // Retrieve token
    });
  }

  Future<void> fetchSettings() async {
    if (jwtToken == null) return; // Ensure token is available

    try {
      final response = await http.get(
        Uri.parse('$apiBaseUrl/get_settings?email=${widget.email}'),
        headers: {
          'Authorization': 'Bearer $jwtToken', // Use the JWT token
        },
      );

      if (response.statusCode == 200) {
        final settings = json.decode(response.body);
        setState(() {
          useMockData = settings['useMockData'];
          notificationsEnabled = settings['notificationsEnabled'];
          darkModeEnabled = settings['darkModeEnabled'];
          deckModeEnabled = settings['deckModeEnabled'];
          lightIntensity = settings['lightIntensity'].toDouble();
          selectedLanguage = settings['selectedLanguage'];
          profilePicture = settings['profilePicture'];
        });
      } else {
        throw Exception('Failed to load settings');
      }
    } catch (e) {
      print('Error fetching settings: $e');
    }
  }

  Future<void> saveSettings() async {
    if (jwtToken == null) return; // Ensure token is available

    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/update_settings'),
        headers: {
          'Authorization': 'Bearer $jwtToken', // Use the JWT token
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'email': widget.email,
          'useMockData': useMockData,
          'notificationsEnabled': notificationsEnabled,
          'darkModeEnabled': darkModeEnabled,
          'deckModeEnabled': deckModeEnabled,
          'lightIntensity': lightIntensity,
          'selectedLanguage': selectedLanguage,
          'profilePicture': profilePicture,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved successfully!')),
        );
      } else {
        throw Exception('Failed to save settings');
      }
    } catch (e) {
      print('Error saving settings: $e');
    }
  }

  void resetSettings() {
    setState(() {
      useMockData = true;
      notificationsEnabled = true;
      darkModeEnabled = false;
      darkModeEnabled = false;
      lightIntensity = 50;
      selectedLanguage = 'English';
      profilePicture = 'assets/default_profile.png';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings reset to default!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            SwitchListTile(
              title: const Text('Use Mock Data'),
              value: useMockData,
              onChanged: (value) {
                setState(() {
                  useMockData = value;
                });
              },
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Enable Notifications'),
              value: notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  notificationsEnabled = value;
                });
              },
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Dark Mode'),
              value: darkModeEnabled,
              onChanged: (value) {
                setState(() {
                  darkModeEnabled = value;
                });
              },
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Enable Dark Mode'),
              value: deckModeEnabled,
              onChanged: (value) {
                setState(() {
                  deckModeEnabled = value;
                });
              },
            ),
            const Divider(),
            ListTile(
              title: const Text('Light Intensity'),
              subtitle: Slider(
                value: lightIntensity,
                min: 0,
                max: 100,
                divisions: 10,
                label: lightIntensity.round().toString(),
                onChanged: (value) {
                  setState(() {
                    lightIntensity = value;
                  });
                },
              ),
            ),
            const Divider(),
            ListTile(
              title: const Text('Language'),
              subtitle: Text(selectedLanguage),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Choose Language'),
                    content: SizedBox(
                      width: double.maxFinite,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: languages.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            title: Text(languages[index]),
                            onTap: () {
                              setState(() {
                                selectedLanguage = languages[index];
                              });
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              title: const Text('Profile Picture'),
              subtitle: const Text('Tap to change'),
              trailing: CircleAvatar(
                backgroundImage: AssetImage(profilePicture),
              ),
              onTap: () {
                setState(() {
                  profilePicture = 'assets/new_profile.png';
                });
              },
            ),
            const Divider(),
            ElevatedButton(
              onPressed: saveSettings,
              child: const Text('Save Settings'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: resetSettings,
              child: const Text('Reset to Default'),
            ),
          ],
        ),
      ),
    );
  }
}
