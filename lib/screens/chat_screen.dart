import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../data/demo_workspace.dart';
import '../models/activity_event.dart';
import '../services/event_service.dart';
import 'common_widgets.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.event,
    required this.demoMode,
    required this.userId,
    required this.userName,
  });

  final ActivityEvent event;
  final bool demoMode;
  final String userId;
  final String userName;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    _controller.clear();
    setState(() => _sending = true);
    try {
      if (widget.demoMode) {
        DemoWorkspace.instance.sendMessage(widget.event, text);
      } else {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          throw StateError('Sohbet için tekrar giriş yapmalısın.');
        }
        await EventService.instance.sendMessage(
          eventId: widget.event.id,
          user: user,
          text: text,
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (error) {
      _controller.text = text;
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Mesaj gönderilemedi: $error')));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: categoryColor(
                widget.event.category,
              ).withValues(alpha: .12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(
              child: Text(
                categoryEmoji(widget.event.category),
                style: const TextStyle(fontSize: 19),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${widget.event.attendeeIds.length} kişi · grup sohbeti',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.canvas,
    ),
    body: SafeArea(
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 3, 16, 10),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.greenPale,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.event_available_outlined,
                  size: 17,
                  color: AppColors.greenDark,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${formatEventDate(widget.event.startsAt)} · ${widget.event.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.greenDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.demoMode ? _demoMessages() : _firebaseMessages(),
          ),
          _composer(),
        ],
      ),
    ),
  );

  Widget _demoMessages() => AnimatedBuilder(
    animation: DemoWorkspace.instance,
    builder: (context, _) =>
        _messageList(DemoWorkspace.instance.messagesFor(widget.event.id)),
  );

  Widget _firebaseMessages() => StreamBuilder<List<ChatMessage>>(
    stream: EventService.instance.watchMessages(widget.event.id),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Center(child: Text('Sohbet yüklenemedi.'));
      }
      if (!snapshot.hasData) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.green),
        );
      }
      return _messageList(snapshot.data!);
    },
  );

  Widget _messageList(List<ChatMessage> messages) {
    if (messages.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Text(
            'Sohbet başladı! Buluşma saati ya da yerini burada birlikte netleştirin. 🌿',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, height: 1.5),
          ),
        ),
      );
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        if (message.senderId == 'system') {
          return Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 9),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.greenPale,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                message.text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.greenDark,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
          );
        }

        final mine = message.senderId == widget.userId;
        return Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * .78,
            ),
            margin: const EdgeInsets.only(bottom: 11),
            padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
            decoration: BoxDecoration(
              color: mine ? AppColors.green : AppColors.paper,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(17),
                topRight: const Radius.circular(17),
                bottomLeft: Radius.circular(mine ? 17 : 5),
                bottomRight: Radius.circular(mine ? 5 : 17),
              ),
              border: mine ? null : Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!mine) ...[
                  Text(
                    message.senderName,
                    style: const TextStyle(
                      color: AppColors.green,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  message.text,
                  style: TextStyle(
                    color: mine ? Colors.white : AppColors.ink,
                    height: 1.4,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    _time(message.sentAt),
                    style: TextStyle(
                      color: mine ? Colors.white70 : AppColors.muted,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _composer() => Container(
    padding: EdgeInsets.fromLTRB(
      14,
      9,
      12,
      9 + MediaQuery.paddingOf(context).bottom,
    ),
    decoration: const BoxDecoration(
      color: AppColors.paper,
      border: Border(top: BorderSide(color: AppColors.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              hintText: 'Mesajını yaz…',
              filled: true,
              fillColor: AppColors.canvas,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(23),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(23),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(23),
                borderSide: const BorderSide(color: AppColors.green),
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        IconButton.filled(
          onPressed: _sending ? null : _send,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: Colors.white,
            fixedSize: const Size(45, 45),
          ),
          icon: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.arrow_upward_rounded),
        ),
      ],
    ),
  );

  String _time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
