import 'package:flutter/material.dart';

import '../app.dart';
import '../data/demo_workspace.dart';
import '../models/activity_event.dart';
import '../services/event_service.dart';
import 'chat_screen.dart';
import 'common_widgets.dart';
import 'create_event_screen.dart';
import 'event_detail_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.demoMode,
    required this.userId,
    required this.userName,
    required this.onSignOut,
    this.userEmail,
    this.userPhotoUrl,
  });

  final bool demoMode;
  final String userId;
  final String userName;
  final String? userEmail;
  final String? userPhotoUrl;
  final Future<void> Function() onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _goToRequests() => setState(() => _selectedIndex = 1);

  void _openEvent(ActivityEvent event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EventDetailScreen(
          event: event,
          demoMode: widget.demoMode,
          userId: widget.userId,
          userName: widget.userName,
          userPhotoUrl: widget.userPhotoUrl,
          onManageRequests: _goToRequests,
          onOpenChat: _openChat,
        ),
      ),
    );
  }

  void _openChat(ActivityEvent event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          event: event,
          demoMode: widget.demoMode,
          userId: widget.userId,
          userName: widget.userName,
        ),
      ),
    );
  }

  Future<void> _createEvent() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CreateEventScreen(
          demoMode: widget.demoMode,
          userId: widget.userId,
          userName: widget.userName,
          userPhotoUrl: widget.userPhotoUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DiscoverPage(
        demoMode: widget.demoMode,
        userId: widget.userId,
        userName: widget.userName,
        userPhotoUrl: widget.userPhotoUrl,
        onOpenEvent: _openEvent,
      ),
      _PlansPage(
        demoMode: widget.demoMode,
        userId: widget.userId,
        userName: widget.userName,
        onOpenEvent: _openEvent,
        onOpenChat: _openChat,
      ),
      _ChatsPage(
        demoMode: widget.demoMode,
        userId: widget.userId,
        userName: widget.userName,
        onOpenChat: _openChat,
      ),
      _ProfilePage(
        demoMode: widget.demoMode,
        userName: widget.userName,
        userEmail: widget.userEmail,
        userPhotoUrl: widget.userPhotoUrl,
        onSignOut: widget.onSignOut,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                _TopBar(
                  userName: widget.userName,
                  userPhotoUrl: widget.userPhotoUrl,
                  demoMode: widget.demoMode,
                  onProfile: () => setState(() => _selectedIndex = 3),
                ),
                Expanded(
                  child: IndexedStack(index: _selectedIndex, children: pages),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createEvent,
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.ink,
        elevation: 1,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Etkinlik aç',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        backgroundColor: AppColors.paper,
        indicatorColor: AppColors.greenPale,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Keşfet',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: 'Planlar',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Sohbet',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.userName,
    required this.userPhotoUrl,
    required this.demoMode,
    required this.onProfile,
  });

  final String userName;
  final String? userPhotoUrl;
  final bool demoMode;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 5),
    child: Row(
      children: [
        const BrandMark(small: true),
        const Spacer(),
        if (demoMode)
          Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.greenPale,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'DEMO',
              style: TextStyle(
                color: AppColors.greenDark,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: .6,
              ),
            ),
          ),
        const Row(
          children: [
            Icon(Icons.place_outlined, size: 17, color: AppColors.muted),
            SizedBox(width: 4),
            Text(
              'İstanbul',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(width: 4),
        InkWell(
          onTap: onProfile,
          borderRadius: BorderRadius.circular(30),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: UserAvatar(
              name: userName,
              photoUrl: userPhotoUrl,
              radius: 17,
            ),
          ),
        ),
      ],
    ),
  );
}

class _DiscoverPage extends StatefulWidget {
  const _DiscoverPage({
    required this.demoMode,
    required this.userId,
    required this.userName,
    required this.onOpenEvent,
    this.userPhotoUrl,
  });

  final bool demoMode;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final ValueChanged<ActivityEvent> onOpenEvent;

  @override
  State<_DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<_DiscoverPage> {
  String _category = 'Tümü';
  String _search = '';
  static const _categories = [
    'Tümü',
    'Koşu',
    'Macera',
    'Doğa',
    'Kahve',
    'Kültür',
  ];

  @override
  Widget build(BuildContext context) {
    if (widget.demoMode) {
      return AnimatedBuilder(
        animation: DemoWorkspace.instance,
        builder: (context, _) =>
            _buildContent(DemoWorkspace.instance.discoverEvents),
      );
    }
    return StreamBuilder<List<ActivityEvent>>(
      stream: EventService.instance.watchEvents(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ErrorMessage(
            message:
                'Etkinlikler yüklenemedi. Firebase bağlantısını kontrol edin.',
          );
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.green),
          );
        }
        return _buildContent(snapshot.data!);
      },
    );
  }

  Widget _buildContent(List<ActivityEvent> events) {
    final visibleEvents = events.where((event) {
      final categoryMatches =
          _category == 'Tümü' || event.category == _category;
      final search = _search.trim().toLowerCase();
      final searchMatches =
          search.isEmpty ||
          event.title.toLowerCase().contains(search) ||
          event.location.toLowerCase().contains(search) ||
          event.description.toLowerCase().contains(search);
      return categoryMatches && searchMatches;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 21, 20, 124),
      children: [
        PageHeading(
          title: 'Bir plan yap.',
          subtitle: 'Sana eşlik edecek ekibi bul.',
        ),
        const SizedBox(height: 19),
        TextField(
          onChanged: (value) => setState(() => _search = value),
          decoration: const InputDecoration(
            hintText: 'Etkinlik ya da konum ara',
            prefixIcon: Icon(Icons.search_rounded, color: AppColors.green),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = _category == category;
              return ChoiceChip(
                label: Text(category),
                selected: selected,
                onSelected: (_) => setState(() => _category = category),
                selectedColor: AppColors.green,
                backgroundColor: AppColors.paper,
                side: BorderSide(
                  color: selected ? AppColors.green : AppColors.line,
                ),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppColors.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
                showCheckmark: false,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              );
            },
          ),
        ),
        const SizedBox(height: 21),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Yakın planlar',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${visibleEvents.length} etkinlik',
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (visibleEvents.isEmpty)
          const _EmptyState(
            icon: Icons.event_busy_rounded,
            title: 'Şimdilik plan yok',
            message:
                'Aramana uyan bir etkinlik bulamadık. İlk planı sen açabilirsin.',
          )
        else
          ...visibleEvents.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EventCard(
                event: event,
                onTap: () => widget.onOpenEvent(event),
              ),
            ),
          ),
      ],
    );
  }
}

class _PlansPage extends StatefulWidget {
  const _PlansPage({
    required this.demoMode,
    required this.userId,
    required this.userName,
    required this.onOpenEvent,
    required this.onOpenChat,
  });

  final bool demoMode;
  final String userId;
  final String userName;
  final ValueChanged<ActivityEvent> onOpenEvent;
  final ValueChanged<ActivityEvent> onOpenChat;

  @override
  State<_PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<_PlansPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 21, 20, 124),
    children: [
      const PageHeading(
        title: 'Planların',
        subtitle: 'Etkinliklerini ve gelen istekleri yönet.',
      ),
      const SizedBox(height: 19),
      SegmentedButton<int>(
        segments: [
          const ButtonSegment(value: 0, label: Text('Etkinliklerim')),
          ButtonSegment(value: 1, label: Text(_requestLabel())),
        ],
        selected: {_tab},
        onSelectionChanged: (selected) => setState(() => _tab = selected.first),
        showSelectedIcon: false,
      ),
      const SizedBox(height: 17),
      if (_tab == 0) _buildMyEvents() else _buildRequests(),
    ],
  );

  String _requestLabel() {
    final count = widget.demoMode
        ? DemoWorkspace.instance.pendingRequests.length
        : 0;
    return count == 0 ? 'Katılım istekleri' : 'İstekler · $count';
  }

  Widget _buildMyEvents() {
    if (widget.demoMode) {
      return AnimatedBuilder(
        animation: DemoWorkspace.instance,
        builder: (context, _) => _eventList(DemoWorkspace.instance.myEvents),
      );
    }
    return StreamBuilder<List<ActivityEvent>>(
      stream: EventService.instance.watchMyEvents(widget.userId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ErrorMessage(message: 'Etkinliklerin yüklenemedi.');
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.green),
          );
        }
        return _eventList(snapshot.data!);
      },
    );
  }

  Widget _eventList(List<ActivityEvent> events) {
    if (events.isEmpty) {
      return const _EmptyState(
        icon: Icons.event_available_outlined,
        title: 'Henüz planın yok',
        message:
            'Bir etkinliğe katılma isteği gönder ya da kendi planını oluştur.',
      );
    }
    return Column(
      children: events
          .map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EventCard(
                event: event,
                onTap: () => widget.onOpenEvent(event),
                trailing: IconButton(
                  tooltip: 'Etkinlik sohbeti',
                  onPressed: event.attendeeIds.length > 1
                      ? () => widget.onOpenChat(event)
                      : null,
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: AppColors.green,
                    size: 20,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildRequests() {
    if (widget.demoMode) {
      return AnimatedBuilder(
        animation: DemoWorkspace.instance,
        builder: (context, _) =>
            _requestList(DemoWorkspace.instance.pendingRequests),
      );
    }
    return StreamBuilder<List<JoinRequest>>(
      stream: EventService.instance.watchIncomingRequests(widget.userId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ErrorMessage(
            message:
                'Katılım istekleri yüklenemedi. Firestore sorgu ayarlarını kontrol edin.',
          );
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.green),
          );
        }
        return _requestList(snapshot.data!);
      },
    );
  }

  Widget _requestList(List<JoinRequest> requests) {
    if (requests.isEmpty) {
      return const _EmptyState(
        icon: Icons.inbox_outlined,
        title: 'Yeni istek yok',
        message: 'Etkinliğine katılmak isteyen biri olursa burada göreceksin.',
      );
    }
    return Column(
      children: requests
          .map(
            (request) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _JoinRequestCard(
                request: request,
                onRespond: (accept) async {
                  if (widget.demoMode) {
                    DemoWorkspace.instance.respondToRequest(
                      request,
                      accept: accept,
                    );
                  } else {
                    try {
                      await EventService.instance.respondToRequest(
                        request,
                        accept: accept,
                      );
                    } catch (error) {
                      if (mounted) {
                        _showSnack(context, 'İstek güncellenemedi: $error');
                      }
                    }
                  }
                  if (mounted) {
                    _showSnack(
                      context,
                      accept
                          ? 'Katılımcı kabul edildi. Etkinlik sohbeti hazır.'
                          : 'Katılım isteği reddedildi.',
                    );
                  }
                },
              ),
            ),
          )
          .toList(),
    );
  }
}

class _JoinRequestCard extends StatelessWidget {
  const _JoinRequestCard({required this.request, required this.onRespond});

  final JoinRequest request;
  final ValueChanged<bool> onRespond;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(21),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const UserAvatar(name: 'Mert', radius: 21),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.requesterName,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    request.eventTitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.mark_email_unread_outlined,
              color: AppColors.green,
              size: 21,
            ),
          ],
        ),
        const SizedBox(height: 13),
        Text(
          request.note,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 13,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => onRespond(false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.muted,
                  side: const BorderSide(color: AppColors.line),
                  minimumSize: const Size(0, 44),
                ),
                child: const Text('Reddet'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => onRespond(true),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Kabul et'),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ChatsPage extends StatelessWidget {
  const _ChatsPage({
    required this.demoMode,
    required this.userId,
    required this.userName,
    required this.onOpenChat,
  });

  final bool demoMode;
  final String userId;
  final String userName;
  final ValueChanged<ActivityEvent> onOpenChat;

  @override
  Widget build(BuildContext context) {
    if (demoMode) {
      return AnimatedBuilder(
        animation: DemoWorkspace.instance,
        builder: (context, _) => _content(
          context,
          DemoWorkspace.instance.myEvents
              .where((event) => event.attendeeIds.length > 1)
              .toList(),
        ),
      );
    }
    return StreamBuilder<List<ActivityEvent>>(
      stream: EventService.instance.watchMyEvents(userId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ErrorMessage(message: 'Sohbetler yüklenemedi.');
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.green),
          );
        }
        return _content(
          context,
          snapshot.data!
              .where((event) => event.attendeeIds.length > 1)
              .toList(),
        );
      },
    );
  }

  Widget _content(BuildContext context, List<ActivityEvent> events) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 21, 20, 124),
    children: [
      const PageHeading(
        title: 'Sohbetler',
        subtitle: 'Ekibinle planı birlikte netleştir.',
      ),
      const SizedBox(height: 17),
      if (events.isEmpty)
        const _EmptyState(
          icon: Icons.forum_outlined,
          title: 'Henüz sohbet yok',
          message:
              'Bir etkinliğe kabul edildiğinde grup sohbetiniz burada açılır.',
        )
      else
        ...events.map(
          (event) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () => onOpenChat(event),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 47,
                        height: 47,
                        decoration: BoxDecoration(
                          color: categoryColor(
                            event.category,
                          ).withValues(alpha: .13),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            categoryEmoji(event.category),
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${event.participantCount} kişi · ${formatEventDate(event.startsAt)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({
    required this.demoMode,
    required this.userName,
    required this.userEmail,
    required this.userPhotoUrl,
    required this.onSignOut,
  });

  final bool demoMode;
  final String userName;
  final String? userEmail;
  final String? userPhotoUrl;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 21, 20, 124),
    children: [
      const PageHeading(
        title: 'Profilin',
        subtitle: 'Kendini tanıt, ekipler seni tanısın.',
      ),
      const SizedBox(height: 25),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            UserAvatar(name: userName, photoUrl: userPhotoUrl, radius: 31),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    demoMode ? 'Örnek profil' : userEmail ?? 'Google hesabı',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (!demoMode)
              const Icon(
                Icons.verified_rounded,
                color: AppColors.green,
                size: 23,
              ),
          ],
        ),
      ),
      const SizedBox(height: 17),
      _ProfileInfoRow(
        icon: Icons.favorite_border_rounded,
        title: 'İlgi alanları',
        subtitle: 'Spor, doğa, yeni yerler',
      ),
      const SizedBox(height: 9),
      _ProfileInfoRow(
        icon: Icons.location_on_outlined,
        title: 'Şehir',
        subtitle: 'İstanbul',
      ),
      const SizedBox(height: 21),
      OutlinedButton.icon(
        onPressed: onSignOut,
        icon: const Icon(Icons.logout_rounded),
        label: Text(demoMode ? 'Demo modundan çık' : 'Çıkış yap'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.greenDark,
          minimumSize: const Size(0, 50),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      if (demoMode) ...[
        const SizedBox(height: 15),
        const Text(
          'Demo etkinlikleri geçici bellekte tutulur ve uygulama kapanınca sıfırlanır.',
          style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.45),
        ),
      ],
    ],
  );
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.line),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppColors.green, size: 21),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 27),
    decoration: BoxDecoration(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      children: [
        Icon(icon, color: AppColors.green, size: 30),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.muted,
            height: 1.45,
            fontSize: 12,
          ),
        ),
      ],
    ),
  );
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(26),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.muted, height: 1.5),
      ),
    ),
  );
}

void _showSnack(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
