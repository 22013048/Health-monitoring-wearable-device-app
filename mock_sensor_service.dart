import 'dart:async';
import 'dart:convert'; // For JSON decoding
import 'dart:math'; // For generating random values
import 'package:http/http.dart' as http; // HTTP client for Flutter
import 'base_sensor_service.dart';
import '../models/sensor_reading.dart';

class MockSensorService extends BaseSensorService {
  Timer? _timer;
  final Random _random = Random();

  // Start the mock readings periodically
  void startMockReadings() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      final success = await fetchSensorData();
      if (!success) {
        isConnected = false;

        // Generate random default values
        generateDefaultRandomReadings();
        notifyListeners();
      }
    });
  }

  Future<bool> fetchSensorData() async {
    try {
      // Make a GET request to the ESP32 to get the latest data
      final response = await http.get(Uri.parse('http://192.168.4.1/data'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Extract sensor data from the response JSON
        final ambientTemp = data['ambientTemp'];
        final objectTemp = data['objectTemp'];
        final heartRate = data['heartRate'];
        final spo2 = data['spo2'];
        final stepCount = data['stepCount'];

        readings.add(SensorReading(
          bpm: heartRate?.toDouble() ?? 0.0,
          spo2: spo2?.toDouble() ?? 0.0,
          bodyTemp: objectTemp?.toDouble() ?? 0.0,
          roomTemp: ambientTemp?.toDouble() ?? 0.0,
          steps: int.tryParse(stepCount ?? "0") ?? 0,
        ));

        isConnected = true;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print("Error fetching sensor data: $e");
    }

    return false;
  }

  // Generate random default values for sensor readings
  void generateDefaultRandomReadings() {
    readings.add(SensorReading(
      bpm: _random.nextInt(50) + 60, // Random heart rate between 60 and 110
      spo2: _random.nextDouble() * 5 + 95, // Random SpO2 between 95 and 100
      bodyTemp: _random.nextDouble() * 2 + 36, // Random temp between 36 and 38
      roomTemp: _random.nextDouble() * 5 + 20, // Random room temp between 20-25
      steps: _random.nextInt(5), // Random step count (0-100)
    ));
  }

  @override
  void stopReading() {
    _timer?.cancel();
    isConnected = false;
    readings.clear();
    notifyListeners();
  }

  Future<Map<String, dynamic>> getSensorData() async {
    try {
      final response = await http.get(Uri.parse('http://192.168.4.1/data'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print("Error fetching sensor data: $e");
    }
    return {}; // Return empty map in case of an error
  }
}
