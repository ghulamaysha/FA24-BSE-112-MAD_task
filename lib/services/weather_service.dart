
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {

  Future<WeatherModel> getWeather(String city) async {

    // Step 1: Get city coordinates

    final geoUrl = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': city,
        'count': '1',
        'language': 'en',
        'format': 'json',
      },
    );

    final geoResponse = await http.get(geoUrl);

    if (geoResponse.statusCode != 200) {
      throw Exception('Unable to find city');
    }

    final geoData = jsonDecode(geoResponse.body);

    if (geoData['results'] == null ||
        (geoData['results'] as List).isEmpty) {
      throw Exception('City not found');
    }

    final location = geoData['results'][0];

    final cityName = location['name'];
    final latitude = location['latitude'];
    final longitude = location['longitude'];

    // Step 2: Get current weather

    final weatherUrl = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
      },
    );

    final weatherResponse = await http.get(weatherUrl);

    if (weatherResponse.statusCode != 200) {
      throw Exception('Unable to fetch weather');
    }

    final weatherData = jsonDecode(weatherResponse.body);
    final current = weatherData['current'];

    final code = (current['weather_code'] as num).toInt();

    return WeatherModel(
      cityName: cityName,
      temperature:
          (current['temperature_2m'] as num).toDouble(),
      condition: getCondition(code),
      humidity:
          (current['relative_humidity_2m'] as num).toInt(),
      windSpeed:
          (current['wind_speed_10m'] as num).toDouble(),
      feelsLike:
          (current['apparent_temperature'] as num).toDouble(),
    );
  }

  // Convert weather code into condition

  String getCondition(int code) {

    if (code == 0) return 'Clear Sky';

    if (code <= 3) return 'Partly Cloudy';

    if (code == 45 || code == 48) return 'Foggy';

    if (code >= 51 && code <= 57) return 'Drizzle';

    if (code >= 61 && code <= 67) return 'Rainy';

    if (code >= 71 && code <= 77) return 'Snowy';

    if (code >= 80 && code <= 82) return 'Rain Showers';

    if (code == 85 || code == 86) return 'Snow Showers';

    if (code >= 95 && code <= 99) return 'Thunderstorm';

    return 'Unknown';
  }
}
