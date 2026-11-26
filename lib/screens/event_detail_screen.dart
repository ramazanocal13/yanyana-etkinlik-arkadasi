import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../data/demo_workspace.dart';
import '../models/activity_event.dart';
import '../services/event_service.dart';
import 'common_widgets.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.event,
    required this.demoMode,
    required this.userId,
    required this.userName,
    required this.onManageRequests,
    required this.onOpenChat,
    this.userPhotoUrl,
  });

  final ActivityEvent event;
  final bool demoMode;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final VoidCallback onManageRequests;
  final ValueChanged<ActivityEvent> onOpenChat;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    if (widget.demoMode) {
      return AnimatedBuilder(
        animation: DemoWorkspace.instance,
        builder: (context, _) {
          final event =
              DemoWorkspace.instance.eventById(widget.event.id) ?? widget.event;
          final status = DemoWorkspace.instance.requestStatus(
            event.id,
            widget.userId,
          );
          return _page(context, event, status);
        },
      );
    }

    final event = widget.event;
    final isHost = event.hostId == widget.userId;
    final isAttendee = event.attendeeIds.contains(widget.userId);
    if (isHost || isAttendee) return _page(context, event, null);

    return StreamBuilder<String?>(
      stream: EventService.instance.watchMyRequestStatus(
        event.id,
        widget.userId,
      ),
      builder: (context, snapshot) => _page(context, event, snapshot.data),
    );
  }

  Widget _page(
    BuildContext context,
    ActivityEvent event,
    String? requestStatus,
  ) {
    final isHost = event.hostId == widget.userId;
    final isAttendee = event.attendeeIds.contains(widget.userId);
    final categoryTint = categoryColor(event.category);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 7, 20, 5),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const Expanded(
                        child: Text(
                          'Etkinlik detayı',
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.ios_share_rounded,
                          color: AppColors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                    children: [
                      Container(
                        height: 185,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              categoryTint,
                              categoryTint.withValues(alpha: .74),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -12,
                              top: -29,
                              child: Container(
                                width: 170,
                                height: 170,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .13),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 3,
                              bottom: -48,
                              child: Container(
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .11),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${categoryEmoji(event.category)}  ${event.category}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  event.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    height: 1.16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -.4,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${event.participantCount} kişi ekibe katıldı',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: .9),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Positioned(
                              right: 22,
                              top: 31,
                              child: Text(
                                categoryEmoji(event.category),
                                style: const TextStyle(fontSize: 56),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 19),
                      _DetailLine(
                        icon: Icons.calendar_month_outlined,
                        title: 'Tarih ve saat',
                        value: formatEventDate(event.startsAt),
                      ),
                      const SizedBox(height: 10),
                      _DetailLine(
                        icon: Icons.location_on_outlined,
                        title: 'Buluşma noktası',
                        value: event.location,
                      ),
                      const SizedBox(height: 10),
                      _DetailLine(
                        icon: Icons.people_outline_rounded,
                        title: 'Kontenjan',
                        value:
                            '${event.participantCount} / ${event.capacity} kişi',
                      ),
                      const SizedBox(height: 21),
                      const Text(
                        'Etkinlik hakkında',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        event.description,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 14,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 21),
                      const Text(
                        'Düzenleyen',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.paper,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Row(
                          children: [
                            UserAvatar(
                              name: event.hostName,
                              photoUrl: event.hostPhotoUrl,
                              radius: 23,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    event.hostName,
                                    style: const TextStyle(
                                      color: AppColors.ink,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'Etkinlik düzenleyicisi',
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.green,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 21),
                      _ParticipantStrip(event: event),
                      const SizedBox(height: 27),
                      SizedBox(
                        width: double.infinity,
                        child: _actionButton(
                          event,
                          requestStatus,
                          isHost,
                          isAttendee,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionButton(
    ActivityEvent event,
    String? requestStatus,
    bool isHost,
    bool isAttendee,
  ) {
    if (isHost) {
      return FilledButton.icon(
        onPressed: () {
          Navigator.pop(context);
          widget.onManageRequests();
        },
        icon: const Icon(Icons.inbox_outlined),
        label: const Text('Katılım isteklerini yönet'),
      );
    }
    if (isAttendee) {
      return FilledButton.icon(
        onPressed: () => widget.onOpenChat(event),
        icon: const Icon(Icons.chat_bubble_outline_rounded),
        label: const Text('Etkinlik sohbetine git'),
      );
    }
    if (requestStatus == 'pending') {
      return FilledButton.icon(
        onPressed: null,
        icon: const Icon(Icons.hourglass_top_rounded),
        label: const Text('İsteğin gönderildi'),
      );
    }
    if (requestStatus == 'declined') {
      return FilledButton.icon(
        onPressed: null,
        icon: const Icon(Icons.info_outline_rounded),
        label: const Text('Bu istek yanıtlandı'),
      );
    }
    if (event.isFull) {
      return FilledButton.icon(
        onPressed: null,
        icon: const Icon(Icons.group_off_rounded),
        label: const Text('Kontenjan doldu'),
      );
    }

    return FilledButton.icon(
      onPressed: _sending ? null : () => _sendRequest(event),
      icon: _sending
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.send_rounded),
      label: Text(_sending ? 'İstek gönderiliyor…' : 'Katılım isteği gönder'),
    );
  }

  Future<void> _sendRequest(ActivityEvent event) async {
    setState(() => _sending = true);
    try {
      if (widget.demoMode) {
        DemoWorkspace.instance.requestToJoin(event);
      } else {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          throw StateError('Katılma isteği için giriş yapmalısın.');
        }
        await EventService.instance.requestToJoin(event: event, user: user);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('İsteğin etkinlik düzenleyicisine gönderildi.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('İstek gönderilemedi: $error')));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.line),
    ),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.greenPale,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.green, size: 19),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ParticipantStrip extends StatelessWidget {
  const _ParticipantStrip({required this.event});

  final ActivityEvent event;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Text(
        'Ekibe katılanlar',
        style: TextStyle(
          color: AppColors.ink,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      const Spacer(),
      for (final name in [
        event.hostName,
        'Ada',
        'Ege',
      ].take(event.attendeeIds.length < 3 ? event.attendeeIds.length : 3))
        Padding(
          padding: const EdgeInsets.only(left: 5),
          child: UserAvatar(name: name, radius: 15),
        ),
      const SizedBox(width: 7),
      Text(
        '${event.participantCount}/${event.capacity}',
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
