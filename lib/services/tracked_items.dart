import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final trackedServiceProvider = Provider<TrackedService>((ref) {
  return TrackedService();
});

class TrackedService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> addToTracked({
    required String type,
    required String sourceId,
    required String sourceType,
    required String title,
    String status = 'planned',
    int progress = 0,
    Map<String, dynamic>? metadata,
  }) async {
    final userId = _auth.currentUser!.uid;
    await _firestore
        .collection('users/$userId/tracked/')
        .doc('${type}_$sourceId')
        .set({
          'type': type,
          'sourceId': sourceId,
          'sourceType': sourceType,
          'title': title,
          'status': status,
          'progress': progress,
          'lastUpdated': FieldValue.serverTimestamp(),
          if (metadata != null) ...metadata,
        });
  }

  Future<void> updateTrackedStatus({
    required String type,
    required String sourceId,
    required String status,
    int? progress,
  }) async {
    final userId = _auth.currentUser!.uid;
    await _firestore
        .collection('users/$userId/tracked/')
        .doc('${type}_$sourceId')
        .update({
          'status': status,
          if (progress != null) 'progress': progress,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
  }
}
