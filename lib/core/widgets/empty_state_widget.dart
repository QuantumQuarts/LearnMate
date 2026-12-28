// =====================================================================
// empty_state_widget.dart — alias EmptyStateWidget ke EmptyState
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/empty_state.dart';

export '../../shared/widgets/empty_state.dart';

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: icon,
      mono: title,
      text: message,
      action: action,
    );
  }
}
