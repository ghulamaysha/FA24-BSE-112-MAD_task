
class WeatherModel {
  final int? id;
  final String cityName;
  final double temperature;
  final String condition;
  final int humidity;
  final double windSpeed;
  final double feelsLike;

  WeatherModel({
    this.id,
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
    required this.feelsLike,
  });

  // Convert object into Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'cityName': cityName,
      'temperature': temperature,
      'condition': condition,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'feelsLike': feelsLike,
    };
  }

  // Convert SQLite Map into object
  factory WeatherModel.fromMap(Map<String, dynamic> map) {
    return WeatherModel(
      id: map['id'] as int?,
      cityName: map['cityName'] as String,
      temperature: (map['temperature'] as num).toDouble(),
      condition: map['condition'] as String,
      humidity: (map['humidity'] as num).toInt(),
      windSpeed: (map['windSpeed'] as num).toDouble(),
      feelsLike: (map['feelsLike'] as num).toDouble(),
    );
  }
}
