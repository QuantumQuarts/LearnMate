// =====================================================================
// schedule_page.dart — halaman Study Schedule (Kalender, Jadwal Belajar,
// Target Belajar, Reminder simulasi + DatePicker & TimePicker)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../materials/services/material_service.dart';
import '../models/schedule_model.dart';
import '../services/schedule_service.dart';
import '../widgets/calendar_widget.dart';
import '../widgets/schedule_card.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({
    super.key,
    required this.info,
    required this.onNavigate,
  });

  final ScreenInfo info;
  final NavigateTo onNavigate;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late DateTime _selectedDate = _today();
  late DateTime _focusedMonth =
      DateTime(_selectedDate.year, _selectedDate.month, 1);

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  Future<void> _openAddScheduleDialog(String userId) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final materials = materialService.materials;
    var selectedMaterialId = materials.first.id;
    var pickedDate = _selectedDate;
    var pickedTime = const TimeOfDay(hour: 19, minute: 30);
    var duration = 45;
    var reminder = true;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final c = ctx.cc;
            final timeLabel =
                '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';

            return AlertDialog(
              title: const Text('Tambah Jadwal Belajar'),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextField(
                          label: 'Judul Sesi Belajar',
                          controller: titleCtrl,
                          prefixIcon: Icons.edit_calendar_rounded,
                          validator: (v) => (v == null || v.trim().length < 3)
                              ? 'Judul minimal 3 karakter'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: selectedMaterialId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Materi Terkait',
                            prefixIcon: Icon(Icons.menu_book_rounded,
                                size: 20, color: c.textSecondary),
                            filled: true,
                            fillColor: c.cardColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusInner),
                              borderSide: BorderSide(color: c.cardBorder),
                            ),
                          ),
                          items: [
                            for (final m in materials)
                              DropdownMenuItem(
                                value: m.id,
                                child: Text(
                                  m.title,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() => selectedMaterialId = v);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final d = await showDatePicker(
                                    context: ctx,
                                    initialDate: pickedDate,
                                    firstDate: DateTime(2024),
                                    lastDate: DateTime(2030),
                                  );
                                  if (d != null) {
                                    setDialogState(() => pickedDate = d);
                                  }
                                },
                                icon: const Icon(Icons.calendar_today_rounded,
                                    size: 16),
                                label: Text(Helpers.formatDate(pickedDate)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final t = await showTimePicker(
                                    context: ctx,
                                    initialTime: pickedTime,
                                  );
                                  if (t != null) {
                                    setDialogState(() => pickedTime = t);
                                  }
                                },
                                icon: const Icon(Icons.access_time_rounded,
                                    size: 16),
                                label: Text(timeLabel),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text('Durasi belajar',
                            style: AppTextStyles.caption(ctx)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final mins in const [30, 45, 60, 90])
                              ChoiceChip(
                                label: Text('$mins mnt'),
                                selected: duration == mins,
                                showCheckmark: false,
                                onSelected: (_) =>
                                    setDialogState(() => duration = mins),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          label: 'Target belajar (opsional)',
                          controller: noteCtrl,
                          maxLines: 2,
                          prefixIcon: Icons.flag_outlined,
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Aktifkan reminder simulasi'),
                          subtitle: const Text(
                            'Pengingat lokal dalam aplikasi (tanpa notifikasi server).',
                            style: TextStyle(fontSize: 12),
                          ),
                          value: reminder,
                          onChanged: (v) => setDialogState(() => reminder = v),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    final mat = materialService.byId(selectedMaterialId)!;
                    scheduleService.addSchedule(
                      userId: userId,
                      title: titleCtrl.text,
                      materialId: mat.id,
                      materialTitle: mat.title,
                      date: pickedDate,
                      time: pickedTime,
                      durationMinutes: duration,
                      targetNote: noteCtrl.text,
                      reminderEnabled: reminder,
                    );
                    Navigator.of(ctx).pop(true);
                  },
                  child: const Text('Simpan Jadwal'),
                ),
              ],
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    noteCtrl.dispose();

    if (saved == true && mounted) {
      setState(() {
        _selectedDate = pickedDate;
        _focusedMonth = DateTime(pickedDate.year, pickedDate.month, 1);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Jadwal belajar ditambahkan untuk ${Helpers.formatDate(pickedDate)}.',
          ),
        ),
      );
    }
  }

  Future<void> _openTargetDialog(String userId, StudyTarget current) async {
    var daily = current.dailyMinutesGoal;
    var weekly = current.weeklySessionsGoal;

    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Atur Target Belajar'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Target harian: $daily menit/hari',
                  style: AppTextStyles.itemTitle(ctx)),
              Slider(
                value: daily.toDouble(),
                min: 15,
                max: 180,
                divisions: 11,
                label: '$daily mnt',
                onChanged: (v) => setDialogState(() => daily = v.round()),
              ),
              const SizedBox(height: 12),
              Text('Target mingguan: $weekly sesi/minggu',
                  style: AppTextStyles.itemTitle(ctx)),
              Slider(
                value: weekly.toDouble(),
                min: 1,
                max: 14,
                divisions: 13,
                label: '$weekly sesi',
                onChanged: (v) => setDialogState(() => weekly = v.round()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                scheduleService.updateTarget(
                  userId,
                  StudyTarget(
                    dailyMinutesGoal: daily,
                    weeklySessionsGoal: weekly,
                  ),
                );
                Navigator.of(ctx).pop(true);
              },
              child: const Text('Simpan Target'),
            ),
          ],
        ),
      ),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Target belajar berhasil diperbarui.'),
        ),
      );
    }
  }

  Future<void> _confirmDelete(String userId, StudySchedule schedule) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus jadwal belajar?'),
        content: Text('Jadwal "${schedule.title}" akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    scheduleService.deleteSchedule(userId, schedule.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Jadwal "${schedule.title}" dihapus.'),
      ),
    );
  }

  void _triggerSimulatedReminder(List<StudySchedule> upcoming) {
    final active = upcoming.where((s) => s.reminderEnabled).toList();
    if (active.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Belum ada jadwal dengan reminder aktif.'),
        ),
      );
      return;
    }
    final next = active.first;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.notifications_active_rounded,
            size: 32, color: ctx.tone),
        title: const Text('Simulasi Reminder Belajar'),
        content: Text(
          'Waktunya belajar "${next.title}" (${next.materialTitle}) '
          'pada ${Helpers.formatDate(next.date)} pukul ${next.formattedTime} '
          'selama ${Helpers.formatMinutes(next.durationMinutes)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pushNamed(
                AppRoutes.materialDetail,
                arguments: next.materialId,
              );
            },
            child: const Text('Buka Materi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dense = widget.info.isDense;
    final isMobile = widget.info.size == ScreenSize.mobile;

    return ListenableBuilder(
      listenable: Listenable.merge([authProvider, scheduleService]),
      builder: (context, _) {
        final userId = authProvider.currentUser?.id ?? '';
        final scheduledDays = scheduleService.scheduledDaysInMonth(
          userId,
          _focusedMonth.year,
          _focusedMonth.month,
        );
        final dayItems = scheduleService.schedulesOnDay(userId, _selectedDate);
        final upcoming = scheduleService.upcomingFor(userId);
        final target = scheduleService.targetFor(userId);
        final todayDoneMinutes = scheduleService.scheduledMinutesToday(userId);
        final weekDoneSessions =
            scheduleService.completedSessionsThisWeek(userId);
        final reminderCount = scheduleService.activeReminderCount(userId);

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddScheduleDialog(userId),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Jadwal Baru'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pagePadding(widget.info.size, dense: dense),
                AppSpacing.pagePadding(widget.info.size, dense: dense),
                AppSpacing.pagePadding(widget.info.size, dense: dense),
                88,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: AppSpacing.maxContent),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final split = box.maxWidth >= Breakpoints.splitInner;

                      final leftColumn = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          StudyCalendarWidget(
                            focusedMonth: _focusedMonth,
                            selectedDate: _selectedDate,
                            scheduledDays: scheduledDays,
                            onSelectDate: (d) =>
                                setState(() => _selectedDate = d),
                            onChangeMonth: (m) =>
                                setState(() => _focusedMonth = m),
                          ),
                          const SizedBox(height: AppSpacing.gap),
                          _TargetCard(
                            target: target,
                            todayMinutes: todayDoneMinutes,
                            weekSessions: weekDoneSessions,
                            reminderCount: reminderCount,
                            onEditTarget: () =>
                                _openTargetDialog(userId, target),
                            onPreviewReminder: () =>
                                _triggerSimulatedReminder(upcoming),
                          ),
                        ],
                      );

                      final rightColumn = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SectionCard(
                            title:
                                'Jadwal · ${Helpers.formatDate(_selectedDate)}',
                            trailing: TextButton.icon(
                              onPressed: () => _openAddScheduleDialog(userId),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Tambah'),
                            ),
                            child: dayItems.isEmpty
                                ? EmptyState(
                                    icon: Icons.event_available_rounded,
                                    mono: '// tidak ada jadwal hari ini',
                                    text:
                                        'Tambahkan sesi belajar untuk tanggal ${Helpers.formatDate(_selectedDate)}.',
                                    action: CustomButton(
                                      label: 'Buat Jadwal',
                                      icon: Icons.add_rounded,
                                      expand: false,
                                      onPressed: () =>
                                          _openAddScheduleDialog(userId),
                                    ),
                                  )
                                : Column(
                                    children: [
                                      for (final s in dayItems)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 10),
                                          child: ScheduleCard(
                                            schedule: s,
                                            onToggleDone: () {
                                              scheduleService.toggleCompleted(
                                                  userId, s.id);
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  behavior:
                                                      SnackBarBehavior.floating,
                                                  content: Text(
                                                    s.completed
                                                        ? 'Sesi ditandai belum selesai.'
                                                        : 'Mantap! Sesi "${s.title}" selesai.',
                                                  ),
                                                ),
                                              );
                                            },
                                            onToggleReminder: () {
                                              scheduleService.toggleReminder(
                                                  userId, s.id);
                                            },
                                            onDelete: () =>
                                                _confirmDelete(userId, s),
                                            onOpenMaterial: () {
                                              Navigator.of(context).pushNamed(
                                                AppRoutes.materialDetail,
                                                arguments: s.materialId,
                                              );
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                          const SizedBox(height: AppSpacing.gap),
                          SectionCard(
                            title: 'Semua Jadwal Mendatang',
                            child: upcoming.isEmpty
                                ? const EmptyState(
                                    icon: Icons.calendar_month_rounded,
                                    mono: '// semua jadwal tuntas',
                                    text:
                                        'Tidak ada sesi belajar mendatang yang tertunda.',
                                  )
                                : Column(
                                    children: [
                                      for (final s in upcoming.take(5))
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 10),
                                          child: ScheduleCard(
                                            schedule: s,
                                            onToggleDone: () => scheduleService
                                                .toggleCompleted(userId, s.id),
                                            onToggleReminder: () =>
                                                scheduleService.toggleReminder(
                                                    userId, s.id),
                                            onDelete: () =>
                                                _confirmDelete(userId, s),
                                            onOpenMaterial: () {
                                              Navigator.of(context).pushNamed(
                                                AppRoutes.materialDetail,
                                                arguments: s.materialId,
                                              );
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                        ],
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jadwal Belajar',
                            style: AppTextStyles.pageTitle(
                              context,
                              compact: isMobile || dense,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Atur kalender belajar, target harian/mingguan, dan reminder lokal.',
                            style: AppTextStyles.body(context),
                          ),
                          SizedBox(height: AppSpacing.headerGap(dense)),
                          if (split)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 5, child: leftColumn),
                                const SizedBox(width: AppSpacing.gap),
                                Expanded(flex: 6, child: rightColumn),
                              ],
                            )
                          else ...[
                            leftColumn,
                            const SizedBox(height: AppSpacing.gap),
                            rightColumn,
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({
    required this.target,
    required this.todayMinutes,
    required this.weekSessions,
    required this.reminderCount,
    required this.onEditTarget,
    required this.onPreviewReminder,
  });

  final StudyTarget target;
  final int todayMinutes;
  final int weekSessions;
  final int reminderCount;
  final VoidCallback onEditTarget;
  final VoidCallback onPreviewReminder;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final dailyRatio = target.dailyMinutesGoal == 0
        ? 0.0
        : (todayMinutes / target.dailyMinutesGoal).clamp(0.0, 1.0);
    final weeklyRatio = target.weeklySessionsGoal == 0
        ? 0.0
        : (weekSessions / target.weeklySessionsGoal).clamp(0.0, 1.0);

    return SectionCard(
      title: 'Target Belajar & Reminder',
      trailing: TextButton(
        onPressed: onEditTarget,
        child: const Text('Ubah target'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Target hari ini', style: AppTextStyles.caption(context)),
              Text(
                '$todayMinutes / ${target.dailyMinutesGoal} mnt',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: dailyRatio,
              minHeight: 8,
              backgroundColor: c.badgeBg,
              color: context.cs.primary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sesi minggu ini', style: AppTextStyles.caption(context)),
              Text(
                '$weekSessions / ${target.weeklySessionsGoal} sesi',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: weeklyRatio,
              minHeight: 8,
              backgroundColor: c.badgeBg,
              color: c.accent,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.emptyBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
              border: Border.all(color: c.cardBorder),
            ),
            child: Row(
              children: [
                Badge(
                  label: Text('$reminderCount'),
                  isLabelVisible: reminderCount > 0,
                  child: Icon(Icons.notifications_active_rounded,
                      color: context.tone),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '$reminderCount reminder belajar aktif (simulasi lokal).',
                    style: AppTextStyles.caption(context),
                  ),
                ),
                TextButton(
                  onPressed: onPreviewReminder,
                  child: const Text('Uji'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
