import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sensor_reading.dart';
import '../services/base_sensor_service.dart';
import '../services/mock_sensor_service.dart';
import '../services/wifi_service.dart';
import '../widgets/sensor_card.dart';
import '../widgets/line_chart_widget.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  final bool isMock;
  final BaseSensorService sensorService;
  final String profileImageUrl;
  final String username;

  const DashboardScreen({
    Key? key,
    required this.isMock,
    required this.sensorService,
    required this.profileImageUrl,
    required this.username,
  }) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _initializeSensorService();
  }

  void _initializeSensorService() {
    if (widget.isMock) {
      if (widget.sensorService is MockSensorService) {
        (widget.sensorService as MockSensorService).startMockReadings();
      }
    } else {
      if (widget.sensorService is WiFiService) {
        (widget.sensorService as WiFiService).connectToWiFi();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Monitor'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              radius: 20,
              backgroundImage: widget.profileImageUrl.isNotEmpty
                  ? NetworkImage(widget.profileImageUrl)
                  : const AssetImage('assets/default_profile.png')
                      as ImageProvider,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(email: widget.username),
                ),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Text(
                'Health Monitor App',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DashboardScreen(
                      isMock: widget.isMock,
                      sensorService: widget.sensorService,
                      profileImageUrl: widget.profileImageUrl,
                      username: widget.username,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_circle),
              title: const Text('Profile'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(
                      profileImageUrl: widget.profileImageUrl,
                      username: widget.username,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        SettingsScreen(email: widget.username),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: ChangeNotifierProvider.value(
        value: widget.sensorService,
        child: Consumer<BaseSensorService>(
          builder: (context, sensorService, _) {
            if (sensorService is WiFiService &&
                sensorService.errorMessage.isNotEmpty) {
              return Center(child: Text(sensorService.errorMessage));
            }

            if (sensorService is MockSensorService ||
                sensorService.isConnected) {
              final readings = sensorService.readings;
              if (readings.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final latestReading = readings.last;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SensorCard(
                          title: 'Heart Rate',
                          value: latestReading.bpm.toStringAsFixed(1),
                          unit: 'BPM',
                          icon: Icons.favorite,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SensorCard(
                          title: 'SpO2',
                          value: latestReading.spo2.toStringAsFixed(1),
                          unit: '%',
                          icon: Icons.opacity,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: SensorCard(
                          title: 'Body Temp',
                          value: latestReading.bodyTemp.toStringAsFixed(1),
                          unit: '°C',
                          icon: Icons.thermostat,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SensorCard(
                          title: 'Room Temp',
                          value: latestReading.roomTemp.toStringAsFixed(1),
                          unit: '°C',
                          icon: Icons.home,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SensorCard(
                    title: 'Steps',
                    value: latestReading.steps.toString(),
                    unit: 'steps',
                    icon: Icons.directions_walk,
                    color: Colors.purple,
                  ),
                  const SizedBox(height: 24),
                  _buildChart('Heart Rate Trend', readings,
                      (reading) => reading.bpm, Colors.red),
                  const SizedBox(height: 24),
                  _buildChart('SpO2 Trend', readings, (reading) => reading.spo2,
                      Colors.blue),
                ],
              );
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  Widget _buildChart(String title, List<SensorReading> data,
      double Function(SensorReading) valueSelector, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 200,
          child: LineChartWidget(
            readings: data,
            valueSelector: valueSelector,
            color: color,
          ),
        ),
      ],
    );
  }
}
