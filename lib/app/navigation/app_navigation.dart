// =====================================================================
// app_navigation.dart — daftar menu + AppShell (kerangka adaptif)
//   mobile  : AppBar + Drawer + bottom navigation
//   tablet  : rail ikon
//   desktop : sidebar penuh
// Berpindah menu hanya mengganti isi halaman (state di AppShell),
// sidebar tidak dibangun ulang.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/custom_app_bar.dart';
import '../../features/community/pages/discussion_page.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/materials/pages/materials_page.dart';
import '../../features/profile/pages/profile_page.dart';
import '../../features/progress/pages/progress_page.dart';
import '../../features/quiz/pages/quiz_page.dart';
import '../../features/schedule/pages/schedule_page.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/bottom_navigation.dart';
import '../../shared/widgets/logout_dialog.dart';
import '../../shared/widgets/theme_toggle_button.dart';
import '../routes/app_routes.dart';

/// Satu tujuan navigasi: label, ikon, route, dan pembuat halamannya.
class AppDestination {
  const AppDestination({
    required this.label,
    required this.icon,
    required this.route,
    required this.builder,
    this.inBottomBar = false,
    this.inSidebar = true,
  });

  final String label;
  final IconData icon;
  final String route;

  /// Tampil di bottom navigation (mobile). Sisanya hanya di Drawer.
  final bool inBottomBar;

  /// Tampil di daftar menu sidebar/drawer atas.
  final bool inSidebar;

  final Widget Function(ScreenInfo info, NavigateTo navigateTo) builder;
}

class AppNavigation {
  static final List<AppDestination> destinations = [
    AppDestination(
      label: 'Dashboard',
      icon: Icons.dashboard_rounded,
      route: AppRoutes.dashboard,
      inBottomBar: true,
      builder: (info, go) => DashboardPage(info: info, onNavigate: go),
    ),
    AppDestination(
      label: 'Materi',
      icon: Icons.menu_book_rounded,
      route: AppRoutes.materials,
      inBottomBar: true,
      builder: (info, go) => MaterialsPage(info: info, onNavigate: go),
    ),
    AppDestination(
      label: 'Progress',
      icon: Icons.insights_rounded,
      route: AppRoutes.progress,
      inBottomBar: true,
      builder: (info, go) => ProgressPage(info: info, onNavigate: go),
    ),
    AppDestination(
      label: 'Quiz',
      icon: Icons.quiz_rounded,
      route: AppRoutes.quiz,
      inBottomBar: true,
      builder: (info, go) => QuizPage(info: info, onNavigate: go),
    ),
    AppDestination(
      label: 'Jadwal',
      icon: Icons.calendar_month_rounded,
      route: AppRoutes.schedule,
      builder: (info, go) => SchedulePage(info: info, onNavigate: go),
    ),
    AppDestination(
      label: 'Diskusi',
      icon: Icons.forum_rounded,
      route: AppRoutes.community,
      builder: (info, go) => DiscussionPage(info: info, onNavigate: go),
    ),
    AppDestination(
      label: 'Profil',
      icon: Icons.person_rounded,
      route: AppRoutes.profile,
      inBottomBar: true,
      inSidebar: false,
      builder: (info, go) => ProfilePage(info: info, onNavigate: go),
    ),
  ];

  static bool isShellRoute(String? name) =>
      destinations.any((d) => d.route == name);

  /// Indeks tujuan untuk sebuah route; 0 (Dashboard) kalau tidak ditemukan.
  static int indexOfRoute(String? route) {
    final i = destinations.indexWhere((d) => d.route == route);
    return i < 0 ? 0 : i;
  }

  static List<NavItem> get navItems => [
        for (final d in destinations)
          NavItem(d.label, d.icon, inSidebar: d.inSidebar),
      ];

  /// Indeks tujuan yang tampil di bottom navigation.
  static List<int> get bottomIndexes => [
        for (var i = 0; i < destinations.length; i++)
          if (destinations[i].inBottomBar) i,
      ];
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialRoute = AppRoutes.dashboard});

  final String initialRoute;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late int _selected = AppNavigation.indexOfRoute(widget.initialRoute);
  bool _drawerOpen = false;

  void _select(int index) {
    if (index == _selected) return;
    setState(() => _selected = index);
  }

  void _goTo(String route) => _select(AppNavigation.indexOfRoute(route));

  void _selectFromDrawer(int index) {
    _scaffoldKey.currentState?.closeDrawer();
    _select(index);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final window = MediaQuery.sizeOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

    final destinations = AppNavigation.destinations;
    final items = AppNavigation.navItems;
    final bottomIdx = AppNavigation.bottomIndexes;
    final profileIndex = AppNavigation.indexOfRoute(AppRoutes.profile);

    return OrientationBuilder(
      builder: (context, orientation) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final info = ScreenInfo(
              width: constraints.maxWidth,
              window: window,
              orientation: orientation,
            );
            final size = info.size;
            final isMobile = size == ScreenSize.mobile;
            final isTablet = size == ScreenSize.tablet;

            final bottomSelected = bottomIdx.indexOf(_selected);

            // Tombol Back: dari halaman mana pun kembali dulu ke Dashboard
            // (drawer yang terbuka tetap menutup seperti biasa).
            return PopScope(
              canPop: _selected == 0 || _drawerOpen,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) _select(0);
              },
              child: Scaffold(
                key: _scaffoldKey,
                onDrawerChanged: (open) => setState(() => _drawerOpen = open),
                appBar: isMobile
                    ? CustomAppBar(
                        compact: info.isDense,
                        title: const BrandText(size: 20),
                        actions: [
                          ThemeToggleButton(color: c.sidebarText),
                          IconButton(
                            tooltip: 'Keluar',
                            onPressed: () => confirmLogout(context),
                            icon: Icon(
                              Icons.logout_rounded,
                              color: c.sidebarText,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                      )
                    : null,
                drawer: (isMobile && info.isDense)
                    ? AppDrawer(
                        items: items,
                        selected: _selected,
                        dense: info.isDense,
                        profileSelected: _selected == profileIndex,
                        onSelect: _selectFromDrawer,
                        onProfileTap: () => _selectFromDrawer(profileIndex),
                      )
                    : null,
                // HP miring (mode padat): ruang vertikal sempit, bar bawah
                // disembunyikan; menu tetap ada di Drawer.
                bottomNavigationBar: (isMobile && !info.isDense)
                    ? AppBottomNavigation(
                        items: [for (final i in bottomIdx) items[i]],
                        selectedIndex:
                            bottomSelected < 0 ? null : bottomSelected,
                        onSelect: (i) => _select(bottomIdx[i]),
                      )
                    : null,
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    Row(
                      children: [
                        if (!isMobile)
                          SizedBox(
                            width: isTablet
                                ? AppSpacing.sidebarRail
                                : AppSpacing.sidebarFull,
                            child: Sidebar(
                              items: items,
                              compact: isTablet,
                              dense: info.isDense,
                              selected: _selected,
                              profileSelected: _selected == profileIndex,
                              onSelect: _select,
                              onProfileTap: () => _select(profileIndex),
                            ),
                          ),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            layoutBuilder: (current, previous) => Stack(
                              fit: StackFit.expand,
                              children: [...previous, ?current],
                            ),
                            child: KeyedSubtree(
                              key: ValueKey(_selected),
                              child: destinations[_selected]
                                  .builder(info, _goTo),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Chip debug (aktif kalau kShowScreenInfo = true)
                    if (kShowScreenInfo)
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black87, // khusus debug
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${info.width.round()} px · ${size.name} · '
                              '${orientation.name} · h=${window.height.round()} · '
                              'teks x${textScale.toStringAsFixed(2)}'
                              '${info.isDense ? ' · padat' : ''}',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
