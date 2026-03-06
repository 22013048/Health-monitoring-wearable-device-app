class SensorReading {
  final double bpm; // Heart rate
  final double spo2; // SpO2
  final double bodyTemp; // Object temperature (from MLX90614)
  final double roomTemp; // Ambient temperature (from MLX90614)
  final int steps; // Step count

  SensorReading({
    required this.bpm,
    required this.spo2,
    required this.bodyTemp,
    required this.roomTemp,
    required this.steps,
  });

  // Factory constructor to create a SensorReading from a map
  factory SensorReading.fromMap(Map<String, dynamic> data) {
    // Ensure non-nullable values by checking if the keys exist and providing defaults
    return SensorReading(
      bpm: (data['heartRate'] ?? 0.0).toDouble(), // Heart rate from 'heartRate'
      spo2: (data['spo2'] ?? 0.0).toDouble(), // SpO2 from 'spo2'
      bodyTemp: (data['objectTemp'] ?? 0.0)
          .toDouble(), // Object temperature from 'objectTemp'
      roomTemp: (data['ambientTemp'] ?? 0.0)
          .toDouble(), // Ambient temperature from 'ambientTemp'
      steps: int.tryParse(data['stepCount'] ?? "0") ??
          0, // Step count from 'stepCount'
    );
  }

  // Convert the SensorReading to a map for easy serialization or further use
  Map<String, dynamic> toMap() {
    return {
      'bpm': bpm,
      'spo2': spo2,
      'bodyTemp': bodyTemp,
      'roomTemp': roomTemp,
      'steps': steps,
    };
  }
}
