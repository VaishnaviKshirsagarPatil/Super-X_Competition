import 'dart:math';

// ✅ SINGLE Fort Recommendation Model (ONLY DEFINE HERE)
class FortRecommendation {
  final String name;
  final String reason;
  final String bestTime;
  final String imageUrl;
  final String location;

  FortRecommendation({
    required this.name,
    required this.reason,
    required this.bestTime,
    required this.imageUrl,
    required this.location,
  });
}

// Fort Data Model
class Fort {
  final String name;
  final String location;
  final String district;
  final int altitude; // in meters
  final String difficulty; // Easy, Moderate, Difficult
  final List<String> idealWeather; // Weather conditions
  final String bestTimeForClear;
  final String bestTimeForRain;
  final String bestTimeForHot;
  final String imageUrl;

  Fort({
    required this.name,
    required this.location,
    required this.district,
    required this.altitude,
    required this.difficulty,
    required this.idealWeather,
    required this.bestTimeForClear,
    required this.bestTimeForRain,
    required this.bestTimeForHot,
    required this.imageUrl,
  });
}

class FortRecommender {
  // Maharashtra Forts Database
  static final List<Fort> forts = [
    Fort(
      name: 'Shivneri Fort',
      location: 'Junnar',
      district: 'Pune',
      altitude: 1312,
      difficulty: 'Easy',
      idealWeather: ['clear', 'clouds', 'mist'],
      bestTimeForClear: '6:00 AM',
      bestTimeForRain: '8:00 AM',
      bestTimeForHot: '5:00 PM',
      imageUrl: 'assets/forts/shivneri.jpg',
    ),
    Fort(
      name: 'Torna Fort',
      location: 'Velha',
      district: 'Pune',
      altitude: 1403,
      difficulty: 'Difficult',
      idealWeather: ['clear', 'clouds'],
      bestTimeForClear: '5:00 AM',
      bestTimeForRain: '7:00 AM',
      bestTimeForHot: '4:00 PM',
      imageUrl: 'assets/forts/torna.jpg',
    ),
    Fort(
      name: 'Raigad Fort',
      location: 'Mahad',
      district: 'Raigad',
      altitude: 1356,
      difficulty: 'Moderate',
      idealWeather: ['clear', 'clouds'],
      bestTimeForClear: '6:00 AM',
      bestTimeForRain: '9:00 AM',
      bestTimeForHot: '4:30 PM',
      imageUrl: 'assets/forts/raigad.jpg',
    ),
    Fort(
      name: 'Rajgad Fort',
      location: 'Gunjavane',
      district: 'Pune',
      altitude: 1376,
      difficulty: 'Moderate',
      idealWeather: ['clear', 'clouds'],
      bestTimeForClear: '5:30 AM',
      bestTimeForRain: '8:30 AM',
      bestTimeForHot: '4:00 PM',
      imageUrl: 'assets/forts/rajgad.jpg',
    ),
    Fort(
      name: 'Sinhagad Fort',
      location: 'Pune',
      district: 'Pune',
      altitude: 1312,
      difficulty: 'Easy',
      idealWeather: ['clear', 'clouds', 'rain', 'mist'],
      bestTimeForClear: '6:30 AM',
      bestTimeForRain: '7:30 AM',
      bestTimeForHot: '5:30 PM',
      imageUrl: 'assets/forts/sinhagad.jpg',
    ),
    Fort(
      name: 'Pratapgad Fort',
      location: 'Mahabaleshwar',
      district: 'Satara',
      altitude: 1080,
      difficulty: 'Moderate',
      idealWeather: ['clouds', 'mist', 'rain'],
      bestTimeForClear: '7:00 AM',
      bestTimeForRain: '8:00 AM',
      bestTimeForHot: '5:00 PM',
      imageUrl: 'assets/forts/pratapgad.jpg',
    ),
    Fort(
      name: 'Panhala Fort',
      location: 'Panhala',
      district: 'Kolhapur',
      altitude: 845,
      difficulty: 'Easy',
      idealWeather: ['clear', 'clouds', 'rain'],
      bestTimeForClear: '7:00 AM',
      bestTimeForRain: '9:00 AM',
      bestTimeForHot: '5:30 PM',
      imageUrl: 'assets/forts/panhala.jpg',
    ),
    Fort(
      name: 'Sindhudurg Fort',
      location: 'Malvan',
      district: 'Sindhudurg',
      altitude: 0,
      difficulty: 'Easy',
      idealWeather: ['clear', 'clouds'],
      bestTimeForClear: '8:00 AM',
      bestTimeForRain: '10:00 AM',
      bestTimeForHot: '6:00 PM',
      imageUrl: 'assets/forts/sindhudurg.jpg',
    ),
    Fort(
      name: 'Harihar Fort',
      location: 'Nashik',
      district: 'Nashik',
      altitude: 1120,
      difficulty: 'Difficult',
      idealWeather: ['clear', 'clouds'],
      bestTimeForClear: '5:30 AM',
      bestTimeForRain: '7:00 AM',
      bestTimeForHot: '4:00 PM',
      imageUrl: 'assets/forts/harihar.jpg',
    ),
    Fort(
      name: 'Daulatabad Fort',
      location: 'Aurangabad',
      district: 'Aurangabad',
      altitude: 500,
      difficulty: 'Moderate',
      idealWeather: ['clear', 'clouds'],
      bestTimeForClear: '7:00 AM',
      bestTimeForRain: '9:00 AM',
      bestTimeForHot: '5:00 PM',
      imageUrl: 'assets/forts/daulatabad.jpg',
    ),
  ];

  // Recommend fort based on weather conditions with daily rotation
  static FortRecommendation getRecommendation({
    required String weatherCondition,
    required double temperature,
    required int humidity,
  }) {
    List<Fort> suitableForts = [];
    String weatherCategory = _categorizeWeather(weatherCondition, temperature, humidity);

    // Filter forts based on weather
    switch (weatherCategory) {
      case 'clear_cool':
        suitableForts = forts.where((f) => 
          f.idealWeather.contains('clear') && 
          (f.difficulty == 'Moderate' || f.difficulty == 'Difficult')
        ).toList();
        break;

      case 'clear_hot':
        suitableForts = forts.where((f) => 
          f.altitude < 600 || f.difficulty == 'Easy'
        ).toList();
        break;

      case 'rainy':
        suitableForts = forts.where((f) => 
          f.idealWeather.contains('rain') || f.idealWeather.contains('mist')
        ).toList();
        break;

      case 'cloudy':
        suitableForts = forts.where((f) => 
          f.idealWeather.contains('clouds') || f.idealWeather.contains('mist')
        ).toList();
        break;

      default:
        suitableForts = forts.where((f) => f.difficulty == 'Easy').toList();
    }

    if (suitableForts.isEmpty) {
      suitableForts = forts;
    }

    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    final selectedFort = suitableForts[dayOfYear % suitableForts.length];

    String reason = _generateReason(weatherCategory, selectedFort);
    String bestTime = _getBestTime(weatherCategory, selectedFort);

    return FortRecommendation(
      name: selectedFort.name,
      reason: reason,
      bestTime: bestTime,
      imageUrl: selectedFort.imageUrl,
      location: selectedFort.district,
    );
  }

  static String _categorizeWeather(String condition, double temp, int humidity) {
    condition = condition.toLowerCase();

    if (condition.contains('rain') || condition.contains('drizzle') || humidity > 85) {
      return 'rainy';
    } else if (condition.contains('clear') && temp < 28) {
      return 'clear_cool';
    } else if (condition.contains('clear') && temp >= 28) {
      return 'clear_hot';
    } else if (condition.contains('cloud') || condition.contains('mist') || condition.contains('fog')) {
      return 'cloudy';
    }
    
    return 'default';
  }

  static String _generateReason(String weatherCategory, Fort fort) {
    switch (weatherCategory) {
      case 'clear_cool':
        return 'Perfect weather for ${fort.altitude > 1200 ? 'high altitude' : ''} trekking 🌤';
      case 'clear_hot':
        return fort.altitude < 600 
          ? 'Coastal breeze makes it pleasant ☀'
          : 'Evening trek recommended in hot weather 🌅';
      case 'rainy':
        return 'Monsoon magic with lush greenery 🌧';
      case 'cloudy':
        return 'Cloudy weather perfect for scenic views';
      default:
        return 'Great weather for fort exploration 🏰';
    }
  }

  static String _getBestTime(String weatherCategory, Fort fort) {
    switch (weatherCategory) {
      case 'clear_cool':
        return fort.bestTimeForClear;
      case 'clear_hot':
        return fort.bestTimeForHot;
      case 'rainy':
        return fort.bestTimeForRain;
      case 'cloudy':
        return fort.bestTimeForClear;
      default:
        return fort.bestTimeForClear;
    }
  }

  static List<Fort> getAllForts() => forts;
  
  static List<Fort> searchForts(String query) {
    query = query.toLowerCase();
    return forts.where((fort) =>
      fort.name.toLowerCase().contains(query) ||
      fort.location.toLowerCase().contains(query) ||
      fort.district.toLowerCase().contains(query)
    ).toList();
  }

  static List<Fort> getFortsByDifficulty(String difficulty) {
    return forts.where((fort) => fort.difficulty == difficulty).toList();
  }

  static List<Fort> getFortsByDistrict(String district) {
    return forts.where((fort) => fort.district == district).toList();
  }
}