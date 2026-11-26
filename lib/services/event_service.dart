import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/activity_event.dart';

class EventService {
  EventService._();

  static final EventService instance = EventService._();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ActivityEvent>> watchEvents() => _db
      .collection('events')
      .where('startsAt', isGreaterThanOrEqualTo: Timestamp.now())
      .orderBy('startsAt')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs.map(ActivityEvent.fromFirestore).toList(),
      );

  Stream<List<ActivityEvent>> watchMyEvents(String userId) => _db
      .collection('events')
      .where('attendeeIds', arrayContains: userId)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(ActivityEvent.fromFirestore).toList()
              ..sort((a, b) => a.startsAt.compareTo(b.startsAt)),
      );

  Future<String> createEvent(ActivityEvent event) async {
    final doc = await _db.collection('events').add(event.toFirestore());
    return doc.id;
  }

  Future<void> requestToJoin({
    required ActivityEvent event,
    required User user,
    String note = 'Etkinliğe katılmak istiyorum.',
  }) async {
    final request = event.id.isEmpty
        ? null
        : _db.collection('events').doc(event.id);
    if (request == null) throw StateError('Etkinlik bulunamadı.');

    await request.collection('requests').doc(user.uid).set({
      'eventId': event.id,
      'eventTitle': event.title,
      'hostId': event.hostId,
      'requesterId': user.uid,
      'requesterName': user.displayName ?? 'Yeni katılımcı',
      'requesterPhotoUrl': user.photoURL,
      'note': note,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<JoinRequest>> watchIncomingRequests(String hostId) => _db
      .collectionGroup('requests')
      .where('hostId', isEqualTo: hostId)
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(JoinRequest.fromFirestore).toList());

  Stream<String?> watchMyRequestStatus(String eventId, String userId) => _db
      .collection('events')
      .doc(eventId)
      .collection('requests')
      .doc(userId)
      .snapshots()
      .map((snapshot) => snapshot.data()?['status'] as String?);

  Future<void> respondToRequest(
    JoinRequest joinRequest, {
    required bool accept,
  }) async {
    final eventRef = _db.collection('events').doc(joinRequest.eventId);
    final requestRef = eventRef
        .collection('requests')
        .doc(joinRequest.requesterId);

    await _db.runTransaction((transaction) async {
      final eventSnapshot = await transaction.get(eventRef);
      if (!eventSnapshot.exists) {
        throw StateError('Etkinlik artık mevcut değil.');
      }

      final eventData = eventSnapshot.data() ?? <String, dynamic>{};
      final attendeeIds = List<String>.from(
        eventData['attendeeIds'] as List? ?? const [],
      );
      final capacity = (eventData['capacity'] as num?)?.toInt() ?? 0;
      if (accept &&
          !attendeeIds.contains(joinRequest.requesterId) &&
          attendeeIds.length >= capacity) {
        throw StateError('Etkinliğin kontenjanı doldu.');
      }

      transaction.update(requestRef, {
        'status': accept ? 'accepted' : 'declined',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (accept) {
        transaction.update(eventRef, {
          'attendeeIds': FieldValue.arrayUnion([joinRequest.requesterId]),
        });
      }
    });
  }

  Stream<List<ChatMessage>> watchMessages(String eventId) => _db
      .collection('events')
      .doc(eventId)
      .collection('messages')
      .orderBy('sentAt')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(ChatMessage.fromFirestore).toList());

  Future<void> sendMessage({
    required String eventId,
    required User user,
    required String text,
  }) async {
    await _db.collection('events').doc(eventId).collection('messages').add({
      'senderId': user.uid,
      'senderName': user.displayName ?? 'Katılımcı',
      'text': text,
      'sentAt': FieldValue.serverTimestamp(),
    });
  }
}
