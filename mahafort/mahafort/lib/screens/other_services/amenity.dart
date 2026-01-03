import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'dart:async';

// Main Amenities Screen
class AmenitiesScreen extends StatefulWidget {
  const AmenitiesScreen({Key? key}) : super(key: key);

  @override
  State<AmenitiesScreen> createState() => _AmenitiesScreenState();
}

class _AmenitiesScreenState extends State<AmenitiesScreen> {
  final List<String> forts = [
    'Shivneri', 'Torna', 'Raigad', 'Rajgad', 'Sinhagad',
    'Purandar', 'Pratapgad', 'Ajinkyatara', 'Panhala', 'Vijaydurg',
    'Sindhudurg', 'Karnala', 'Harihar', 'Vikramgad', 'Daulatabad',
    'Ahmednagar', 'Mahuli', 'Gorakhgad', 'Sewri',
  ];


  String? selectedFort;
  bool isLoading = false;
  List<Amenity> amenities = [];
  String? error;
  
  // Cache to store fetched amenities
  final Map<String, List<Amenity>> _cache = {};
  
  // Timeout duration
  static const _apiTimeout = Duration(seconds: 15);

  static const primaryColor = Color(0xFFF87443);
  static const lightOrange = Color(0xFFFFF5F0);
  static const backgroundColor = Color(0xFFFAFAFA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
         backgroundColor: const Color(0xFFF87443),
        centerTitle: true,
        title: Text(
          "Fort Amenities",
          style: GoogleFonts.poppins(
            fontSize: 22,
            color: Colors.black,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildFortSelector(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildFortSelector() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [lightOrange, Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white, lightOrange.withOpacity(0.5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: primaryColor.withOpacity(0.25), width: 2),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: selectedFort,
                hint: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(Icons.location_city, color: Colors.grey.shade400),
                      const SizedBox(width: 12),
                      Text(
                        'Choose a fort...',
                        style: GoogleFonts.poppins(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                borderRadius: BorderRadius.circular(16),
                icon: Icon(Icons.keyboard_arrow_down, color: primaryColor),
                items: forts.map((fort) {
                  return DropdownMenuItem(
                    value: fort,
                    child: Row(
                      children: [
                        Icon(Icons.castle, color: primaryColor, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          fort,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedFort = value;
                    amenities.clear();
                    error = null;
                  });
                  if (value != null) _fetchAmenities(value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (selectedFort == null) return _buildEmptyState();
    if (isLoading) return _buildLoadingState();
    if (error != null) return _buildErrorState();
    if (amenities.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'No amenities found',
              style: GoogleFonts.poppins(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    return _buildAmenitiesList();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [lightOrange, lightOrange.withOpacity(0.5)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(0.2),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(Icons.explore, size: 80, color: primaryColor),
          ),
          const SizedBox(height: 24),
          Text(
            'Discover Fort Amenities',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select a fort to view nearby facilities',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [lightOrange, lightOrange.withOpacity(0.5)],
                  ),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(color: primaryColor, strokeWidth: 5),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Fetching amenities...',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.shade200,
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
            ),
            const SizedBox(height: 24),
            Text(
              'Oops! Something went wrong',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              error!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                if (selectedFort != null) _fetchAmenities(selectedFort!);
              },
              icon: const Icon(Icons.refresh),
              label: Text(
                'Try Again',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 5,
                shadowColor: primaryColor.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmenitiesList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: amenities.length,
      itemBuilder: (context, index) {
        final amenity = amenities[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, lightOrange.withOpacity(0.4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: primaryColor.withOpacity(0.15), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryColor, primaryColor.withOpacity(0.85)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withOpacity(0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(amenity.icon, color: Colors.black, size: 28),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            amenity.name,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                              color: Colors.black87,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            amenity.description,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                              height: 1.3,
                            ),
                          ),
                          if (amenity.distance != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: primaryColor.withOpacity(0.2)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.location_on, size: 16, color: primaryColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    amenity.distance!,
                                    style: GoogleFonts.poppins(
                                      color: primaryColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (amenity.openTime != null && amenity.closeTime != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: _isOpenNow(amenity.openTime!, amenity.closeTime!)
                                    ? Colors.green.shade50
                                    : Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _isOpenNow(amenity.openTime!, amenity.closeTime!)
                                      ? Colors.green.shade200
                                      : Colors.red.shade200,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 16,
                                    color: _isOpenNow(amenity.openTime!, amenity.closeTime!)
                                        ? Colors.green.shade700
                                        : Colors.red.shade700,
                                  ),
                                 
                                  Text(
                                    '${_formatTimeTo12Hour(amenity.openTime!)} - ${_formatTimeTo12Hour(amenity.closeTime!)}',
                                    style: GoogleFonts.poppins(
                                      color: _isOpenNow(amenity.openTime!, amenity.closeTime!)
                                          ? Colors.green.shade700
                                          : Colors.red.shade700,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                 
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _isOpenNow(amenity.openTime!, amenity.closeTime!)
                                          ? Colors.green.shade700
                                          : Colors.red.shade700,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      _isOpenNow(amenity.openTime!, amenity.closeTime!) ? 'Open' : 'Closed',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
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
          ),
        );
      },
    );
  }

  Future<void> _fetchAmenities(String fortName) async {
    if (_cache.containsKey(fortName)) {
      setState(() {
        amenities = _cache[fortName]!;
        isLoading = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      const apiKey = 'AIzaSyAIBLnqEofWeJ1njsj2E_WHdmP7lgLD1tA';
      final url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent?key=$apiKey');

      final requestBody = {
        "contents": [
          {
            "parts": [
              {
                "text":
                    "List 5-8 nearby amenities around $fortName Fort in Maharashtra. Include: restaurants, hotels, parking, hospitals, toilets, viewpoints, temples, shops. Return JSON array with: name, description (max 50 chars), distance, category, openTime (HH:mm format, e.g., 08:00), closeTime (HH:mm format, e.g., 20:00). Always include timing for restaurants, hotels, temples, shops. Use 24-hour format."
              }
            ]
          }
        ],
        "generationConfig": {
          "temperature": 0.5,
          "maxOutputTokens": 2048,
          "responseMimeType": "application/json",
          "responseSchema": {
            "type": "ARRAY",
            "items": {
              "type": "OBJECT",
              "properties": {
                "name": {"type": "STRING"},
                "description": {"type": "STRING"},
                "distance": {"type": "STRING"},
                "category": {"type": "STRING"},
                "openTime": {"type": "STRING"},
                "closeTime": {"type": "STRING"}
              },
              "required": ["name", "description", "category", "openTime", "closeTime"]
            }
          }
        }
      };

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(requestBody),
          )
          .timeout(_apiTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['candidates'] == null || 
            (data['candidates'] as List).isEmpty) {
          throw Exception('No data returned from API');
        }

        final candidate = data['candidates'][0];
        final parts = candidate['content']?['parts'];
        
        if (parts == null || (parts as List).isEmpty) {
          throw Exception('Invalid response structure');
        }

        final responseText = parts[0]['text'] ?? '';
        
        if (responseText.isEmpty) {
          throw Exception('Empty response from API');
        }

        final parsedAmenities = _parseAmenities(responseText);

        if (parsedAmenities.isEmpty) {
          throw Exception('No amenities found for this fort');
        }

        _cache[fortName] = parsedAmenities;

        setState(() {
          amenities = parsedAmenities;
          isLoading = false;
        });
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded. Please try again in a minute.');
      } else if (response.statusCode >= 500) {
        throw Exception('Server error. Please try again later.');
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']?['message'] ?? 'API request failed';
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      setState(() {
        error = 'Request timed out. Please check your internet connection.';
        isLoading = false;
      });
    } on FormatException catch (e) {
      setState(() {
        error = 'Failed to parse response: ${e.message}';
        isLoading = false;
      });
    } on http.ClientException {
      setState(() {
        error = 'Network error. Please check your internet connection.';
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString().replaceAll('Exception: ', '');
        isLoading = false;
      });
    }
  }

  List<Amenity> _parseAmenities(String text) {
    try {
      String cleanText = text.trim();
      cleanText = cleanText.replaceAll('json', '').replaceAll('', '');

      final start = cleanText.indexOf('[');
      final end = cleanText.lastIndexOf(']');
      
      if (start == -1 || end == -1 || start >= end) {
        throw FormatException('Invalid JSON array format');
      }

      cleanText = cleanText.substring(start, end + 1);

      final List<dynamic> list = jsonDecode(cleanText);

      if (list.isEmpty) {
        return [];
      }

      return list.map<Amenity>((item) {
        if (item is! Map) {
          return Amenity(
            name: 'Invalid Item',
            description: 'Could not parse this amenity',
            icon: Icons.error_outline,
          );
        }

        final category = (item['category'] ?? '').toString().toLowerCase();
        
        return Amenity(
          name: item['name']?.toString() ?? 'Unknown',
          description: item['description']?.toString() ?? 'No description',
          distance: item['distance']?.toString(),
          openTime: item['openTime']?.toString(),
          closeTime: item['closeTime']?.toString(),
          icon: _getIconForCategory(category),
        );
      }).toList();
    } on FormatException catch (e) {
      debugPrint('JSON parse error: $e');
      return [];
    } catch (e) {
      debugPrint('Unexpected parse error: $e');
      return [];
    }
  }

  IconData _getIconForCategory(String category) {
    if (category.contains('restaurant') || category.contains('food')) {
      return Icons.restaurant;
    } else if (category.contains('hotel') ||
        category.contains('accommodation') ||
        category.contains('lodge')) {
      return Icons.hotel;
    } else if (category.contains('parking')) {
      return Icons.local_parking;
    } else if (category.contains('medical') || category.contains('hospital')) {
      return Icons.local_hospital;
    } else if (category.contains('washroom') ||
        category.contains('toilet') ||
        category.contains('restroom')) {
      return Icons.wc;
    } else if (category.contains('attraction') ||
        category.contains('tourist') ||
        category.contains('viewpoint')) {
      return Icons.attractions;
    } else if (category.contains('temple') || category.contains('religious')) {
      return Icons.temple_hindu;
    } else if (category.contains('shop') || category.contains('store')) {
      return Icons.store;
    }
    return Icons.place;
  }

  bool _isOpenNow(String openTime, String closeTime) {
    try {
      final now = TimeOfDay.now();
      final currentMinutes = now.hour * 60 + now.minute;

      final openParts = openTime.split(':');
      if (openParts.length < 2) return false;
      final openMinutes = int.parse(openParts[0]) * 60 + int.parse(openParts[1]);

      final closeParts = closeTime.split(':');
      if (closeParts.length < 2) return false;
      final closeMinutes = int.parse(closeParts[0]) * 60 + int.parse(closeParts[1]);

      return currentMinutes >= openMinutes && currentMinutes <= closeMinutes;
    } catch (e) {
      return false;
    }
  }

  String _formatTimeTo12Hour(String time24) {
    try {
      // Handle null or empty
      if (time24.isEmpty) return time24;
      
      final parts = time24.split(':');
      if (parts.length < 2) return time24;
      
      int hour = int.parse(parts[0].trim());
      String minute = parts[1].trim();
      
      // Ensure minute is 2 digits
      if (minute.length == 1) minute = '0$minute';
      
      String period = 'AM';
      
      if (hour == 0) {
        hour = 12;
      } else if (hour == 12) {
        period = 'PM';
      } else if (hour > 12) {
        hour = hour - 12;
        period = 'PM';
      }
      
      return '$hour:$minute $period';
    } catch (e) {
      debugPrint('Time format error: $e for time: $time24');
      return time24;
    }
  }
}

// Amenity Model
class Amenity {
  final String name;
  final String description;
  final String? distance;
  final String? openTime;
  final String? closeTime;
  final IconData icon;

  Amenity({
    required this.name,
    required this.description,
    this.distance,
    this.openTime,
    this.closeTime,
    required this.icon,
  });
}