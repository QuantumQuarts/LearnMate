// =====================================================================
// greeting_card.dart — header sapaan pengguna di Dashboard
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/theme_toggle_button.dart';

class GreetingCard extends StatelessWidget {
  const GreetingCard({
    super.key,
    required this.user,
    required this.info,
  });

  final UserModel? user;
  final ScreenInfo info;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final size = info.size;
    final isMobile = size == ScreenSize.mobile;
    final dense = info.isDense;

    final greeting = user == null
        ? 'Siap ngoding hari ini? 👋'
        : 'Siap ngoding, ${Helpers.firstName(user!.name)}? 👋';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: AppTextStyles.pageTitle(
                  context,
                  compact: isMobile || dense,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ringkasan perjalanan belajar kamu di LearnMate.',
                style: AppTextStyles.body(context),
              ),
            ],
          ),
        ),
        if (size == ScreenSize.desktop)
          Container(
            decoration: BoxDecoration(
              color: c.cardColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
              border: Border.all(color: c.cardBorder),
            ),
            child: ThemeToggleButton(color: c.textPrimary),
          ),
      ],
    );
  }
}
