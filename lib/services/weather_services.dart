import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mosam_app/secret.dart';

class WeatherService {
  

  Future<Map<String, dynamic>> fetchWeather(String city) async {
    final url = 'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric';
    final response = await http.get(Uri.parse(url));

    if(response.statusCode == 200){
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load weather');
    }
  }

  Future<List<dynamic>> fetchForecast(String city, String type) async {
    final url = 'https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=metric';
    final response = await http.get(Uri.parse(url));

    if(response.statusCode == 200){
      final data = json.decode(response.body);

      if(type == '5days'){
        final List<dynamic> uniqueDays = [];
        final Set<String> addedDates = {};

        for(var item in data['list']){
          String date = item['dt_txt'].split(' ')[0];
          if(!addedDates.contains(date)){
            uniqueDays.add({
              'temp': item['main']?['temp'] ?? 0,
              'description': item['weather'][0]?['description'] ?? 'N/A',
              'main': item['weather'][0]?['main'] ?? 'Clear',
              'time': date,
            });
            addedDates.add(date);
          }
          if(uniqueDays.length == 5) break;
        }
        return uniqueDays;
      } else {
        // 12 hours
        return data['list'].take(12).map((item){
          return {
            'temp': item['main']?['temp'] ?? 0,
            'description': item['weather'][0]?['description'] ?? 'N/A',
            'main': item['weather'][0]?['main'] ?? 'Clear',
            'time': item['dt_txt'] ?? '',
          };
        }).toList();
      }
    } else {
      throw Exception('Failed to load forecast');
    }
  }
}
