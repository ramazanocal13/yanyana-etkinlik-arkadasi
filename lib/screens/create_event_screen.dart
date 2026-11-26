import 'package:flutter/material.dart';

import '../app.dart';
import '../data/demo_workspace.dart';
import '../models/activity_event.dart';
import '../services/event_service.dart';
import 'common_widgets.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({
    super.key,
    required this.demoMode,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
  });

  final bool demoMode;
  final String userId;
  final String userName;
  final String? userPhotoUrl;

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _location = TextEditingController();
  final _description = TextEditingController();
  final _capacity = TextEditingController(text: '6');
  String _category = 'Spor';
  DateTime _startsAt = DateTime.now().add(const Duration(days: 1));
  bool _saving = false;

  static const _categories = [
    'Spor',
    'Koşu',
    'Macera',
    'Doğa',
    'Kahve',
    'Kültür',
    'Sosyal',
  ];

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    _capacity.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _startsAt.isBefore(DateTime.now())
          ? DateTime.now().add(const Duration(days: 1))
          : _startsAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(
            context,
          ).colorScheme.copyWith(primary: AppColors.green),
        ),
        child: child!,
      ),
    );
    if (selected == null) return;
    setState(
      () => _startsAt = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _startsAt.hour,
        _startsAt.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startsAt),
    );
    if (selected == null) return;
    setState(
      () => _startsAt = DateTime(
        _startsAt.year,
        _startsAt.month,
        _startsAt.day,
        selected.hour,
        selected.minute,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final event = ActivityEvent(
      id: 'event-${DateTime.now().microsecondsSinceEpoch}',
      title: _title.text.trim(),
      category: _category,
      location: _location.text.trim(),
      description: _description.text.trim(),
      hostId: widget.userId,
      hostName: widget.userName,
      hostPhotoUrl: widget.userPhotoUrl,
      startsAt: _startsAt,
      capacity: int.parse(_capacity.text.trim()),
      attendeeIds: [widget.userId],
    );

    try {
      if (widget.demoMode) {
        DemoWorkspace.instance.createEvent(event);
      } else {
        await EventService.instance.createEvent(event);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Etkinliğin yayında. Ekibin seni bulabilir!'),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Etkinlik oluşturulamadı: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: const Text(
        'Etkinlik oluştur',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      backgroundColor: AppColors.canvas,
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 26),
              children: [
                const Text(
                  'Aklındaki planı paylaş.',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.5,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Katılmak isteyenler sana istek gönderir; kabul edince sohbet grubunuz açılır.',
                  style: TextStyle(color: AppColors.muted, height: 1.45),
                ),
                const SizedBox(height: 23),
                _FieldLabel('Etkinlik adı'),
                TextFormField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Örn. Hafta sonu paintball',
                  ),
                  validator: (value) => value == null || value.trim().length < 4
                      ? 'Etkinlik adını biraz daha açık yaz.'
                      : null,
                ),
                const SizedBox(height: 18),
                _FieldLabel('Kategori'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((category) {
                    final selected = _category == category;
                    return ChoiceChip(
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _category = category),
                      label: Text('${categoryEmoji(category)}  $category'),
                      backgroundColor: AppColors.paper,
                      selectedColor: AppColors.greenPale,
                      side: BorderSide(
                        color: selected ? AppColors.green : AppColors.line,
                      ),
                      labelStyle: TextStyle(
                        color: selected ? AppColors.greenDark : AppColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                _FieldLabel('Buluşma yeri'),
                TextFormField(
                  controller: _location,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Örn. Moda Sahili, Kadıköy',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) => value == null || value.trim().length < 3
                      ? 'Buluşma yerini yaz.'
                      : null,
                ),
                const SizedBox(height: 18),
                _FieldLabel('Tarih ve saat'),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(
                          Icons.calendar_month_outlined,
                          size: 18,
                        ),
                        label: Text(
                          formatEventDate(_startsAt).split(' · ').first,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          minimumSize: const Size(0, 48),
                          side: const BorderSide(color: AppColors.line),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule_rounded, size: 18),
                      label: Text(
                        '${_startsAt.hour.toString().padLeft(2, '0')}:${_startsAt.minute.toString().padLeft(2, '0')}',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        minimumSize: const Size(0, 48),
                        side: const BorderSide(color: AppColors.line),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _FieldLabel('Kaç kişi katılabilsin?'),
                TextFormField(
                  controller: _capacity,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: '6',
                    prefixIcon: Icon(Icons.people_alt_outlined),
                  ),
                  validator: (value) {
                    final count = int.tryParse(value ?? '');
                    if (count == null || count < 2 || count > 50) {
                      return '2 ile 50 arasında bir sayı seç.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _FieldLabel('Kısaca anlat'),
                TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText:
                        'Tempo, ekipman ya da katılmak isteyenlerin bilmesi gerekenler…',
                  ),
                  validator: (value) => value == null || value.trim().length < 8
                      ? 'Etkinliği birkaç cümleyle tanıt.'
                      : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 19,
                            height: 19,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.rocket_launch_rounded, size: 19),
                    label: Text(
                      _saving ? 'Yayınlanıyor…' : 'Etkinliği yayınla',
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                const Center(
                  child: Text(
                    'Katılımcı isteklerini Planlar sekmesinden yönetebilirsin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      label,
      style: const TextStyle(
        color: AppColors.ink,
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
    ),
  );
}
