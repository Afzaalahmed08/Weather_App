import 'package:flutter/material.dart';
import 'package:mosam_app/services/weather_services.dart';

class ForecastScreen extends StatefulWidget {
  final String city;
  final String type;

  const ForecastScreen({super.key, required this.city, required this.type});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final WeatherService weatherService = WeatherService();
  List<dynamic>? forecast;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getForecast();
  }

  void getForecast() async {
    try {
      final data = await weatherService.fetchForecast(widget.city, widget.type);
      setState(() {
        forecast = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Forecast data not found'))
      );
    }
  }

  String getWeatherIcon(String main) {
    switch(main.toLowerCase()) {
      case 'clear': return 'assets/icons/sun.png';
      case 'clouds': return 'assets/icons/cloudy.png';
      case 'rain': return 'assets/icons/rainy.png';
      case 'thunderstorm': return 'assets/icons/thunder.png';
      default: return 'assets/icons/sun.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.type == '5days' ? '5 Days' : '12 Hours'} Forecast',
        style: TextStyle(
          fontWeight: FontWeight.w600
        ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blueAccent ,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.lightBlue],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : forecast == null || forecast!.isEmpty
                ? const Center(child: Text('No data available'))
                : ListView.builder(
                    itemCount: forecast!.length,
                    itemBuilder: (_, index) {
                      final item = forecast![index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        child: ListTile(
                          leading: Image.asset(
                            getWeatherIcon(item['main']),
                            width: 40,
                            height: 40,
                          ),
                          title: Text('${item['temp']} °C'),
                          subtitle: Text(item['description']),
                          trailing: Text(item['time']),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
