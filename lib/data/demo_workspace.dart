import 'package:flutter/foundation.dart';

import '../models/activity_event.dart';

/// Firebase ayarları yapılana kadar akışları cihaz belleğinde gösterir.
class DemoWorkspace extends ChangeNotifier {
  DemoWorkspace._() : _events = _initialEvents();

  static final DemoWorkspace instance = DemoWorkspace._();

  static const demoUserId = 'demo-ece';
  static const demoUserName = 'Ece Aydın';

  final List<ActivityEvent> _events;
  final List<JoinRequest> _requests = [
    const JoinRequest(
      id: 'request-mert-paintball',
      eventId: 'paintball',
      eventTitle: 'Paintball ekibi kuruluyor',
      hostId: demoUserId,
      requesterId: 'demo-mert',
      requesterName: 'Mert Yılmaz',
      note:
          'Uzun zamandır oynamak istiyordum. Bir arkadaşımı da getirebilirim.',
      status: 'pending',
    ),
  ];

  final Map<String, List<ChatMessage>> _messages = {
    'sahil-kosusu': [
      ChatMessage(
        id: 'message-1',
        senderId: 'demo-deniz',
        senderName: 'Deniz',
        text: 'Herkese merhaba! Saat 9.00 gibi başlamayı düşünüyorum 🌤️',
        sentAt: DateTime.now().subtract(const Duration(minutes: 35)),
      ),
      ChatMessage(
        id: 'message-2',
        senderId: demoUserId,
        senderName: demoUserName,
        text: 'Bana uyar, buluşma noktasını paylaşabilir misin?',
        sentAt: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
    ],
  };

  List<ActivityEvent> get events => List.unmodifiable(_events);
  List<JoinRequest> get requests => List.unmodifiable(_requests);

  List<ActivityEvent> get myEvents =>
      _events.where((event) => event.attendeeIds.contains(demoUserId)).toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  List<ActivityEvent> get discoverEvents =>
      _events.where((event) => event.startsAt.isAfter(DateTime.now())).toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  List<JoinRequest> get pendingRequests => _requests
      .where(
        (request) =>
            request.hostId == demoUserId && request.status == 'pending',
      )
      .toList();

  String? requestStatus(String eventId, String userId) {
    for (final request in _requests) {
      if (request.eventId == eventId && request.requesterId == userId) {
        return request.status;
      }
    }
    return null;
  }

  List<ChatMessage> messagesFor(String eventId) =>
      List.unmodifiable(_messages[eventId] ?? const []);

  ActivityEvent? eventById(String eventId) {
    for (final event in _events) {
      if (event.id == eventId) return event;
    }
    return null;
  }

  void createEvent(ActivityEvent event) {
    _events.insert(0, event);
    notifyListeners();
  }

  void requestToJoin(ActivityEvent event) {
    if (requestStatus(event.id, demoUserId) != null) return;
    _requests.add(
      JoinRequest(
        id: 'request-${DateTime.now().microsecondsSinceEpoch}',
        eventId: event.id,
        eventTitle: event.title,
        hostId: event.hostId,
        requesterId: demoUserId,
        requesterName: demoUserName,
        note: 'Merhaba! Etkinliğe katılmak istiyorum. 🌿',
        status: 'pending',
      ),
    );
    notifyListeners();
  }

  void respondToRequest(JoinRequest request, {required bool accept}) {
    final index = _requests.indexWhere((item) => item.id == request.id);
    if (index < 0) return;

    final updated = JoinRequest(
      id: request.id,
      eventId: request.eventId,
      eventTitle: request.eventTitle,
      hostId: request.hostId,
      requesterId: request.requesterId,
      requesterName: request.requesterName,
      note: request.note,
      status: accept ? 'accepted' : 'declined',
    );
    _requests[index] = updated;

    if (accept) {
      final eventIndex = _events.indexWhere(
        (event) => event.id == request.eventId,
      );
      if (eventIndex >= 0) {
        final event = _events[eventIndex];
        _events[eventIndex] = event.copyWith(
          attendeeIds: [...event.attendeeIds, request.requesterId],
        );
      }
      final messages = _messages.putIfAbsent(request.eventId, () => []);
      messages.add(
        ChatMessage(
          id: 'message-${DateTime.now().microsecondsSinceEpoch}',
          senderId: 'system',
          senderName: 'YanYana',
          text:
              '${request.requesterName} ekibe katıldı. Sohbetten plan yapabilirsiniz!',
          sentAt: DateTime.now(),
        ),
      );
    }
    notifyListeners();
  }

  void sendMessage(ActivityEvent event, String text) {
    final messages = _messages.putIfAbsent(event.id, () => []);
    messages.add(
      ChatMessage(
        id: 'message-${DateTime.now().microsecondsSinceEpoch}',
        senderId: demoUserId,
        senderName: demoUserName,
        text: text,
        sentAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  static List<ActivityEvent> _initialEvents() {
    final now = DateTime.now();
    return [
      ActivityEvent(
        id: 'sahil-kosusu',
        title: 'Gün doğarken sahil koşusu',
        category: 'Koşu',
        location: 'Moda Sahili, Kadıköy',
        description:
            'Hafif tempoda, sohbet ederek 5 km koşuyoruz. İlk kez gelecekler de katılabilir.',
        hostId: 'demo-deniz',
        hostName: 'Deniz Kaya',
        startsAt: DateTime(now.year, now.month, now.day + 2, 9),
        capacity: 8,
        attendeeIds: const [demoUserId, 'demo-deniz', 'demo-elif'],
      ),
      ActivityEvent(
        id: 'paintball',
        title: 'Paintball ekibi kuruluyor',
        category: 'Macera',
        location: 'Arena İstanbul, Sarıyer',
        description:
            'Hafta sonu biraz adrenalin! Takımları alanda kurarız; daha önce oynamış olman gerekmiyor.',
        hostId: demoUserId,
        hostName: demoUserName,
        startsAt: DateTime(now.year, now.month, now.day + 3, 14),
        capacity: 10,
        attendeeIds: const [demoUserId, 'demo-berk'],
      ),
      ActivityEvent(
        id: 'kampus-kahve',
        title: 'Ders çıkışı kahve molası',
        category: 'Kahve',
        location: 'Kampüs Kahvesi, Beşiktaş',
        description:
            'Yeni insanlarla tanışıp kahve içelim. Sınav muhabbeti serbest ☕',
        hostId: 'demo-irem',
        hostName: 'İrem Demir',
        startsAt: DateTime(now.year, now.month, now.day + 4, 17, 30),
        capacity: 6,
        attendeeIds: const ['demo-irem'],
      ),
      ActivityEvent(
        id: 'orman-yuruyusu',
        title: 'Belgrad Ormanı keşif yürüyüşü',
        category: 'Doğa',
        location: 'Belgrad Ormanı, Sarıyer',
        description:
            'Yaklaşık 7 km, rahat tempoda bir doğa yürüyüşü. Termosunu ve rahat ayakkabını al.',
        hostId: 'demo-kaan',
        hostName: 'Kaan Yıldız',
        startsAt: DateTime(now.year, now.month, now.day + 6, 10),
        capacity: 9,
        attendeeIds: const ['demo-kaan', 'demo-selin', 'demo-ozan'],
      ),
    ];
  }
}
