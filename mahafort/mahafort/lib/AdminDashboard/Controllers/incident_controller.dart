import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mahafort/AdminDashboard/model/incident_mode.dart';

class IncidentDatabase {
  static final IncidentDatabase instance = IncidentDatabase._init();
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'incidents';

  IncidentDatabase._init();

  // Add incident to Firebase
  Future<String> addIncident(IncidentModel incident) async {
    try {
      print('📝 Adding incident to Firebase...');
      
      final docRef = await _firestore.collection(_collectionName).add({
        'reporterName': incident.reporterName,
        'incidentType': incident.incidentType,
        'location': incident.location,
        'description': incident.description,
        'timestamp': incident.timestamp.toIso8601String(),
        'status': incident.status,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ Incident added with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error adding incident: $e');
      rethrow;
    }
  }

  // Get all incidents from Firebase
  Future<List<IncidentModel>> getAllIncidents() async {
    try {
      print('🔍 Fetching incidents from Firebase...');
      
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .orderBy('timestamp', descending: true)
          .get();
      
      print('✅ Found ${querySnapshot.docs.length} incidents');
      
      final incidents = querySnapshot.docs.map((doc) {
        return IncidentModel.fromFirestore(doc.id, doc.data());
      }).toList();
      
      return incidents;
    } catch (e) {
      print('❌ Error fetching incidents: $e');
      rethrow;
    }
  }

  // Get incidents stream (real-time updates)
  Stream<List<IncidentModel>> getIncidentsStream() {
    try {
      print('📡 Starting real-time incident stream...');
      
      return _firestore
          .collection(_collectionName)
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) {
            print('📊 Stream update: ${snapshot.docs.length} incidents');
            return snapshot.docs.map((doc) {
              return IncidentModel.fromFirestore(doc.id, doc.data());
            }).toList();
          });
    } catch (e) {
      print('❌ Error creating stream: $e');
      rethrow;
    }
  }

  // Get incident by ID
  Future<IncidentModel?> getIncidentById(String id) async {
    try {
      final doc = await _firestore.collection(_collectionName).doc(id).get();
      
      if (doc.exists) {
        return IncidentModel.fromFirestore(doc.id, doc.data()!);
      }
      return null;
    } catch (e) {
      print('❌ Error getting incident: $e');
      rethrow;
    }
  }

  // Update incident status
  Future<void> updateIncidentStatus(String id, String newStatus) async {
    try {
      print('🔄 Updating incident $id to $newStatus');
      
      await _firestore.collection(_collectionName).doc(id).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ Status updated successfully');
    } catch (e) {
      print('❌ Error updating status: $e');
      rethrow;
    }
  }

  // Delete incident
  Future<void> deleteIncident(String id) async {
    try {
      print('🗑 Deleting incident $id');
      
      await _firestore.collection(_collectionName).doc(id).delete();
      
      print('✅ Incident deleted');
    } catch (e) {
      print('❌ Error deleting incident: $e');
      rethrow;
    }
  }

  // Get incidents by status
  Future<List<IncidentModel>> getIncidentsByStatus(String status) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collectionName)
          .where('status', isEqualTo: status)
          .orderBy('timestamp', descending: true)
          .get();
      
      return querySnapshot.docs.map((doc) {
        return IncidentModel.fromFirestore(doc.id, doc.data());
      }).toList();
    } catch (e) {
      print('❌ Error fetching by status: $e');
      rethrow;
    }
  }

  // Clear all incidents (for testing only!)
  Future<void> clearAllIncidents() async {
    try {
      final snapshot = await _firestore.collection(_collectionName).get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      print('🧹 All incidents cleared');
    } catch (e) {
      print('❌ Error clearing incidents: $e');
      rethrow;
    }
  }
}