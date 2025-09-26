
import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static const String _apiKey = 'c3546aea86ac4befa4b10150025';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/forecast';

  Future<List<Map<String, dynamic>>> fetchHourlyForecast({
    required double lat,
    required double lon,
  }) async {
    final url = Uri.parse('$_baseUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=metric');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> list = data['list'];
      return list.take(4).map((item) {
        return {
          'time': item['dt_txt'], // "2025-07-28 14:00:00"
          'temp': '${item['main']['temp'].round()}°C',
          'icon': item['weather'][0]['icon'], // <-- This is fixed!
        };
      }).toList();
    } else {
      throw Exception('Failed to fetch weather data');
    }
  }
}
