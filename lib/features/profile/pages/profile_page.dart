// =====================================================================
// profile_page.dart — Profil & Achievement
//   Profil pengguna · Statistik pribadi · Achievement · Riwayat belajar
// Pola data: FutureBuilder (loading / error / sukses) + ListenableBuilder
// (isi ikut berubah saat riwayat atau profil berubah).
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/auto_grid.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/theme_toggle_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../services/profile_service.dart';
import '../widgets/achievement_badge.dart';
import '../widgets/history_tile.dart';
import '../widgets/personal_statistics.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu.dart';

enum HistoryFilter { all, material, quiz }

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.info, required this.onNavigate});

  final ScreenInfo info;
  final NavigateTo onNavigate;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<ProfileData> _future = _load();
  HistoryFilter _filter = HistoryFilter.all;

  Future<ProfileData> _load() {
    final user = authProvider.currentUser;
    if (user == null) {
      return Future<ProfileData>.error(StateError('Sesi login tidak ditemukan.'));
    }
    return profileService.load(user.id);
  }

  void _retry() => setState(() => _future = _load());

  Future<void> _openEditor() async {
    final saved = await Navigator.of(context).pushNamed(AppRoutes.editProfile);
    if (!mounted) return;
    if (saved == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _addSample(UserModel user) {
    final unlocked = profileService.addSampleActivity(user.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          unlocked.isEmpty
              ? 'Aktivitas contoh ditambahkan.'
              : 'Badge baru: ${unlocked.map((a) => a.title).join(', ')} 🎉',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<ProfileData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingWidget(message: 'Memuat profil…');
          }
          if (snapshot.hasError) {
            return AppErrorWidget(
              message: 'Profil gagal dimuat. Pastikan kamu sudah login.',
              onRetry: _retry,
            );
          }
          return _buildContent(context);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([authProvider, profileService]),
      builder: (context, _) {
        final user = authProvider.currentUser;
        if (user == null) return const SizedBox.shrink(); // sedang logout

        final c = context.cc;
        final data = profileService.snapshotFor(user.id);
        final unlocked = data.achievements.where((a) => a.unlocked).length;
        final dense = widget.info.isDense;

        return SingleChildScrollView(
          padding: EdgeInsets.all(
            AppSpacing.pagePadding(widget.info.size, dense: dense),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpacing.maxContent),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Profil & Achievement',
                              style: AppTextStyles.pageTitle(
                                context,
                                compact: widget.info.size == ScreenSize.mobile ||
                                    dense,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Aktivitas, badge, dan statistik belajarmu.',
                              style: AppTextStyles.body(context),
                            ),
                          ],
                        ),
                      ),
                      if (widget.info.size == ScreenSize.desktop)
                        Container(
                          decoration: BoxDecoration(
                            color: c.cardColor,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusInner),
                            border: Border.all(color: c.cardBorder),
                          ),
                          child: ThemeToggleButton(color: c.textPrimary),
                        ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.headerGap(dense)),

                  ProfileHeader(
                    user: user,
                    stats: data.stats,
                    onEdit: _openEditor,
                  ),
                  const SizedBox(height: AppSpacing.gap),

                  PersonalStatistics(
                    stats: data.stats,
                    unlockedBadges: unlocked,
                    totalBadges: data.achievements.length,
                  ),
                  const SizedBox(height: AppSpacing.gap),

                  SectionCard(
                    title: 'Achievement',
                    trailing: _CountPill(text: '$unlocked/${data.achievements.length}'),
                    // 8 badge: habis dibagi 1, 2, 4 kolom
                    child: AutoGrid(
                      minItemWidth: 200,
                      spacing: 12,
                      children: [
                        for (final a in data.achievements)
                          AchievementBadge(
                            achievement: a,
                            onTap: () => showAchievementDetail(context, a),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gap),

                  _historySection(context, user, data),
                  const SizedBox(height: AppSpacing.gap),

                  const ProfileMenu(),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _filterLabel(HistoryFilter f) => switch (f) {
        HistoryFilter.all => 'Semua',
        HistoryFilter.material => 'Materi',
        HistoryFilter.quiz => 'Kuis',
      };

  Widget _historySection(BuildContext context, UserModel user, ProfileData data) {
    final c = context.cc;

    final items = data.history.where((h) {
      return switch (_filter) {
        HistoryFilter.all => true,
        HistoryFilter.material => !h.isQuiz,
        HistoryFilter.quiz => h.isQuiz,
      };
    }).toList();

    const maxShown = 8;

    return SectionCard(
      title: 'Riwayat belajar',
      trailing: TextButton.icon(
        onPressed: () => _addSample(user),
        icon: const Icon(Icons.add_rounded, size: 18),
        label: const Text('Tambah contoh'),
        style: TextButton.styleFrom(foregroundColor: context.tone),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pilihan filter (kontrol seleksi)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in HistoryFilter.values)
                ChoiceChip(
                  label: Text(_filterLabel(f)),
                  selected: _filter == f,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _filter = f),
                  backgroundColor: c.cardColor,
                  selectedColor: c.accent,
                  side: BorderSide(color: c.cardBorder),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        _filter == f ? FontWeight.w700 : FontWeight.w500,
                    color: _filter == f ? c.onAccent : c.textPrimary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            EmptyState(
              icon: Icons.history_rounded,
              mono: '// belum ada riwayat',
              text: data.history.isEmpty
                  ? 'Selesaikan materi atau kuis, atau tekan "Tambah contoh" untuk mencoba.'
                  : 'Tidak ada aktivitas untuk filter ini.',
            )
          else ...[
            for (final item in items.take(maxShown))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LearningHistoryTile(item: item),
              ),
            if (items.length > maxShown)
              Text(
                '+${items.length - maxShown} aktivitas lainnya',
                style: AppTextStyles.caption(context),
              ),
          ],
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.badgeBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: c.textPrimary,
        ),
      ),
    );
  }
}
