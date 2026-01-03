import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/AdminDashboard/Controllers/event_controller.dart';
import 'package:mahafort/AdminDashboard/model/event_model.dart';

class Events extends StatefulWidget {
  const Events({super.key});

  @override
  State<Events> createState() => _EventsState();
}

class _EventsState extends State<Events> {
  final _formKey = GlobalKey<FormState>();
  final EventController _controller = EventController();

  final TextEditingController _title = TextEditingController();
  final TextEditingController _date = TextEditingController();
  final TextEditingController _organizer = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _image = TextEditingController();

  String _category = "Cultural";
  String? editingEventId;

  // ------------------ Form Widget ------------------
  Widget buildForm() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                editingEventId == null ? "Add Event" : "Edit Event",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _input("Event Title", _title),
              _input("Event Date", _date),
              _dropdown(),
              _input("Organizer Name", _organizer),
              _input("Organizer Phone", _phone),
              _input("Organizer Email", _email),
              _input("Image URL", _image),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _addOrUpdateEvent,
                      icon: Icon(editingEventId == null ? Icons.add : Icons.edit),
                      label: Text(
                        editingEventId == null ? "Add Event" : "Update Event",
                        style: GoogleFonts.poppins(),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  if (editingEventId != null) const SizedBox(width: 10),
                  if (editingEventId != null)
                    ElevatedButton(
                      onPressed: _clearForm,
                      child: const Text("Cancel"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                    ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // ------------------ Text Input ------------------
  Widget _input(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        validator: (v) => v!.isEmpty ? "Enter $label" : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  // ------------------ Dropdown ------------------
  Widget _dropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<String>(
        value: _category,
        items: ["Cultural", "Cleaning", "Trek"]
            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
            .toList(),
        onChanged: (v) => setState(() => _category = v!),
        decoration: InputDecoration(
          labelText: "Category",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  // ------------------ Add or Update Event ------------------
  Future<void> _addOrUpdateEvent() async {
    if (!_formKey.currentState!.validate()) return;

    EventModel event = EventModel(
      id: editingEventId ?? '',
      title: _title.text.trim(),
      date: _date.text.trim(),
      location: _organizer.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      image: _image.text.trim(),
      category: _category,
    );

    if (editingEventId == null) {
      await _controller.addEvent(event);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Event added successfully!")),
      );
    } else {
      await _controller.updateEvent(editingEventId!, event);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Event updated successfully!")),
      );
    }

    _clearForm();
  }

  void _clearForm() {
    _title.clear();
    _date.clear();
    _organizer.clear();
    _phone.clear();
    _email.clear();
    _image.clear();
    _category = "Cultural";
    editingEventId = null;
    setState(() {});
  }

  void _editEvent(EventModel event) {
    setState(() {
      editingEventId = event.id;
      _title.text = event.title;
      _date.text = event.date;
      _organizer.text = event.location;
      _phone.text = event.phone;
      _email.text = event.email;
      _image.text = event.image;
      _category = event.category;
    });
  }

  // ------------------ View Participants ------------------
  void _showParticipants(EventModel event) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: SizedBox(
            height: 400,
            width: 350,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Colors.deepOrange,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Center(
                    child: Text(
                      "Participants of ${event.title}",
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('events')
                        .doc(event.id)
                        .collection('participants')
                        .orderBy('joinedAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                            child: CircularProgressIndicator(
                                color: Colors.deepOrange));
                      }
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text("No participants yet."),
                        );
                      }

                      final participants = snapshot.data!.docs;

                      return ListView.builder(
                        itemCount: participants.length,
                        itemBuilder: (context, index) {
                          final data = participants[index].data()
                              as Map<String, dynamic>;

                          return ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Colors.orangeAccent,
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            title: Text(data['name'] ?? 'Unknown'),
                            subtitle: Text(
                              "${data['email'] ?? ''}\n${data['phone'] ?? ''}",
                            ),
                            isThreeLine: true,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ------------------ Event List ------------------
  Widget buildEventList() {
    return StreamBuilder<List<EventModel>>(
      stream: _controller.getAllEvents(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.deepOrange));
        }

        final events = snapshot.data!;
        if (events.isEmpty) {
          return const Center(child: Text("No events added yet."));
        }

        return ListView.builder(
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            final imageUrl = event.image.isNotEmpty
                ? event.image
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
                title: Text(event.title),
                subtitle: Text(
                    "Category: ${event.category}\nDate: ${event.date}\nLocation: ${event.location}"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.group, color: Colors.green),
                      tooltip: "View Participants",
                      onPressed: () => _showParticipants(event),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _editEvent(event),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _controller.deleteEvent(event.id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Event Management"),
        backgroundColor: const Color.fromARGB(255, 248, 116, 67),
      ),
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 1, child: buildForm()),
            const SizedBox(width: 20),
            Expanded(flex: 2, child: buildEventList()),
          ],
        ),
      ),
    );
  }
}
