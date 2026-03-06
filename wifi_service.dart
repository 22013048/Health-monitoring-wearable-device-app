import 'dart:async';
import 'base_sensor_service.dart';
import '../models/sensor_reading.dart';

class WiFiService extends BaseSensorService {
  Timer? _timer;

  // Simulating connection to the ESP32 (replace with actual Wi-Fi connection logic)
  void connectToWiFi() {
    isConnected = true; // Simulate successful Wi-Fi connection
    errorMessage = ''; // Clear any previous error messages
    readings.clear(); // Clear any old readings when reconnecting
    notifyListeners();

    // Only start generating sensor readings when connected
    if (isConnected) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        // Simulate actual data coming from the ESP32 (this would be replaced by actual sensor data)
        final data = {
          'bpm': 72.0, // Example: Heart rate (bpm)
          'spo2': 98.0, // Example: SpO2 (blood oxygen level)
          'tempObj': 37.2, // Example: Body temperature
          'tempAmb': 22.5, // Example: Ambient temperature
          'steps': 100, // Example: Step count
        };

        // Add the new simulated reading
        addReading(SensorReading.fromMap(data));
      });
    }
  }

  // Method to stop reading when the ESP32 is disconnected
  @override
  void stopReading() {
    _timer?.cancel(); // Stop the periodic timer when reading is stopped
    isConnected = false; // Set connection status to false
    errorMessage =
        'Wi-Fi connection lost. Please reconnect.'; // Set error message
    readings.clear(); // Clear readings when disconnected
    notifyListeners();
  }

  // This method simulates receiving real data from the ESP32
  void receiveSensorData(Map<String, dynamic> data) {
    // Simulate receiving sensor data from ESP32
    if (isConnected) {
      addReading(SensorReading.fromMap(data)); // Add reading if connected
    } else {
      setError('No Wi-Fi connection. Please connect to the ESP32.');
    }
  }
}
