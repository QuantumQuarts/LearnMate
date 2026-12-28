// =====================================================================
// loading_widget.dart — indikator memuat di tengah area
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: context.cc.accent),
          if (message != null) ...[
            const SizedBox(height: 14),
            Text(message!, style: AppTextStyles.body(context)),
          ],
        ],
      ),
    );
  }
}
