import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mahafort/AdminDashboard/Controllers/fortadd_controller.dart';
import 'package:mahafort/AdminDashboard/model/addfort_model.dart';

class FortScreen extends StatefulWidget {
  const FortScreen({super.key});

  @override
  State<FortScreen> createState() => _FortScreenState();
}

class _FortScreenState extends State<FortScreen> {
  final FortController _controller = FortController();

  // Form controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController baseVillageController = TextEditingController();
  final TextEditingController bestSeasonController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController touristAttractionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController image1Controller = TextEditingController();
  final TextEditingController image2Controller = TextEditingController();
  final TextEditingController image3Controller = TextEditingController();
  final TextEditingController latitudeController = TextEditingController(); // New
  final TextEditingController longitudeController = TextEditingController(); // New

  String selectedDifficulty = 'Easy';
  String selectedEntryFee = 'Free';
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? editingFortId;

  Future<void> _addOrUpdateFort() async {
    if (_formKey.currentState!.validate()) {
      final fort = FortModel(
        id: editingFortId ?? '',
        name: nameController.text.trim(),
        baseVillage: baseVillageController.text.trim(),
        bestSeason: bestSeasonController.text.trim(),
        entry: selectedEntryFee,
        description: descriptionController.text.trim(),
        touristAttraction: touristAttractionController.text.trim(),
        difficulty: selectedDifficulty,
        city: locationController.text.trim(),
        images: [
          image1Controller.text.trim(),
          image2Controller.text.trim(),
          image3Controller.text.trim(),
        ],
        latitude: double.tryParse(latitudeController.text.trim()) ?? 0.0,
        longitude: double.tryParse(longitudeController.text.trim()) ?? 0.0,
      );

      if (editingFortId == null) {
        await _controller.addFortWithTimestamp(fort); // Add with timestamp
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fort added successfully!')),
        );
      } else {
        await _controller.updateFort(fort);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fort updated successfully!')),
        );
      }

      _clearForm();
    }
  }

  void _clearForm() {
    nameController.clear();
    baseVillageController.clear();
    bestSeasonController.clear();
    descriptionController.clear();
    touristAttractionController.clear();
    locationController.clear();
    image1Controller.clear();
    image2Controller.clear();
    image3Controller.clear();
    latitudeController.clear();
    longitudeController.clear();
    selectedDifficulty = 'Easy';
    selectedEntryFee = 'Free';
    editingFortId = null;
    setState(() {});
  }

  void _editFort(FortModel fort) {
    setState(() {
      editingFortId = fort.id;
      nameController.text = fort.name;
      baseVillageController.text = fort.baseVillage;
      bestSeasonController.text = fort.bestSeason;
      descriptionController.text = fort.description;
      touristAttractionController.text = fort.touristAttraction;
      locationController.text = fort.city;
      selectedDifficulty = fort.difficulty;
      selectedEntryFee = fort.entry;
      image1Controller.text = fort.images.isNotEmpty ? fort.images[0] : '';
      image2Controller.text = fort.images.length > 1 ? fort.images[1] : '';
      image3Controller.text = fort.images.length > 2 ? fort.images[2] : '';
      latitudeController.text = fort.latitude.toString(); // New
      longitudeController.text = fort.longitude.toString(); // New
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Fort Management"),
        backgroundColor: Colors.deepOrange,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isWide = constraints.maxWidth > 900;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Add/Edit Form
              Expanded(
                flex: isWide ? 1 : 0,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              editingFortId == null
                                  ? "Add Fort"
                                  : "Edit Fort Details",
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildTextField(nameController, "Fort Name"),
                            _buildTextField(baseVillageController, "Base Village"),
                            _buildTextField(bestSeasonController, "Best Season"),
                            const SizedBox(height: 10),
                            _buildDropdown(
                              title: "Difficulty",
                              value: selectedDifficulty,
                              items: const ["Easy", "Moderate", "Hard"],
                              onChanged: (val) => setState(() => selectedDifficulty = val!),
                            ),
                            const SizedBox(height: 10),
                            _buildDropdown(
                              title: "Entry Fee",
                              value: selectedEntryFee,
                              items: const ["Free", "Paid"],
                              onChanged: (val) => setState(() => selectedEntryFee = val!),
                            ),
                            _buildTextField(descriptionController, "Description", maxLines: 3),
                            _buildTextField(touristAttractionController, "Tourist Attraction"),
                            _buildTextField(locationController, "Location"),
                            _buildTextField(image1Controller, "Image URL 1"),
                            _buildTextField(image2Controller, "Image URL 2"),
                            _buildTextField(image3Controller, "Image URL 3"),
                            _buildTextField(latitudeController, "Latitude"), // New
                            _buildTextField(longitudeController, "Longitude"), // New
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.deepOrange,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                    ),
                                    onPressed: _addOrUpdateFort,
                                    icon: Icon(
                                      editingFortId == null
                                          ? Icons.add
                                          : Icons.edit,
                                    ),
                                    label: Text(
                                      editingFortId == null
                                          ? "Add Fort"
                                          : "Update Fort",
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                  ),
                                ),
                                if (editingFortId != null)
                                  const SizedBox(width: 10),
                                if (editingFortId != null)
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey[600],
                                    ),
                                    onPressed: _clearForm,
                                    child: const Text("Cancel"),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Right: Existing Forts
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: StreamBuilder<QuerySnapshot>(
                        stream: _controller.fortsRef.orderBy('createdAt', descending: true).snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }

                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return const Center(child: Text("No forts added yet."));
                          }

                          final docs = snapshot.data!.docs;

                          return ListView.builder(
                            itemCount: docs.length,
                            itemBuilder: (context, index) {
                              final doc = docs[index];
                              final data = doc.data() as Map<String, dynamic>;
                              final fort = FortModel.fromMap(doc.id, data);

                              String dateTimeText = '';
                              if (data['createdAt'] != null) {
                                final dt = (data['createdAt'] as Timestamp).toDate();
                                dateTimeText =
                                    '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2,'0')}';
                              }

                              final imageUrl = fort.images.isNotEmpty && fort.images.first.isNotEmpty
                                  ? fort.images.first
                                  : 'https://via.placeholder.com/150';

                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                elevation: 3,
                                child: ListTile(
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      imageUrl,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.image, size: 50),
                                    ),
                                  ),
                                  title: Text(fort.name),
                                  subtitle: Text(
                                    "Difficulty: ${fort.difficulty} | Entry: ${fort.entry}\nAdded: $dateTimeText",
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.blue),
                                        onPressed: () => _editFort(fort),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _controller.deleteFort(fort.id),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Reusable text field
  Widget _buildTextField(TextEditingController controller, String label,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: (value) =>
            value == null || value.isEmpty ? 'Enter $label' : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.deepOrange, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  // Reusable dropdown
  Widget _buildDropdown({
    required String title,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<String>(
        value: value,
        items:
            items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: title,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.deepOrange, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
