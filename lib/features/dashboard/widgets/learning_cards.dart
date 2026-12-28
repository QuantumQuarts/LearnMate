// =====================================================================
// learning_cards.dart — kartu "Sedang dipelajari" & "Progres belajar"
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_card.dart';
import '../../materials/models/material_model.dart';
import '../../materials/widgets/material_status.dart';
import '../../profile/models/activity_model.dart';

class CurrentLearningCard extends StatelessWidget {
  const CurrentLearningCard({
    super.key,
    required this.onStart,
    this.activeMaterial,
    this.progress = 0,
    this.onContinue,
  });

  final VoidCallback onStart;
  final LearningMaterial? activeMaterial;
  final double progress;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final material = activeMaterial;
    if (material == null) {
      return SectionCard(
        title: 'Sedang dipelajari',
        child: EmptyState(
          icon: Icons.terminal_rounded,
          mono: r'$ belum ada materi aktif',
          text: 'Pilih satu materi dan mulai perjalananmu.',
          action: CustomButton(
            label: 'Mulai materi baru',
            icon: Icons.play_arrow_rounded,
            expand: false,
            onPressed: onStart,
          ),
        ),
      );
    }

    final c = context.cc;
    final percent = (progress * 100).round();

    return SectionCard(
      title: 'Sedang dipelajari',
      trailing: const MaterialStatusBadge(
        status: MaterialStatus.inProgress,
        compact: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: context.cs.primary.withAlpha(42),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(material.icon, color: context.tone),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      material.category,
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            material.summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: c.textSecondary),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Progres materi',
                  style: TextStyle(fontSize: 12, color: c.textSecondary)),
              Text('$percent%',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: c.badgeBg,
              color: c.accent,
            ),
          ),
          const SizedBox(height: 14),
          CustomButton(
            label: 'Lanjutkan belajar',
            icon: Icons.play_arrow_rounded,
            expand: false,
            onPressed: onContinue ?? onStart,
          ),
        ],
      ),
    );
  }
}

class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.stats,
    required this.onOpenProgress,
  });

  final PersonalStats stats;
  final VoidCallback onOpenProgress;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final percent = (stats.materialProgress * 100).round();

    return SectionCard(
      title: 'Progres belajar',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Keseluruhan',
                  style: TextStyle(fontSize: 13, color: c.textSecondary)),
              Text('$percent%',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: stats.materialProgress,
              minHeight: 10,
              backgroundColor: c.badgeBg,
              color: c.accent,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: context.cs.secondary.withAlpha(46),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '🔥 ${stats.streakDays} hari streak ngoding',
              style: TextStyle(fontSize: 13, color: c.textPrimary),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Lihat rincian lengkap di halaman ',
                  style: TextStyle(fontSize: 13, color: c.textSecondary)),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onOpenProgress,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    'Progress',
                    style: TextStyle(
                      fontSize: 13,
                      color: context.tone,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              Text('.', style: TextStyle(fontSize: 13, color: c.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
