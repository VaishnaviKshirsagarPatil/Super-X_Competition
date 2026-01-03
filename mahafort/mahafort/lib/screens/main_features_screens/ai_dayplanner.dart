import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

// ==================== MODELS ====================

class ItineraryItem {
  final String time;
  final String attraction;
  final double duration;
  final String description;
  final List<String> tips;

  ItineraryItem(
      this.time, this.attraction, this.duration, this.description, this.tips);

  factory ItineraryItem.fromJson(Map<String, dynamic> json) {
    double parsedDuration = 1.0;
    
    if (json['duration'] != null) {
      if (json['duration'] is num) {
        parsedDuration = (json['duration'] as num).toDouble();
      } else if (json['duration'] is String) {
        parsedDuration = double.tryParse(json['duration']) ?? 1.0;
      }
    }
    
    return ItineraryItem(
      json['time'] ?? '',
      json['attraction'] ?? '',
      parsedDuration,
      json['description'] ?? '',
      json['tips'] != null ? List<String>.from(json['tips']) : [],
    );
  }

  // Helper method to format duration in user-friendly way
  String getFormattedDuration() {
    if (duration % 1 == 0) {
      // Whole number
      int hours = duration.toInt();
      return '$hours hour${hours > 1 ? 's' : ''}';
    } else {
      // Has decimal part
      int hours = duration.floor();
      int minutes = ((duration - hours) * 60).round();
      
      if (hours == 0) {
        return '$minutes minute${minutes > 1 ? 's' : ''}';
      } else if (minutes == 0) {
        return '$hours hour${hours > 1 ? 's' : ''}';
      } else {
        return '$hours hour${hours > 1 ? 's' : ''} $minutes minute${minutes > 1 ? 's' : ''}';
      }
    }
  }
}

class Interest {
  final String id;
  final String label;
  final String emoji;
  Interest(this.id, this.label, this.emoji);
}

class FortInfo {
  final String name;
  final String city;
  FortInfo(this.name, this.city);
}

// ==================== GEMINI SERVICE ====================

class GeminiService {
  final String apiKey;
  GeminiService(this.apiKey);

  Future<List<ItineraryItem>> generatePlanner({
    required String date,
    required String time,
    required double duration,
    required int groupSize,
    required String fitnessLevel,
    required List<String> interests,
    required List<String> mustSeeAttractions,
    required List<String> accessibility,
    required String selectedCity,
  }) async {
    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1/models/gemini-2.0-flash:generateContent?key=$apiKey');

    final prompt = '''Generate a detailed day itinerary in JSON array format for visiting forts in Maharashtra, India. Each item must have these keys: time, attraction, duration (in hours as number - can be decimal like 1.5), description, tips (array of strings).

Input parameters:
- City/Region: $selectedCity
- Date: $date
- Start Time: $time
- Total Duration: ${duration.toInt()} hours
- Group Size: $groupSize people
- Fitness Level: $fitnessLevel
- Interests: ${interests.isEmpty ? 'General sightseeing' : interests.join(', ')}
- Must-See Attractions: ${mustSeeAttractions.isEmpty ? 'Any suitable forts in $selectedCity' : mustSeeAttractions.join(', ')}
- Accessibility Needs: ${accessibility.isEmpty ? 'None specified' : accessibility.join(', ')}

IMPORTANT FORT SELECTION RULES:
- If specific forts are mentioned in Must-See Attractions, create a detailed plan for those forts ONLY
- If "Other" is selected, you MUST suggest ONE fort from this list based on the city and user preferences: Shivneri, Torna, Raigad, Rajgad, Sinhagad, Purandar, Pratapgad, Ajinkyatara, Panhala, Vijaydurg, Sindhudurg, Karnala, Harihar, Vikramgad, Daulatabad, Ahmednagar, Mahuli, Gorakhgad, Sewri
- For the selected/suggested fort, create a detailed itinerary covering major viewpoints, structures, temples, caves, and attractions WITHIN that specific fort
- Each stop should be an actual location or landmark INSIDE the fort (e.g., "Rajgad Fort - Suvela Machi", "Rajgad Fort - Balekilla", "Rajgad Fort - Padmavati Temple")
- Use the fitness level to determine trek difficulty and pace
- Consider the interests when describing attractions within the fort
- Factor in accessibility needs when planning routes within the fort
- CRITICAL: duration must be a NUMBER (not string), can be decimal like 1.5 or 2.0

Create 4-6 itinerary items spread throughout the day covering different areas and attractions within the fort complex. Return ONLY valid JSON array, no other text.

Example format for Rajgad Fort:
[
  {
    "time": "07:00 AM",
    "attraction": "Rajgad Fort - Main Entrance & Trek Start",
    "duration": 2,
    "description": "Begin your trek from the base village. The ascent takes about 1.5-2 hours through scenic mountain paths.",
    "tips": ["Start early to avoid afternoon heat", "Carry 2-3 liters of water per person"]
  },
  {
    "time": "09:00 AM",
    "attraction": "Rajgad Fort - Suvela Machi (Plateau)",
    "duration": 1,
    "description": "First plateau offering panoramic views of surrounding valleys and forts like Torna.",
    "tips": ["Great spot for photography", "Rest and hydrate here"]
  },
  {
    "time": "10:00 AM",
    "attraction": "Rajgad Fort - Padmavati Temple",
    "duration": 1.5,
    "description": "Ancient temple dedicated to Goddess Padmavati, showcasing Maratha architecture.",
    "tips": ["Respectful attire required", "Remove footwear before entering"]
  }
]''';

    final body = jsonEncode({
      "contents": [
        {
          "parts": [
            {"text": prompt}
          ]
        }
      ],
      "generationConfig": {
        "temperature": 0.7,
        "maxOutputTokens": 1500,
      }
    });

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Status Code: ${response.statusCode}');
      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
          
          if (jsonResponse['candidates'] != null &&
              (jsonResponse['candidates'] as List).isNotEmpty) {
            final content = jsonResponse['candidates'][0]['content']['parts'][0]['text'];
            
            final jsonMatch = RegExp(r'\[[\s\S]*\]').firstMatch(content);
            if (jsonMatch != null) {
              final jsonStr = jsonMatch.group(0)!;
              print('Extracted JSON: $jsonStr');
              final List<dynamic> data = jsonDecode(jsonStr);
              
              return data
                  .map((item) => ItineraryItem.fromJson(item as Map<String, dynamic>))
                  .toList();
            }
          }
          
          throw Exception('Invalid response structure from API');
        } catch (e) {
          print('Parsing error: $e');
          throw Exception('Failed to parse itinerary: $e');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMsg = errorBody['error']?['message'] ?? response.body;
        throw Exception('API Error ${response.statusCode}: $errorMsg');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}

// ==================== MAIN WIDGET ====================

class AiDayplanner extends StatelessWidget {
  const AiDayplanner({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DayPlannerScreen(),
    );
  }
}

// ==================== DAY PLANNER SCREEN ====================

class DayPlannerScreen extends StatefulWidget {
  const DayPlannerScreen({super.key});

  @override
  State<DayPlannerScreen> createState() => _DayPlannerScreenState();
}

class _DayPlannerScreenState extends State<DayPlannerScreen> with TickerProviderStateMixin {
  int currentStep = 0;
  String selectedCity = '';
  DateTime? selectedDate;
  TimeOfDay selectedTime = const TimeOfDay(hour: 7, minute: 0);
  double duration = 4.0;
  int groupSize = 2;
  String fitnessLevel = 'medium';
  List<String> selectedInterests = [];
  List<String> selectedAccessibility = [];
  List<String> mustSeeAttractions = [];
  String customFortName = '';
  final TextEditingController customFortController = TextEditingController();

  bool showItinerary = false;
  bool isLoading = false;
  List<ItineraryItem> generatedItinerary = [];

  late AnimationController _sparkleController;
  late AnimationController _pulseController;
  late AnimationController _fadeController;

  final String geminiApiKey = 'AIzaSyAgs7TKD-QP4KNL3VFK7lGrghKJ52x3t_A';

  final List<Interest> interests = [
    Interest('history', 'History', '📚'),
    Interest('architecture', 'Architecture', '🏛'),
    Interest('photography', 'Photography', '📸'),
    Interest('art', 'Art & Culture', '🎨'),
    Interest('nature', 'Nature & Views', '🌳'),
    Interest('trekking', 'Trekking/Hike', '🥾'),
  ];

  final Map<String, List<String>> cityFortsMap = {
    'Pune': ['Shivneri', 'Torna', 'Raigad', 'Rajgad', 'Sinhagad', 'Purandar'],
    'Satara': ['Pratapgad', 'Ajinkyatara'],
    'Kolhapur': ['Panhala'],
    'Ratnagiri': ['Vijaydurg'],
    'Sindhudurg': ['Sindhudurg'],
    
    'Nashik': ['Harihar',],
    'Aurangabad': ['Daulatabad'],
   
   
  };

  final List<String> accessibilityOptions = [
    'Ropeway Required / Preferred',
    'Paved Path Required (Avoid Rock/Mud)',
    'Frequent Rest Stops Needed',
    'Extra Time for Ascent/Descent (+1hr)',
    'Carry First Aid / Medical Kit'
  ];

  @override
  void initState() {
    super.initState();
    
    _sparkleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    customFortController.dispose();
    _sparkleController.dispose();
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  List<String> getFortsForCity() {
    if (selectedCity.isEmpty) return ['Other'];
    final forts = cityFortsMap[selectedCity] ?? [];
    return [...forts.map((f) => '$f Fort'), 'Other'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: showItinerary ? _buildItineraryView() : _buildPlannerView(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      leading: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: const Icon(Icons.arrow_back, color: Colors.black),
      ),
      backgroundColor: const Color.fromARGB(255, 248, 116, 67),
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RotationTransition(
            turns: _sparkleController,
            child: const Icon(Icons.auto_awesome, color: Colors.black, size: 24),
          ),
          const SizedBox(width: 10),
          Text(
            "AI Day Planner",
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlannerView() {
    return Column(
      children: [
        _buildProgressIndicator(),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.2, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _buildStepContent(),
              ),
            ),
          ),
        ),
        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFFF87443).withOpacity(0.1), Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              bool isActive = currentStep >= index;
              bool isCompleted = currentStep > index;
              return Row(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: isActive ? 1.0 : 0.0),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: 0.8 + (value * 0.2),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: isActive
                                ? const LinearGradient(
                                    colors: [Color(0xFFF87443), Color(0xFFFF8C5A)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isActive ? null : Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: isActive
                                    ? const Color(0xFFF87443).withOpacity(0.3)
                                    : Colors.grey.withOpacity(0.2),
                                blurRadius: 10 + (value * 5),
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: isCompleted
                                ? const Icon(Icons.check, color: Colors.black, size: 24)
                                : Text(
                                    '${index + 1}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isActive ? Colors.black : Colors.grey,
                                    ),
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (index < 3)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: currentStep > index ? 1.0 : 0.0),
                      duration: const Duration(milliseconds: 400),
                      builder: (context, value, child) {
                        return Container(
                          width: 40,
                          height: 3,
                          decoration: BoxDecoration(
                            gradient: value > 0
                                ? LinearGradient(
                                    colors: [
                                      Color.lerp(Colors.grey[300]!, const Color(0xFFF87443), value)!,
                                      Color.lerp(Colors.grey[300]!, const Color(0xFFFF8C5A), value)!,
                                    ],
                                  )
                                : null,
                            color: value == 0 ? Colors.grey[300] : null,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      },
                    ),
                ],
              );
            }),
          ),
          const SizedBox(height: 15),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              _getStepTitle(),
              key: ValueKey<int>(currentStep),
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFF87443),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStepTitle() {
    switch (currentStep) {
      case 0:
        return 'Select City/Region';
      case 1:
        return 'Trek & Group Details';
      case 2:
        return 'Your Interests & Activity';
      case 3:
        return 'Must-Sees & Needs';
      default:
        return '';
    }
  }

  Widget _buildStepContent() {
    switch (currentStep) {
      case 0:
        return _buildCitySelectionStep();
      case 1:
        return _buildBasicInfoStep();
      case 2:
        return _buildInterestsStep();
      case 3:
        return _buildPreferencesStep();
      default:
        return Container();
    }
  }

  Widget _buildCitySelectionStep() {
    return Column(
      key: const ValueKey<int>(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('🏙️ Select City/Region'),
        const SizedBox(height: 10),
        Text(
          'Choose the region you want to explore',
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 12,
          children: cityFortsMap.keys.map((city) {
            bool isSelected = selectedCity == city;
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedCity = city;
                  mustSeeAttractions.clear();
                  customFortName = '';
                  customFortController.clear();
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFFF87443), Color(0xFFFF8C5A)],
                        )
                      : null,
                  color: isSelected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : Colors.grey[300]!,
                    width: 2,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: const Color(0xFFF87443).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 1.0, end: isSelected ? 1.2 : 1.0),
                      duration: const Duration(milliseconds: 200),
                      builder: (context, scale, child) {
                        return Transform.scale(
                          scale: scale,
                          child: const Text('', style: TextStyle(fontSize: 22)),
                        );
                      },
                    ),
                    const SizedBox(width: 5),
                    Text(
                      city,
                      style: GoogleFonts.poppins(
                        color: isSelected ? Colors.black : Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBasicInfoStep() {
    return Column(
      key: const ValueKey<int>(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('📅 Visit Date'),
        const SizedBox(height: 10),
        _buildDatePicker(),
        const SizedBox(height: 20),
        _buildSectionTitle('⏰ Start Time'),
        const SizedBox(height: 10),
        _buildTimePicker(),
        const SizedBox(height: 20),
        _buildSectionTitle('⏳ Duration: ${duration.toInt()} hours'),
        const SizedBox(height: 10),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFFF87443),
            inactiveTrackColor: const Color(0xFFFFE5DC),
            thumbColor: const Color(0xFFF87443),
            overlayColor: const Color(0xFFF87443).withOpacity(0.2),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
          ),
          child: Slider(
            value: duration,
            min: 1,
            max: 24,
            divisions: 23,
            label: '${duration.toInt()}h',
            onChanged: (value) => setState(() => duration = value),
          ),
        ),
        const SizedBox(height: 20),
        _buildSectionTitle('👥 Group Size'),
        const SizedBox(height: 10),
        _buildGroupSizeInput(),
        const SizedBox(height: 20),
        _buildSectionTitle('💪 Fitness Level'),
        const SizedBox(height: 10),
        _buildFitnessLevelSelector(),
      ],
    );
  }

  Widget _buildInterestsStep() {
    return Column(
      key: const ValueKey<int>(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('✨ What interests you?'),
        const SizedBox(height: 10),
        Text(
          'Select all that apply for your fort experience',
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: interests.map((interest) {
            bool isSelected = selectedInterests.contains(interest.id);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected)
                    selectedInterests.remove(interest.id);
                  else
                    selectedInterests.add(interest.id);
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFFF87443), Color(0xFFFF8C5A)],
                        )
                      : null,
                  color: isSelected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : Colors.grey[300]!,
                    width: 2,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: const Color(0xFFF87443).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 1.0, end: isSelected ? 1.2 : 1.0),
                      duration: const Duration(milliseconds: 200),
                      builder: (context, scale, child) {
                        return Transform.scale(
                          scale: scale,
                          child: Text(interest.emoji, style: const TextStyle(fontSize: 22)),
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    Text(
                      interest.label,
                      style: GoogleFonts.poppins(
                        color: isSelected ? Colors.black : Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPreferencesStep() {
    final fortsForCity = getFortsForCity();
    
    return Column(
      key: const ValueKey<int>(3),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('🏰 Select Fort in $selectedCity'),
        const SizedBox(height: 10),
        Text(
          'Choose which fort(s) you want to explore',
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
        ),
        const SizedBox(height: 15),
        ...fortsForCity.map((attraction) {
          bool isSelected = mustSeeAttractions.contains(attraction);
          bool isOther = attraction == 'Other';
          return Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? const Color(0xFFF87443) : Colors.grey[300]!,
                    width: 2,
                  ),
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: const Color(0xFFF87443).withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ] : [],
                ),
                child: CheckboxListTile(
                  title: Text(attraction,
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500, fontSize: 14)),
                  value: isSelected,
                  activeColor: const Color(0xFFF87443),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onChanged: (_) {
                    setState(() {
                      if (isSelected) {
                        mustSeeAttractions.remove(attraction);
                        if (isOther) {
                          customFortName = '';
                          customFortController.clear();
                        }
                      } else {
                        mustSeeAttractions.add(attraction);
                      }
                    });
                  },
                ),
              ),
              if (isOther && isSelected)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF87443).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFF87443).withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          RotationTransition(
                            turns: _sparkleController,
                            child: const Icon(
                              Icons.psychology,
                              color: Color(0xFFF87443),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Let AI suggest a fort based on your preferences',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[600],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Available forts: Shivneri, Torna, Raigad, Rajgad, Sinhagad, Purandar, Pratapgad, Ajinkyatara, Panhala, Vijaydurg, Sindhudurg, Karnala, Harihar, Vikramgad, Daulatabad, Ahmednagar, Mahuli, Gorakhgad, Sewri',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        }).toList(),
        const SizedBox(height: 20),
        _buildSectionTitle('♿ Accessibility Needs'),
        const SizedBox(height: 15),
        ...accessibilityOptions.map((option) {
          bool isSelected = selectedAccessibility.contains(option);
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? const Color(0xFFF87443) : Colors.grey[300]!,
                width: 2,
              ),
              boxShadow: isSelected ? [
                BoxShadow(
                  color: const Color(0xFFF87443).withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ] : [],
            ),
            child: CheckboxListTile(
              title: Text(option,
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500, fontSize: 14)),
              value: isSelected,
              activeColor: const Color(0xFFF87443),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onChanged: (_) {
                setState(() {
                  if (isSelected)
                    selectedAccessibility.remove(option);
                  else
                    selectedAccessibility.add(option);
                });
              },
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
          fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: selectedDate ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Color(0xFFF87443),
                  onPrimary: Colors.white,
                  onSurface: Colors.black,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) setState(() => selectedDate = picked);
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFF87443), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF87443).withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
             
              decoration: BoxDecoration(
                color: const Color(0xFFF87443).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.calendar_today,
                  color: Color(0xFFF87443), size: 24),
            ),
            const SizedBox(width: 15),
            Text(
              selectedDate == null
                  ? 'Select Date'
                  : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
              style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker() {
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: selectedTime,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Color(0xFFF87443),
                  onPrimary: Colors.white,
                  onSurface: Colors.black,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) setState(() => selectedTime = picked);
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFF87443), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF87443).withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
            
              decoration: BoxDecoration(
                color: const Color(0xFFF87443).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.access_time,
                  color: Color(0xFFF87443), size: 24),
            ),
            const SizedBox(width: 15),
            Text(
                '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupSizeInput() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
            
            decoration: BoxDecoration(
              color: const Color(0xFFF87443).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.people, color: Color(0xFFF87443), size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: TextFormField(
              initialValue: groupSize.toString(),
              keyboardType: TextInputType.number,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Number of people',
                hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
              ),
              onChanged: (value) =>
                  setState(() => groupSize = int.tryParse(value) ?? 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFitnessLevelSelector() {
    return Row(
      children: ['low', 'medium', 'high'].map((level) {
        bool isSelected = fitnessLevel == level;
        IconData icon = level == 'low'
            ? Icons.directions_walk
            : level == 'medium'
                ? Icons.directions_run
                : Icons.flash_on;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: GestureDetector(
              onTap: () => setState(() => fitnessLevel = level),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFFF87443), Color(0xFFFF8C5A)],
                        )
                      : null,
                  color: isSelected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : Colors.grey[300]!,
                    width: 2,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: const Color(0xFFF87443).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 1.0, end: isSelected ? 1.15 : 1.0),
                      duration: const Duration(milliseconds: 200),
                      builder: (context, scale, child) {
                        return Transform.scale(
                          scale: scale,
                          child: Icon(icon,
                              color: isSelected ? Colors.black : Colors.grey[600],
                              size: 28),
                        );
                      },
                    ),
                    const SizedBox(height: 5),
                    Text(level.toUpperCase(),
                        style: GoogleFonts.poppins(
                          color: isSelected ? Colors.black : Colors.black87,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        )),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> fetchGeneratedPlanner() async {
    if (selectedCity.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a city/region',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a date',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final service = GeminiService(geminiApiKey);
      final itinerary = await service.generatePlanner(
        date:
            '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}',
        time:
            '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
        duration: duration,
        groupSize: groupSize,
        fitnessLevel: fitnessLevel,
        interests: selectedInterests,
        mustSeeAttractions: mustSeeAttractions,
        accessibility: selectedAccessibility,
        selectedCity: selectedCity,
      );

      setState(() {
        generatedItinerary = itinerary;
        showItinerary = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _downloadItineraryAsPDF() async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) {
            return [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: PdfColors.orange700,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'AI GENERATED DAY PLANNER',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                        pw.Text(
                          '✨',
                          style: const pw.TextStyle(fontSize: 24),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 10),
                    pw.Divider(color: PdfColors.white, thickness: 2),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Fort Trek Itinerary - $selectedCity',
                      style: pw.TextStyle(
                        fontSize: 16,
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Trip Details
              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300, width: 1),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'TRIP DETAILS',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.orange700,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    _buildPDFDetailRow('🏙️ City/Region', selectedCity),
                    _buildPDFDetailRow('📅 Date', '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'),
                    _buildPDFDetailRow('⏰ Start Time', '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}'),
                    _buildPDFDetailRow('⏳ Duration', '${duration.toInt()} hours'),
                    _buildPDFDetailRow('👥 Group Size', '$groupSize people'),
                    _buildPDFDetailRow('💪 Fitness Level', fitnessLevel.toUpperCase()),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Itinerary Items
              ...generatedItinerary.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 15),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.orange700, width: 2),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Stop Header
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        decoration: const pw.BoxDecoration(
                          color: PdfColors.orange700,
                          borderRadius: pw.BorderRadius.only(
                            topLeft: pw.Radius.circular(8),
                            topRight: pw.Radius.circular(8),
                          ),
                        ),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'STOP ${index + 1}',
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white,
                              ),
                            ),
                            pw.Text(
                              item.time,
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(15),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            // Location
                            pw.Container(
                              padding: const pw.EdgeInsets.all(10),
                              decoration: pw.BoxDecoration(
                                color: PdfColors.orange50,
                                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                              ),
                              child: pw.Row(
                                children: [
                                  pw.Text(
                                    '📍 ',
                                    style: const pw.TextStyle(fontSize: 16),
                                  ),
                                  pw.Expanded(
                                    child: pw.Text(
                                      item.attraction,
                                      style: pw.TextStyle(
                                        fontSize: 16,
                                        fontWeight: pw.FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            pw.SizedBox(height: 10),
                            
                            // Duration - User-friendly format
                            pw.Text(
                              '⏱ Duration: ${item.getFormattedDuration()}',
                              style: pw.TextStyle(
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.grey700,
                              ),
                            ),
                            pw.SizedBox(height: 10),

                            // Description
                            pw.Text(
                              '📝 Description:',
                              style: pw.TextStyle(
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              item.description,
                              style: const pw.TextStyle(
                                fontSize: 11,
                                lineSpacing: 1.5,
                              ),
                            ),

                            // Tips
                            if (item.tips.isNotEmpty) ...[
                              pw.SizedBox(height: 10),
                              pw.Container(
                                padding: const pw.EdgeInsets.all(10),
                                decoration: pw.BoxDecoration(
                                  color: PdfColors.amber50,
                                  border: pw.Border.all(color: PdfColors.amber300),
                                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                                ),
                                child: pw.Column(
                                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                                  children: [
                                    pw.Text(
                                      '💡 Pro Tips:',
                                      style: pw.TextStyle(
                                        fontSize: 12,
                                        fontWeight: pw.FontWeight.bold,
                                        color: PdfColors.amber800,
                                      ),
                                    ),
                                    pw.SizedBox(height: 5),
                                    ...item.tips.map((tip) => pw.Padding(
                                      padding: const pw.EdgeInsets.only(top: 3),
                                      child: pw.Row(
                                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                                        children: [
                                          pw.Text('• ', style: const pw.TextStyle(fontSize: 11)),
                                          pw.Expanded(
                                            child: pw.Text(
                                              tip,
                                              style: const pw.TextStyle(fontSize: 11),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),

              pw.SizedBox(height: 20),

              // Footer
              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey200,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Center(
                  child: pw.Text(
                    '✨ Generated by AI Day Planner ✨',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey700,
                    ),
                  ),
                ),
              ),
            ];
          },
        ),
      );

      // Save PDF
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/day_planner_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'PDF saved successfully!',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green[600],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            action: SnackBarAction(
              label: 'Open',
              textColor: Colors.white,
              onPressed: () {
                OpenFile.open(file.path);
              },
            ),
          ),
        );

        // Automatically open the PDF
        await OpenFile.open(file.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error generating PDF: $e',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
            backgroundColor: Colors.red[400],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  pw.Widget _buildPDFDetailRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, -5))
        ],
      ),
      child: Row(
        children: [
          if (currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => currentStep--),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFFF87443), width: 2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.arrow_back, color: Color(0xFFF87443)),
                    const SizedBox(width: 8),
                    Text('Back',
                        style: GoogleFonts.poppins(
                            color: const Color(0xFFF87443),
                            fontWeight: FontWeight.w600,
                            fontSize: 16)),
                  ],
                ),
              ),
            ),
          if (currentStep > 0) const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF87443), Color(0xFFFF8C5A)],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF87443).withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (currentStep < 3)
                          setState(() => currentStep++);
                        else
                          await fetchGeneratedPlanner();
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: isLoading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                                color: Colors.black, strokeWidth: 2.5),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Generating...',
                            style: GoogleFonts.poppins(
                              color: Colors.black,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentStep < 3 ? 'Next' : 'Generate Itinerary',
                            style: GoogleFonts.poppins(
                              color: Colors.black,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            currentStep < 3
                                ? Icons.arrow_forward
                                : Icons.auto_awesome,
                            color: Colors.black,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItineraryView() {
    return Column(
      children: [
        Expanded(
          child: generatedItinerary.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 800),
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.scale(
                              scale: value,
                              child: Icon(Icons.explore_off,
                                  size: 80, color: Colors.grey[400]),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Text('No itinerary generated',
                          style: GoogleFonts.poppins(
                              fontSize: 18, color: Colors.grey[600])),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: generatedItinerary.length,
                  itemBuilder: (context, index) {
                    final item = generatedItinerary[index];
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: Duration(milliseconds: 300 + (index * 100)),
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 50 * (1 - value)),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white,
                                    const Color(0xFFF87443).withOpacity(0.03)
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Color(0xFFF87443), Color(0xFFFF8C5A)],
                                        ),
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(20),
                                          bottomRight: Radius.circular(20),
                                        ),
                                      ),
                                      child: Text(
                                        'Stop ${index + 1}',
                                        style: GoogleFonts.poppins(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 25),
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF87443)
                                                    .withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: ScaleTransition(
                                                scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                                                  CurvedAnimation(
                                                    parent: _pulseController,
                                                    curve: Curves.easeInOut,
                                                  ),
                                                ),
                                                child: const Icon(Icons.access_time,
                                                    color: Color(0xFFF87443), size: 24),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.time,
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 20,
                                                      fontWeight: FontWeight.w700,
                                                      color: const Color(0xFFF87443),
                                                    ),
                                                  ),
                                                  Text(
                                                    item.getFormattedDuration(),
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 13,
                                                      color: Colors.grey[600],
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 15),
                                        Container(
                                          padding: const EdgeInsets.all(15),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF87443)
                                                .withOpacity(0.05),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: const Color(0xFFF87443)
                                                  .withOpacity(0.2),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              ScaleTransition(
                                                scale: Tween<double>(begin: 0.9, end: 1.1).animate(
                                                  CurvedAnimation(
                                                    parent: _pulseController,
                                                    curve: Curves.easeInOut,
                                                  ),
                                                ),
                                                child: const Icon(Icons.location_on,
                                                    color: Color(0xFFF87443), size: 22),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  item.attraction,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 15),
                                        Text(
                                          item.description,
                                          style: GoogleFonts.poppins(
                                            fontSize: 15,
                                            height: 1.6,
                                            color: Colors.grey[800],
                                          ),
                                        ),
                                        if (item.tips.isNotEmpty) ...[
                                          const SizedBox(height: 15),
                                          Container(
                                            padding: const EdgeInsets.all(15),
                                            decoration: BoxDecoration(
                                              color: Colors.amber.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                color: Colors.amber.withOpacity(0.3),
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    RotationTransition(
                                                      turns: Tween<double>(begin: 0.0, end: 0.1)
                                                          .animate(
                                                        CurvedAnimation(
                                                          parent: _pulseController,
                                                          curve: Curves.easeInOut,
                                                        ),
                                                      ),
                                                      child: const Icon(Icons.lightbulb,
                                                          color: Colors.amber, size: 20),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      'Pro Tips',
                                                      style: GoogleFonts.poppins(
                                                        fontWeight: FontWeight.w700,
                                                        fontSize: 14,
                                                        color: Colors.amber[800],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                ...item.tips.map((tip) => Padding(
                                                      padding: const EdgeInsets.only(
                                                          bottom: 6),
                                                      child: Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment.start,
                                                        children: [
                                                          Text('• ',
                                                              style:
                                                                  GoogleFonts.poppins(
                                                            fontSize: 14,
                                                            color:
                                                                Colors.amber[700],
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          )),
                                                          Expanded(
                                                            child: Text(
                                                              tip,
                                                              style:
                                                                  GoogleFonts.poppins(
                                                                fontSize: 14,
                                                                color: Colors.grey[800],
                                                                height: 1.4,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => showItinerary = false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Color(0xFFF87443), width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.arrow_back, color: Color(0xFFF87443)),
                        const SizedBox(width: 8),
                        Text(
                          'Back',
                          style: GoogleFonts.poppins(
                            color: const Color(0xFFF87443),
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF87443), Color(0xFFFF8C5A)],
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFF87443).withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        await _downloadItineraryAsPDF();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ScaleTransition(
                            scale: Tween<double>(begin: 1.0, end: 1.15).animate(
                              CurvedAnimation(
                                parent: _pulseController,
                                curve: Curves.easeInOut,
                              ),
                            ),
                            child: const Icon(Icons.download, color: Colors.black),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Download',
                            style: GoogleFonts.poppins(
                              color: Colors.black,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
