import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SensorDataScreen extends StatefulWidget {
  @override
  _SensorDataScreenState createState() => _SensorDataScreenState();
}

class _SensorDataScreenState extends State<SensorDataScreen> {
  String _sensorData = 'Fetching sensor data...';
  bool _isLoading = false;

  // IP address of the ESP32 (you can find this in the serial monitor)
  final String _esp32Ip = 'http://192.168.4.1'; // Replace with your ESP32 IP

  @override
  void initState() {
    super.initState();
    
    _fetchSensorData();
  }

  // Fetch sensor data from the ESP32 over Wi-Fi
  Future<void> _fetchSensorData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(Uri.parse('$_esp32Ip'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // If data is invalid, show default zero values
        if (data != null &&
            data.containsKey('tempAmb') &&
            data.containsKey('tempObj') &&
            data.containsKey('bpm') &&
            data.containsKey('spo2') &&
            data.containsKey('steps')) {
          setState(() {
            _sensorData = '''
        Ambient Temp: ${data['tempAmb']} °C
        Object Temp: ${data['tempObj']} °C
        Heart Rate: ${data['bpm']} BPM
        SpO2: ${data['spo2']} %
        Steps: ${data['steps']}
        ''';
          });
        } else {
          setState(() {
            _sensorData = '''
        Ambient Temp: 0.0 °C
        Object Temp: 0.0 °C
        Heart Rate: 0 BPM
        SpO2: 0 %
        Steps: 0
        ''';
          });
        }
      } else {
        setState(() {
          _sensorData = '''
        Ambient Temp: 0.0 °C
        Object Temp: 0.0 °C
        Heart Rate: 0 BPM
        SpO2: 0 %
        Steps: 0
        ''';
        });
      }
    } catch (e) {
      setState(() {
        _sensorData = '''
        Ambient Temp: 0.0 °C
        Object Temp: 0.0 °C
        Heart Rate: 0 BPM
        SpO2: 0 %
        Steps: 0
        ''';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sensor Data')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Real-time Sensor Data:', style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            _isLoading
                ? CircularProgressIndicator()
                : Text(_sensorData, style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchSensorData,
              child: Text('Fetch Data'),
            ),
          ],
        ),
      ),
    );
  }
}
