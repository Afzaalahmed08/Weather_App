import 'package:flutter/material.dart';
import 'package:mosam_app/screens/forecast.dart';
import 'package:mosam_app/services/weather_services.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService weatherService = WeatherService();
  Map<String, dynamic>? weather;
  final TextEditingController cityController = TextEditingController();
  bool isLoading = false;

  String getWeatherIcon(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return 'assets/icons/sun.png';
      case 'clouds':
        return 'assets/icons/cloudy.png';
      case 'rain':
        return 'assets/icons/rainy.png';
      case 'thunderstorm':
        return 'assets/icons/thunder.png';
      default:
        return 'assets/icons/sun.png';
    }
  }

  void getWeather() async {
    if (cityController.text.trim().isEmpty) return;

    setState(() => isLoading = true);

    try {
      final data = await weatherService.fetchWeather(
        cityController.text.trim(),
      );
      setState(() {
        weather = data;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('City not found or API error')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.lightBlue],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: isLoading
              ? const CircularProgressIndicator()
              : SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Search Row
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: cityController,
                              decoration: InputDecoration(
                                hintText: 'Enter city name',
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.8),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: getWeather,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Search',
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // Weather Card
                      if (weather != null)
                        Container(
                          width: 320,
                          padding: const EdgeInsets.symmetric(
                            vertical: 30,
                            horizontal: 20,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                weather!['name'] ?? '',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${weather!['main']?['temp'] ?? ''} °C',
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                weather!['weather']?[0]?['description'] ?? '',
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Image.asset(
                                getWeatherIcon(
                                  weather!['weather'][0]?['main'] ?? '',
                                ),
                                width: 100,
                                height: 100,
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),

                      // Extra Info Card
                      if (weather != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 20,
                            horizontal: 20,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              // Wind
                              Column(
                                children: [
                                  Image.asset(
                                    'assets/icons/wind.png',
                                    width: 30,
                                    height: 30,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${weather!['wind']?['speed'] ?? ''} m/s',
                                  ),
                                  const SizedBox(height: 5),
                                  const Text('Wind'),
                                ],
                              ),
                              // Humidity
                              Column(
                                children: [
                                  Image.asset(
                                    'assets/icons/humidity.png',
                                    width: 30,
                                    height: 30,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${weather!['main']?['humidity'] ?? ''}%',
                                  ),
                                  const SizedBox(height: 5),
                                  const Text('Humidity'),
                                ],
                              ),
                              // Feels Like
                              Column(
                                children: [
                                  Image.asset(
                                    'assets/icons/feels.png',
                                    width: 30,
                                    height: 30,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${weather!['main']?['feels_like'] ?? ''} °C',
                                  ),
                                  const SizedBox(height: 5),
                                  const Text('Feels Like'),
                                ],
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),

                      // Forecast Buttons
                      if (weather != null)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ForecastScreen(
                                      city: weather!['name'],
                                      type: '5days',
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 25,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Next 5 Days',
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ForecastScreen(
                                      city: weather!['name'],
                                      type: '12hours',
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 25,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Next 12 Hours',
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
