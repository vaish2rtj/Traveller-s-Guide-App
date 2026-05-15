import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "258abc98df3489d2f62b0770c46791af"; // Get this from openweathermap.org

  Future<Map<String, dynamic>> fetchWeather(String city) async {
    final url = 'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric';
    
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Failed to load weather");
      }
    } catch (e) {
      return {}; // Return empty on error
    }
  }
}