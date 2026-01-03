import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// FortLens Screen - AI-powered fort recognition and multilingual audio guide
class FortLensScreen extends StatefulWidget {
  const FortLensScreen({super.key});

  @override
  State<FortLensScreen> createState() => _FortLensScreenState();
}

class _FortLensScreenState extends State<FortLensScreen> {
  // Image & picker
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  
  // AI response & loading state
  String _aiText = '';
  bool _isLoading = false;
  bool _isSpeaking = false;
  
  // TTS Engine
  final FlutterTts _flutterTts = FlutterTts();
  
  final String _apiKey = "AIzaSyBXsZn2fIxxyXz1NL4PX8e6hAuJICbPqNE";
  
  // Language options for multilingual support
  final List<String> languages = ["English", "Hindi", "Marathi"];
  String selectedLanguage = "English";

  // Color constants
  static const Color primaryColor = Color(0xFFF87443);
  static const Color lightOrange = Color(0xFFFFF5F0);
  static const Color backgroundColor = Color(0xFFFAFAFA);

  @override
  void initState() {
    super.initState();
    _initializeTTS();
  }

  /// Initialize Flutter TTS
  Future<void> _initializeTTS() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.5);
    
    // Set up completion handler
    _flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() => _isSpeaking = false);
      }
    });
    
    // Set up error handler
    _flutterTts.setErrorHandler((msg) {
      if (mounted) {
        setState(() => _isSpeaking = false);
        _showSnack("Speech error: $msg");
      }
    });
  }

  // ==================== IMAGE SELECTION ====================
  
  /// Captures photo using device camera
  Future<void> _capturePhoto() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _aiText = '';
        });
      }
    } on Exception catch (e) {
      _showSnack("Camera error: ${e.toString()}");
    }
  }

  /// Picks image from device gallery
  Future<void> _pickFromGallery() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _aiText = '';
        });
      }
    } on Exception catch (e) {
      _showSnack("Gallery error: ${e.toString()}");
    }
  }

  /// Reset all data
  void _resetAll() {
    _flutterTts.stop();
    setState(() {
      _selectedImage = null;
      _aiText = '';
      selectedLanguage = "English";
      _isSpeaking = false;
    });
    _showSnack("Reset successfully");
  }

  // ==================== FORT RECOGNITION ====================
  
  /// Recognizes fort from image using Gemini Vision API
  Future<void> _recognizeFort() async {
    if (_selectedImage == null) {
      _showSnack("Please upload or capture an image first.");
      return;
    }

    // Stop any ongoing speech
    await _flutterTts.stop();
    
    setState(() {
      _isLoading = true;
      _aiText = '';
      _isSpeaking = false;
    });

    try {
      final bytes = await _selectedImage!.readAsBytes();
      final base64Image = base64Encode(bytes);

      final body = jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "inline_data": {
                  "mime_type": "image/jpeg",
                  "data": base64Image
                }
              },
              {
                "text": """You are an expert in MAHARASHTRA FORTS with precise visual recognition capabilities. You can identify both complete forts AND specific structures, bastions, gates, and key architectural features within these forts.

CRITICAL: Analyze this image carefully to determine if it shows:
1. A complete fort view, OR
2. A specific structure/feature within a fort (bastion, gate, temple, palace, water tank, cliff, etc.)

MAHARASHTRA FORTS YOU MUST RECOGNIZE:
1. Shivneri Fort (Pune) - Birthplace of Shivaji Maharaj
2. Raigad Fort (Raigad) - Capital of Maratha Empire
   Key Places: Maha Darwaza, Takmak Tok, Rajwada (Palace), Samadhi of Shivaji, Hirakani Buruj
3. Pratapgad Fort (Satara) - Battle of Pratapgad site
   Key Places: Bhavani Temple, Afzal Khan's Tomb, Upper Fort, Sword (Bhavani Sword replica)
4. Sinhagad Fort (Pune) - Lion's Fort
   Key Places: Kalyan Darwaza, Pune Darwaza, Tanaji Malusare Memorial, Military Granary
5. Rajgad Fort (Pune) - Childhood capital of Shivaji
   Key Places: Padmavati Temple, Bale Killa, Suvela Machi, Sanjeevani Machi, Chor Darwaza
6. Torna Fort (Pune) - First fort captured by Shivaji
   Key Places: Zunjar Machi, Budhla Machi, Menghai Goddess Temple
7. Lohagad Fort (Pune) - Iron Fort
   Key Places: Vinchukata (Scorpion's Tail), Ganesh Darwaza, Hanuman Temple, Four Gates
8. Panhala Fort (Kolhapur) - Largest fort in Deccan
   Key Places: Teen Darwaza, Andhar Bavadi (Secret Escape), Sajja Kothi, Ambabai Temple
9. Daulatabad Fort (Aurangabad) - Fort with steep slopes
   Key Places: Chand Minar, Bharat Mata Temple, Dark Tunnel, Chini Mahal
10. Sindhudurg Fort (Sindhudurg) - Coastal sea fort
    Key Places: Bhavani Temple, Shivaji's Footprints, Three Darwazes, Water Reservoir
11. Harishchandragad Fort (Ahmednagar) - Ancient fort
    Key Places: Konkan Kada (Cliff), Kedareshwar Cave Temple, Taramati Peak, Saptatirtha Pushkarni
12. Harihar Fort (Nashik) - Triangular fort with rock-cut steps
    Key Places: 80-degree rock-cut steps, Hanuman Temple, Citadel

KEY FORT STRUCTURES TO RECOGNIZE:
- Bastions/Buruj: Hirkani Buruj (Raigad), Panhala Buruj, Mahadarwaza Buruj
- Gates/Darwaza: Kalyan Darwaza, Maha Darwaza, Teen Darwaza, Ganesh Darwaza, Delhi Darwaza
- Cliffs: Takmak Tok (Raigad), Konkan Kada (Harishchandragad), Needle Hole Point
- Temples: Bhavani Temple, Padmavati Temple, Kedareshwar Cave
- Water Features: Andhar Bavadi, Ganga Sagar Lake, Water Cisterns
- Palaces/Buildings: Rajwada, Sajja Kothi, Chini Mahal
- Unique Features: Vinchukata, Dark Tunnel (Daulatabad), Rock-cut steps (Harihar)

RECOGNITION INSTRUCTIONS:
1. CAREFULLY examine all visible architectural details, stone work, carvings, gates, bastions, cliffs
2. Look for distinctive features like specific bastion shapes, gate architecture, cliff formations
3. If you recognize a SPECIFIC STRUCTURE (like Hirkani Buruj, Takmak Tok, Bhavani Temple), mention:
   - The structure name
   - Which fort it belongs to
   - Its specific location within the fort
   - Historical significance of that structure
4. Match architectural style: Maratha construction, basalt stone, water management
5. If this is NOT a Maharashtra fort structure, clearly state so
6. DO NOT use asterisks, stars, or markdown formatting

RESPONSE FORMAT (NO asterisks or special characters):

If COMPLETE FORT is visible:
1. Fort Name and Location
Fort name, district, GPS coordinates

2. Historical Background
Builder, construction period, dynasty, purpose

3. Architectural Features
Overall architecture, walls, gates, notable structures

4. Historical Significance
Major events, rulers, strategic importance

5. Key Places Within This Fort
List important bastions, gates, temples, cliffs (name at least 3-5 key places)

6. Current Status and Visiting Info
UNESCO status, condition, trekking info

If SPECIFIC STRUCTURE within fort is visible:
1. Structure Identification
Structure name (e.g., "Hirkani Buruj"), Fort name (e.g., "Raigad Fort"), exact location

2. About This Structure
Type (bastion/gate/temple/cliff), architectural features, construction materials

3. Historical Story
Why it was built, famous events associated with it, legends (e.g., Hirkani's story)

4. Architectural Details
Unique features, dimensions, strategic importance, design elements

5. Location Within Fort
Where it is situated, how to reach it, nearby structures

6. Visiting Information
Access details, best viewing points, photography tips

Remember: 
- Be SPECIFIC about structure names (not just "a bastion" but "Hirkani Buruj")
- If you see Hirkani Buruj, mention Hirkani's legendary escape story
- If you see Takmak Tok, mention its use for capital punishment
- Plain text only, no asterisks or formatting
- Focus ONLY on Maharashtra forts and their key structures"""
              }
            ]
          }
        ],
        "generationConfig": {
          "temperature": 0.2,
          "topP": 0.8,
          "topK": 40,
          "maxOutputTokens": 2048,
        }
      });

      final uri = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent?key=$_apiKey"
      );

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: body,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception("Request timeout");
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        
        if (text != null && text.isNotEmpty) {
          // Clean the text from any asterisks or special formatting
          final cleanedText = _cleanTextFormatting(text);
          setState(() => _aiText = cleanedText);
          
          // Don't auto-play speech after recognition
          _showSnack("Recognition complete! Tap 'TEXT TO VOICE' to hear the description.");
        } else {
          _showSnack("No information found for this image.");
        }
      } else if (response.statusCode == 400) {
        _showSnack("Invalid request. Please try again.");
      } else if (response.statusCode == 429) {
        _showSnack("Rate limit exceeded. Try again later.");
      } else if (response.statusCode == 403) {
        _showSnack("API key error. Check your credentials.");
      } else {
        _showSnack("Error: ${response.statusCode}");
      }
    } on SocketException {
      _showSnack("No internet connection.");
    } on Exception catch (e) {
      _showSnack("Error: ${e.toString()}");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Clean text from asterisks and special formatting characters
  String _cleanTextFormatting(String text) {
    // Remove all asterisks (single, double, or more)
    String cleaned = text.replaceAll(RegExp(r'\*+'), '');
    
    // Remove other markdown symbols if present
    cleaned = cleaned.replaceAll(RegExp(r'#+\s*'), ''); // Headers
    cleaned = cleaned.replaceAll(RegExp(r'_+'), ''); // Underscores
    cleaned = cleaned.replaceAll(RegExp(r'`+'), ''); // Backticks
    
    // Remove extra whitespace
    cleaned = cleaned.replaceAll(RegExp(r'\n\s*\n\s*\n'), '\n\n'); // Multiple line breaks
    cleaned = cleaned.trim();
    
    return cleaned;
  }

  // ==================== TEXT-TO-SPEECH ====================
  
  /// Get language code for TTS
  String _getLanguageCode(String language) {
    switch (language) {
      case "Hindi":
        return "hi-IN";
      case "Marathi":
        return "mr-IN";
      default:
        return "en-US";
    }
  }

  /// Translate text to target language using Gemini
  Future<String> _translateText(String text, String targetLanguage) async {
    if (targetLanguage == "English") {
      return text;
    }

    try {
      final translationPrompt = targetLanguage == "Hindi"
          ? "Translate this text to Hindi. Respond ONLY with the Hindi translation in plain text. Do not use any asterisks, stars, or special formatting characters:\n\n$text"
          : "Translate this text to Marathi. Respond ONLY with the Marathi translation in plain text. Do not use any asterisks, stars, or special formatting characters:\n\n$text";

      final body = jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": translationPrompt}
            ]
          }
        ],
        "generationConfig": {
          "temperature": 0.3,
          "maxOutputTokens": 2048,
        }
      });

      final uri = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent?key=$_apiKey"
      );

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: body,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final translatedText = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        // Clean the translated text as well
        return translatedText != null ? _cleanTextFormatting(translatedText) : text;
      } else {
        _showSnack("Translation failed");
        return text;
      }
    } catch (e) {
      _showSnack("Translation error: ${e.toString()}");
      return text;
    }
  }

  /// Speak text using Flutter TTS
  Future<void> _speakText(String text, String language) async {
    try {
      setState(() => _isSpeaking = true);
      
      // Clean text before processing
      final cleanedText = _cleanTextFormatting(text);
      final languageCode = _getLanguageCode(language);
      
      // Set language immediately
      await _flutterTts.setLanguage(languageCode);
      
      if (language == "English") {
        // For English, speak immediately without translation
        _showSnack("Playing audio in English");
        await _flutterTts.speak(cleanedText);
      } else {
        // For other languages, translate first
        _showSnack("Translating to $language...");
        final translatedText = await _translateText(cleanedText, language);
        _showSnack("Playing audio in $language");
        await _flutterTts.speak(translatedText);
      }
    } catch (e) {
      setState(() => _isSpeaking = false);
      _showSnack("Speech error: ${e.toString()}");
    }
  }

  /// Stop speech
  Future<void> _stopSpeech() async {
    await _flutterTts.stop();
    setState(() => _isSpeaking = false);
    _showSnack("Speech stopped");
  }

  /// Convert text to speech with selected language
  Future<void> _textToSpeech({String? lang}) async {
    if (_aiText.isEmpty) {
      _showSnack("Please perform recognition first.");
      return;
    }

    // If already speaking, stop it
    if (_isSpeaking) {
      await _stopSpeech();
      return;
    }

    final language = lang ?? selectedLanguage;
    await _speakText(_aiText, language);
  }

  // ==================== UI HELPERS ====================
  
  void _showSnack(String msg) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        backgroundColor: msg.toLowerCase().contains("error")
            ? Colors.redAccent
            : primaryColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // SIMPLIFIED LANGUAGE DIALOG
  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.translate, color: primaryColor, size: 28),
              const SizedBox(width: 12),
              Text(
                "Choose Language",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          contentPadding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: languages.map((lang) {
              final isSelected = selectedLanguage == lang;
              
              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.language,
                    color: isSelected ? primaryColor : Colors.grey,
                  ),
                  title: Text(
                    lang,
                    style: GoogleFonts.poppins(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? primaryColor : Colors.black87,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check_circle, color: primaryColor)
                      : Icon(Icons.circle_outlined, color: Colors.grey.shade300),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => selectedLanguage = lang);
                    _textToSpeech(lang: lang);
                  },
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // ==================== BUILD UI ====================
  
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildActionButtons(isTablet),
          _buildImagePreview(isTablet),
          if (_aiText.isNotEmpty) _buildResponseCard(isTablet),
          if (_isLoading) 
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: const LinearProgressIndicator(
                  color: primaryColor,
                  backgroundColor: lightOrange,
                  minHeight: 4,
                ),
              ),
            ),
          const SizedBox(height: 12),
        ],
      ),
      bottomNavigationBar: _buildBottomButtons(isTablet),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      centerTitle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryColor, primaryColor.withOpacity(0.85)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
         
          const SizedBox(width: 12),
          Text(
            "Fort Lens",
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.black,
             
            ),
          ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        if (_isSpeaking)
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.stop, color: Colors.black, size: 20),
            ),
            onPressed: _stopSpeech,
            tooltip: "Stop Speech",
          ),
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.refresh, color: Colors.black, size: 20),
          ),
          onPressed: _resetAll,
          tooltip: "Reset",
        ),
      ],
    );
  }

  Widget _buildActionButtons(bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isTablet ? 24 : 12, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _isLoading || _isSpeaking ? null : _recognizeFort,
              child: _buildTopButton(
                "RECOGNITION", 
                Icons.search,
                isActive: _isLoading,
                isTablet: isTablet,
              ),
            ),
          ),
          SizedBox(width: isTablet ? 12 : 8),
          Expanded(
            child: GestureDetector(
              onTap: _isLoading ? null : () => _textToSpeech(lang: "English"),
              child: _buildTopButton(
                _isSpeaking ? "STOP" : "TEXT TO VOICE", 
                _isSpeaking ? Icons.stop : Icons.volume_up,
                isActive: _isSpeaking,
                isTablet: isTablet,
              ),
            ),
          ),
          SizedBox(width: isTablet ? 12 : 8),
          Expanded(
            child: GestureDetector(
              onTap: _isLoading || _isSpeaking ? null : _showLanguageDialog,
              child: _buildTopButton("MULTI-LANGUAGE", Icons.translate, isTablet: isTablet),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopButton(String text, IconData icon, {bool isActive = false, required bool isTablet}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isTablet ? 12 : 8, vertical: isTablet ? 14 : 10),
      decoration: BoxDecoration(
        gradient: _isLoading && !isActive 
            ? LinearGradient(colors: [Colors.grey.shade400, Colors.grey.shade500])
            : isActive 
                ? LinearGradient(colors: [Colors.orange.shade400, Colors.orange.shade600])
                : LinearGradient(
                    colors: [primaryColor, primaryColor.withOpacity(0.85)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (_isLoading && !isActive)
                ? Colors.grey.withOpacity(0.3)
                : isActive
                    ? Colors.orange.withOpacity(0.4)
                    : primaryColor.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.black, size: isTablet ? 26 : 22),
          SizedBox(height: isTablet ? 6 : 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.black,
                fontSize: isTablet ? 13 : 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview(bool isTablet) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.all(isTablet ? 24 : 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.grey.shade900, Colors.grey.shade800],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: primaryColor.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: _selectedImage == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(isTablet ? 32 : 24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryColor.withOpacity(0.2), primaryColor.withOpacity(0.05)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.camera_alt_rounded,
                        color: primaryColor,
                        size: isTablet ? 100 : 80,
                      ),
                    ),
                    SizedBox(height: isTablet ? 24 : 16),
                    Text(
                      "Capture or select an image",
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: isTablet ? 18 : 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.file(
                    _selectedImage!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildResponseCard(bool isTablet) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isTablet ? 24 : 16, vertical: 8),
      padding: EdgeInsets.all(isTablet ? 20 : 16),
      constraints: BoxConstraints(maxHeight: isTablet ? 300 : 250),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, lightOrange.withOpacity(0.3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryColor.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: _buildFormattedText(_aiText, isTablet),
      ),
    );
  }

  Widget _buildFormattedText(String text, bool isTablet) {
    final lines = text.split('\n');
    final widgets = <Widget>[];

    for (final line in lines) {
      if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 8));
      } else if (RegExp(r'^\d+\.\s').hasMatch(line)) {
        final headerText = line.replaceFirst(RegExp(r'^\d+\.\s*'), '');
        
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: isTablet ? 16 : 12, bottom: isTablet ? 8 : 6),
            child: Text(
              headerText,
              style: GoogleFonts.poppins(
                fontSize: isTablet ? 15 : 13,
                fontWeight: FontWeight.w700,
                color: primaryColor,
                letterSpacing: 0.3,
              ),
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              line,
              style: GoogleFonts.poppins(
                fontSize: isTablet ? 14 : 12,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildBottomButtons(bool isTablet) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isTablet ? 32 : 16, vertical: isTablet ? 16 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: isTablet ? 56 : 52,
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
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: (_isLoading || _isSpeaking) ? null : _capturePhoto,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.grey,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.symmetric(horizontal: isTablet ? 16 : 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.camera_alt_rounded, color: Colors.black, size: isTablet ? 24 : 20),
                        SizedBox(width: isTablet ? 8 : 6),
                        Text(
                          "Capture Photo",
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontWeight: FontWeight.w700,
                            fontSize: isTablet ? 16 : 14,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: isTablet ? 16 : 10),
            Expanded(
              child: Container(
                height: isTablet ? 56 : 52,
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
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: (_isLoading || _isSpeaking) ? null : _pickFromGallery,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.grey,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.symmetric(horizontal: isTablet ? 16 : 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_library, color: Colors.black, size: isTablet ? 24 : 20),
                        SizedBox(width: isTablet ? 8 : 6),
                        Text(
                          "Gallery",
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontWeight: FontWeight.w700,
                            fontSize: isTablet ? 16 : 14,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }
}