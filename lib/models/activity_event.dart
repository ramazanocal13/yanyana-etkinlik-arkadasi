import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityEvent {
  const ActivityEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.description,
    required this.hostId,
    required this.hostName,
    required this.startsAt,
    required this.capacity,
    required this.attendeeIds,
    this.hostPhotoUrl,
  });

  final String id;
  final String title;
  final String category;
  final String location;
  final String description;
  final String hostId;
  final String hostName;
  final DateTime startsAt;
  final int capacity;
  final List<String> attendeeIds;
  final String? hostPhotoUrl;

  int get participantCount => attendeeIds.length;
  bool get isFull => participantCount >= capacity;

  ActivityEvent copyWith({List<String>? attendeeIds}) => ActivityEvent(
    id: id,
    title: title,
    category: category,
    location: location,
    description: description,
    hostId: hostId,
    hostName: hostName,
    startsAt: startsAt,
    capacity: capacity,
    attendeeIds: attendeeIds ?? this.attendeeIds,
    hostPhotoUrl: hostPhotoUrl,
  );

  factory ActivityEvent.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final start = data['startsAt'];

    return ActivityEvent(
      id: doc.id,
      title: data['title'] as String? ?? 'Yeni etkinlik',
      category: data['category'] as String? ?? 'Sosyal',
      location: data['location'] as String? ?? '',
      description: data['description'] as String? ?? '',
      hostId: data['hostId'] as String? ?? '',
      hostName: data['hostName'] as String? ?? 'Bir katılımcı',
      startsAt: start is Timestamp ? start.toDate() : DateTime.now(),
      capacity: (data['capacity'] as num?)?.toInt() ?? 6,
      attendeeIds: List<String>.from(data['attendeeIds'] as List? ?? const []),
      hostPhotoUrl: data['hostPhotoUrl'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'category': category,
    'location': location,
    'description': description,
    'hostId': hostId,
    'hostName': hostName,
    'hostPhotoUrl': hostPhotoUrl,
    'startsAt': Timestamp.fromDate(startsAt),
    'capacity': capacity,
    'attendeeIds': attendeeIds,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

class JoinRequest {
  const JoinRequest({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.hostId,
    required this.requesterId,
    required this.requesterName,
    required this.note,
    required this.status,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final String hostId;
  final String requesterId;
  final String requesterName;
  final String note;
  final String status;

  factory JoinRequest.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return JoinRequest(
      id: doc.id,
      eventId: data['eventId'] as String? ?? '',
      eventTitle: data['eventTitle'] as String? ?? 'Etkinlik',
      hostId: data['hostId'] as String? ?? '',
      requesterId: data['requesterId'] as String? ?? '',
      requesterName: data['requesterName'] as String? ?? 'Katılımcı',
      note: data['note'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime sentAt;

  factory ChatMessage.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final sentAt = data['sentAt'];
    return ChatMessage(
      id: doc.id,
      senderId: data['senderId'] as String? ?? '',
      senderName: data['senderName'] as String? ?? 'Katılımcı',
      text: data['text'] as String? ?? '',
      sentAt: sentAt is Timestamp ? sentAt.toDate() : DateTime.now(),
    );
  }
}
