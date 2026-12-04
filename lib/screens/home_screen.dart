
import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../database/database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final TextEditingController cityController =
      TextEditingController(text: 'Islamabad');

  final WeatherService weatherService = WeatherService();

  WeatherModel? weather;

  List<WeatherModel> history = [];

  bool isLoading = false;

  String errorMessage = '';

  @override
  void initState() {
    super.initState();

    loadHistory();
    searchWeather();
  }

  // Search weather by city

  Future<void> searchWeather() async {

    final city = cityController.text.trim();

    if (city.isEmpty) {
      setState(() {
        errorMessage = 'Please enter a city name';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {

      final result = await weatherService.getWeather(city);

      await DatabaseHelper.instance.insertWeather(result);

      final savedHistory =
          await DatabaseHelper.instance.getWeatherHistory();

      if (!mounted) return;

      setState(() {
        weather = result;
        history = savedHistory;
        isLoading = false;
      });

    } catch (e) {

      if (!mounted) return;

      setState(() {
        errorMessage =
            'City not found or internet connection failed';
        isLoading = false;
      });
    }
  }

  // Load saved history

  Future<void> loadHistory() async {

    try {
      final savedHistory =
          await DatabaseHelper.instance.getWeatherHistory();

      if (!mounted) return;

      setState(() {
        history = savedHistory;
      });
    } catch (e) {
      debugPrint('History error: $e');
    }
  }

  // Delete history record

  Future<void> deleteHistory(int id) async {

    await DatabaseHelper.instance.deleteWeather(id);

    await loadHistory();
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  // Weather detail widget

  Widget weatherDetail(
      IconData icon, String title, String value) {

    return Column(
      children: [

        Icon(
          icon,
          color: Colors.white,
          size: 28,
        ),

        const SizedBox(height: 8),

        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF2F6FC),

      appBar: AppBar(
        title: const Text(
          'WeatherNow',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2878B9),
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [

            // City Search

            Row(
              children: [

                Expanded(
                  child: TextField(
                    controller: cityController,

                    decoration: InputDecoration(
                      hintText: 'Enter city name',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),

                    onSubmitted: (_) => searchWeather(),
                  ),
                ),

                const SizedBox(width: 8),

                ElevatedButton(
                  onPressed:
                      isLoading ? null : searchWeather,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2878B9),
                    foregroundColor: Colors.white,

                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                      horizontal: 14,
                    ),
                  ),

                  child: const Text('Search'),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Loading indicator

            if (isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),

            // Error message

            if (errorMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),

                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Text(
                  errorMessage,
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ),

            const SizedBox(height: 10),

            // Weather Card

            if (weather != null)

              Container(
                padding: const EdgeInsets.all(24),

                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF2878B9),
                      Color(0xFF55A7DF),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),

                  borderRadius: BorderRadius.circular(22),
                ),

                child: Column(
                  children: [

                    const Text(
                      'Current Weather',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      weather!.cityName,

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Icon(
                      Icons.cloud,
                      color: Colors.white,
                      size: 65,
                    ),

                    Text(
                      '${weather!.temperature.toStringAsFixed(1)}°C',

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      weather!.condition,

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                      ),
                    ),

                    const SizedBox(height: 28),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceAround,

                      children: [

                        weatherDetail(
                          Icons.water_drop,
                          'Humidity',
                          '${weather!.humidity}%',
                        ),

                        weatherDetail(
                          Icons.air,
                          'Wind',
                          '${weather!.windSpeed} km/h',
                        ),

                        weatherDetail(
                          Icons.thermostat,
                          'Feels Like',
                          '${weather!.feelsLike.toStringAsFixed(1)}°C',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 25),

            // Saved Weather History

            const Text(
              'Saved Weather History',

              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (history.isEmpty)

              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),

                  child: Text(
                    'No saved weather records yet',
                  ),
                ),
              ),

            ...history.map((item) {

              return Card(
                color: Colors.white,

                child: ListTile(

                  leading: const Icon(
                    Icons.location_city,
                    color: Color(0xFF2878B9),
                  ),

                  title: Text(
                    item.cityName,

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Text(
                    '${item.temperature.toStringAsFixed(1)}°C - ${item.condition}',
                  ),

                  trailing: IconButton(

                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),

                    onPressed: item.id == null
                        ? null
                        : () => deleteHistory(item.id!),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
