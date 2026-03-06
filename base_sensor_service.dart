import 'package:flutter/material.dart';
import '../models/sensor_reading.dart';

abstract class BaseSensorService with ChangeNotifier {
  List<SensorReading> readings = [];
  bool isConnected = false;
  String errorMessage = '';

  // This method will be used to start reading data from the sensor.
  void startReading() {
    // Example: Start the sensor reading process
    readings.clear(); // Clear previous readings if any
    isConnected = true;
    errorMessage = '';
    notifyListeners();
  }

  // This method will be used to stop reading data from the sensor.
  void stopReading() {
    // Example: Stop the sensor reading process
    isConnected = false;
    notifyListeners();
  }

  // This method will add a reading to the list of readings and notify listeners.
  void addReading(SensorReading reading) {
    readings.add(reading);
    notifyListeners();
  }

  // This method will update the sensor connection state and notify listeners.
  void updateConnectionState(bool connectionState) {
    isConnected = connectionState;
    notifyListeners();
  }

  // Optionally, you can add a method to handle error messages or connectivity issues.
  void setError(String message) {
    errorMessage = message;
    notifyListeners();
  }

  // Optionally, you can provide a method to reset the state (for example, if there's an error).
  void reset() {
    readings.clear();
    isConnected = false;
    errorMessage = '';
    notifyListeners();
  }

  // This method will fetch the latest readings (it could be used for updating or adding new data).
  void fetchLatestReadings(Map<String, dynamic> data) {
    SensorReading newReading = SensorReading.fromMap(data);
    addReading(newReading); // Add the new reading to the list
  }
}
