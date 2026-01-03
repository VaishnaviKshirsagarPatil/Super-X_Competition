import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/AdminDashboard/Controllers/incident_controller.dart';
import 'package:mahafort/AdminDashboard/model/incident_mode.dart';

class IncidentReportingPage extends StatefulWidget {
  const IncidentReportingPage({super.key});

  @override
  State<IncidentReportingPage> createState() => _IncidentReportingPageState();
}

class _IncidentReportingPageState extends State<IncidentReportingPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final _incidentDatabase = IncidentDatabase.instance;

  String? _selectedIncidentType;
  bool _isSubmitting = false;
  
  final List<String> _incidentTypes = [
    "Accident",
    "Road Block",
    "Fire",
    "Flood",
    "Traffic Jam",
    "Other"
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool _isFormValid() {
    return _nameController.text.trim().isNotEmpty &&
        _locationController.text.trim().isNotEmpty &&
        _descriptionController.text.trim().isNotEmpty &&
        _selectedIncidentType != null;
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(color: Colors.white)),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submitReport() async {
    if (!_isFormValid()) {
      _showSnackBar(context, "Please fill in all required fields.", Colors.red);
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      print('📝 Creating incident for Firebase...');
      
      final incident = IncidentModel(
        reporterName: _nameController.text.trim(),
        incidentType: _selectedIncidentType!,
        location: _locationController.text.trim(),
        description: _descriptionController.text.trim(),
        timestamp: DateTime.now(),
        status: 'pending',
      );

      print('🚀 Submitting incident to Firebase: ${incident.toString()}');

      // Submit to Firebase
      final docId = await _incidentDatabase.addIncident(incident);

      print('✅ Incident submitted successfully with ID: $docId');

      if (mounted) {
        _showSnackBar(
          context,
          "Incident reported successfully!",
          Colors.green,
        );

        // Clear form
        _nameController.clear();
        _locationController.clear();
        _descriptionController.clear();
        setState(() {
          _selectedIncidentType = null;
        });

        // Verify submission
        final allIncidents = await _incidentDatabase.getAllIncidents();
        print('📊 Total incidents in Firebase: ${allIncidents.length}');
      }
    } catch (e) {
      print('❌ Error submitting report: $e');
      if (mounted) {
        _showSnackBar(
          context,
          "Error submitting report: $e",
          Colors.red,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 240, 236),
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        backgroundColor: const Color.fromARGB(255, 248, 116, 67),
        centerTitle: true,
        title: Text(
          "Incident Reporting",
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Report a new incident",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),

            _buildLabel("Your Name"),
            TextFormField(
              controller: _nameController,
              decoration: _inputDecoration("Enter your name"),
              enabled: !_isSubmitting,
            ),
            const SizedBox(height: 16),

            _buildLabel("Incident Type"),
            DropdownButtonFormField<String>(
              value: _selectedIncidentType,
              hint: Text(
                "Select incident type",
                style: GoogleFonts.poppins(color: Colors.black54),
              ),
              items: _incidentTypes.map((type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(type, style: GoogleFonts.poppins()),
                );
              }).toList(),
              onChanged: _isSubmitting ? null : (value) {
                setState(() {
                  _selectedIncidentType = value;
                });
              },
              decoration: _inputDecoration(""),
            ),
            const SizedBox(height: 16),

            _buildLabel("Location"),
            TextFormField(
              controller: _locationController,
              decoration: _inputDecoration("Enter location"),
              enabled: !_isSubmitting,
            ),
            const SizedBox(height: 16),

            _buildLabel("Description"),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: _inputDecoration("Describe what happened"),
              enabled: !_isSubmitting,
            ),
            const SizedBox(height: 130),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 244, 128, 93),
                  disabledBackgroundColor: const Color.fromARGB(255, 245, 133, 99).withOpacity(0.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        "Submit Report",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          color: Colors.black,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(color: Colors.black45),
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.deepOrange, width: 1.2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
      ),
    );
  }
}