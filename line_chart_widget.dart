import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/sensor_reading.dart';

class LineChartWidget extends StatelessWidget {
  final List<SensorReading> readings;
  final double Function(SensorReading) valueSelector;
  final Color color;

  const LineChartWidget({
    Key? key,
    required this.readings,
    required this.valueSelector,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true),
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: readings
                .asMap()
                .entries
                .map((entry) =>
                    FlSpot(entry.key.toDouble(), valueSelector(entry.value)))
                .toList(),
            isCurved: true,
            color: color, // Use 'color' directly
            barWidth: 4,
            belowBarData: BarAreaData(show: false),
          ),
        ],
      ),
    );
  }
}
