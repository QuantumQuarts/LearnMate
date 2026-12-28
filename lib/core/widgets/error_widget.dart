// =====================================================================
// error_widget.dart — tampilan error + tombol coba lagi
// (dinamai AppErrorWidget agar tidak bentrok dengan ErrorWidget milik Flutter)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import 'custom_button.dart';

class AppErrorWidget extends StatelessWidget {
  const AppErrorWidget({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Coba lagi',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 40, color: context.cs.error),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.body(context),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                CustomButton(
                  label: retryLabel,
                  icon: Icons.refresh_rounded,
                  expand: false,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
