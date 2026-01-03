import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static const String apiKey = '4df104aa29c8896acbb140241be0c563'; 
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  // Fetch weather for any city
  static Future<Map<String, dynamic>> getCurrentWeather({
    String city = 'Pune',
    String country = 'IN',
  }) async {
    try {
      final url = Uri.parse('$baseUrl?q=$city,$country&appid=$apiKey&units=metric');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        // Better error handling with specific error message
        final errorData = json.decode(response.body);
        throw Exception('Failed to load weather: ${errorData['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }

  // Get weather condition (with null safety)
  static String getWeatherCondition(Map<String, dynamic> weatherData) {
    return weatherData['weather']?[0]?['main']?.toString().toLowerCase() ?? 'unknown';
  }

  // Get temperature (with null safety)
  static double getTemperature(Map<String, dynamic> weatherData) {
    return (weatherData['main']?['temp'] ?? 0).toDouble();
  }

  // Get humidity (with null safety)
  static int getHumidity(Map<String, dynamic> weatherData) {
    return weatherData['main']?['humidity'] ?? 0;
  }

  // Get weather description (with null safety)
  static String getWeatherDescription(Map<String, dynamic> weatherData) {
    return weatherData['weather']?[0]?['description']?.toString() ?? 'No description available';
  }

  // Get wind speed (with null safety)
  static double getWindSpeed(Map<String, dynamic> weatherData) {
    return (weatherData['wind']?['speed'] ?? 0).toDouble();
  }

  // Optional: Get weather icon code
  static String getWeatherIcon(Map<String, dynamic> weatherData) {
    return weatherData['weather']?[0]?['icon']?.toString() ?? '';
  }
}