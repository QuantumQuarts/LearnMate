// =====================================================================
// app_drawer.dart — navigasi samping adaptif
//   mobile  : Drawer (AppDrawer)
//   tablet  : rail ikon (Sidebar compact)
//   desktop : sidebar penuh
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../models/user_model.dart';
import 'logout_dialog.dart';
import 'theme_toggle_button.dart';

/// Satu item menu navigasi.
class NavItem {
  final String label;
  final IconData icon;
  final bool inSidebar;
  const NavItem(this.label, this.icon, {this.inSidebar = true});
}

/// Logo teks "LearnMate".
class BrandText extends StatelessWidget {
  final double size;
  const BrandText({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: c.brandLearn, // "Learn"
        ),
        children: [
          const TextSpan(text: 'Learn'),
          TextSpan(text: 'Mate', style: TextStyle(color: c.brand)), // "Mate"
        ],
      ),
    );
  }
}

/// Pembungkus Sidebar untuk dipakai sebagai Scaffold.drawer.
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.onProfileTap,
    this.profileSelected = false,
    this.dense = false,
  });

  final List<NavItem> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onProfileTap;
  final bool profileSelected;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: context.cc.sidebarBg,
      shape: const RoundedRectangleBorder(),
      child: Sidebar(
        items: items,
        compact: false,
        dense: dense,
        selected: selected,
        profileSelected: profileSelected,
        onSelect: onSelect,
        onProfileTap: onProfileTap,
      ),
    );
  }
}

class Sidebar extends StatelessWidget {
  final List<NavItem> items;
  final bool compact; // true = rail ikon saja
  final bool dense; // mode padat (HP miring)
  final int selected;
  final bool profileSelected;
  final ValueChanged<int> onSelect;
  final VoidCallback onProfileTap;

  const Sidebar({
    super.key,
    required this.items,
    required this.compact,
    required this.selected,
    required this.onSelect,
    required this.onProfileTap,
    this.profileSelected = false,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final muted = c.sidebarText.withAlpha(190);
    final visibleIndexes = [
      for (var i = 0; i < items.length; i++)
        if (items[i].inSidebar) i,
    ];

    return Container(
      color: c.sidebarBg,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: dense ? 12 : 20,
          ),
          child: Column(
            children: [
              // Brand
              Row(
                mainAxisAlignment:
                    compact ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      gradient: LinearGradient(
                        colors: [context.cs.primary, context.cs.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Icon(Icons.terminal_rounded,
                        color: c.activeFg, size: 22),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 10),
                    // FittedBox: logo mengecil, bukan overflow, saat teks
                    // sistem diperbesar.
                    const Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: BrandText(),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: dense ? 12 : 28),

              // Menu
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: visibleIndexes.length,
                  separatorBuilder: (_, _) => SizedBox(height: dense ? 4 : 6),
                  itemBuilder: (_, pos) {
                    final idx = visibleIndexes[pos];
                    return _NavTile(
                      item: items[idx],
                      selected: idx == selected,
                      compact: compact,
                      onTap: () => onSelect(idx),
                    );
                  },
                ),
              ),

              // Pengguna + Tema + Keluar
              _UserChip(
                compact: compact,
                selected: profileSelected,
                onTap: onProfileTap,
              ),
              if (compact) ...[
                ThemeToggleButton(color: muted),
                Tooltip(
                  message: 'Keluar',
                  child: IconButton(
                    onPressed: () => confirmLogout(context),
                    icon: Icon(Icons.logout_rounded, color: muted),
                  ),
                ),
              ] else
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => confirmLogout(context),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Keluar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: muted,
                      side: BorderSide(color: c.sidebarText.withAlpha(50)),
                      padding: EdgeInsets.symmetric(vertical: dense ? 10 : 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Avatar + nama pengguna; tap = buka halaman Profil.
class _UserChip extends StatelessWidget {
  const _UserChip({
    required this.compact,
    required this.selected,
    required this.onTap,
  });

  final bool compact;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authProvider,
      builder: (context, _) {
        final user = authProvider.currentUser;
        if (user == null) return const SizedBox.shrink();

        final c = context.cc;
        final fg = selected ? c.activeFg : c.sidebarText;
        final subFg = selected
            ? c.activeFg.withAlpha(200)
            : c.sidebarText.withAlpha(160);
        final avatar = Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [context.cs.primary, context.cs.secondary],
            ),
          ),
          child: Text(user.avatarEmoji, style: const TextStyle(fontSize: 18)),
        );

        final tile = Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.all(compact ? 4 : 8),
              decoration: BoxDecoration(
                color: selected ? c.activeBg : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: compact
                  ? avatar
                  : Row(
                      children: [
                        avatar,
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: fg,
                                ),
                              ),
                              Text(
                                'Level ${user.level.label}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: subFg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: compact ? Tooltip(message: user.name, child: tile) : tile,
        );
      },
    );
  }
}

class _NavTile extends StatelessWidget {
  final NavItem item;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _NavTile({
    required this.item,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final fg = selected ? c.activeFg : c.sidebarText.withAlpha(190);

    final tile = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          // minHeight (bukan height tetap) -> tile ikut tumbuh kalau teks
          // diperbesar, dan tetap >= 48 dp untuk sentuhan.
          constraints: const BoxConstraints(minHeight: AppSpacing.minTap),
          padding:
              EdgeInsets.symmetric(horizontal: compact ? 0 : 14, vertical: 4),
          decoration: BoxDecoration(
            color: selected ? c.activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment:
                compact ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Icon(item.icon, size: 20, color: fg),
              if (!compact) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return compact ? Tooltip(message: item.label, child: tile) : tile;
  }
}
