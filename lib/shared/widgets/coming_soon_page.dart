// =====================================================================
// coming_soon_page.dart — pengisi untuk halaman yang belum dibuat
// (Materi, Progress, Quiz, Jadwal, Diskusi)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import 'empty_state.dart';
import 'section_card.dart';

class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SectionCard(
              title: title,
              child: EmptyState(
                icon: icon,
                mono: '// segera hadir',
                text: 'Halaman $title sedang disiapkan.',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
