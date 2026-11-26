import 'package:flutter/material.dart';

import '../app.dart';
import '../models/activity_event.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.small = false});

  final bool small;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: small ? 35 : 42,
        height: small ? 35 : 42,
        decoration: BoxDecoration(
          color: AppColors.green,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          Icons.handshake_rounded,
          color: Colors.white,
          size: small ? 21 : 25,
        ),
      ),
      const SizedBox(width: 10),
      Text(
        'YanYana',
        style: TextStyle(
          color: AppColors.ink,
          fontSize: small ? 19 : 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -.5,
        ),
      ),
    ],
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontSize: 29, height: 1.1),
            ),
            const SizedBox(height: 7),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 12), trailing!],
    ],
  );
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.name = '',
    this.photoUrl,
    this.radius = 17,
    this.backgroundColor = AppColors.greenPale,
  });

  final String name;
  final String? photoUrl;
  final double radius;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final image = photoUrl;
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      foregroundImage: image == null || image.isEmpty
          ? null
          : NetworkImage(image),
      child: image == null || image.isEmpty
          ? Text(
              name.isEmpty ? '?' : name.substring(0, 1).toUpperCase(),
              style: TextStyle(
                color: AppColors.greenDark,
                fontSize: radius * .8,
                fontWeight: FontWeight.w800,
              ),
            )
          : null,
    );
  }
}

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
    this.trailing,
  });

  final ActivityEvent event;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(event.category);
    return Material(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${categoryEmoji(event.category)}  ${event.category}',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  ?trailing,
                  if (trailing == null)
                    const Icon(
                      Icons.arrow_outward_rounded,
                      size: 18,
                      color: AppColors.muted,
                    ),
                ],
              ),
              const SizedBox(height: 13),
              Text(
                event.title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 17,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 15,
                runSpacing: 8,
                children: [
                  _MetaItem(
                    icon: Icons.calendar_today_rounded,
                    label: formatEventDate(event.startsAt),
                  ),
                  _MetaItem(
                    icon: Icons.location_on_outlined,
                    label: event.location,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  UserAvatar(
                    name: event.hostName,
                    photoUrl: event.hostPhotoUrl,
                    radius: 13,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      event.hostName,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.people_alt_outlined,
                    size: 17,
                    color: AppColors.green,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${event.participantCount}/${event.capacity}',
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: AppColors.muted),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
    ],
  );
}

String categoryEmoji(String category) => switch (category) {
  'Koşu' => '🏃',
  'Macera' => '🎯',
  'Doğa' => '🌿',
  'Kahve' => '☕',
  'Kültür' => '🎭',
  _ => '✨',
};

Color categoryColor(String category) => switch (category) {
  'Koşu' => const Color(0xFF28795C),
  'Macera' => const Color(0xFFBB6C32),
  'Doğa' => const Color(0xFF537C45),
  'Kahve' => const Color(0xFF875B3C),
  'Kültür' => const Color(0xFF7060A8),
  _ => AppColors.green,
};

String formatEventDate(DateTime date) {
  const weekdays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  const months = [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];
  final weekday = weekdays[date.weekday - 1];
  final month = months[date.month - 1];
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$weekday, ${date.day} $month · $hour:$minute';
}
