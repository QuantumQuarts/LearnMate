// =====================================================================
// materials_page.dart — daftar materi + kategori + filter status
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/auto_grid.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../profile/services/profile_service.dart';
import '../models/material_model.dart';
import '../services/material_service.dart';
import '../widgets/category_filter.dart';
import '../widgets/material_card.dart';

enum _StatusFilter { all, notStarted, inProgress, completed }

class MaterialsPage extends StatefulWidget {
  const MaterialsPage({
    super.key,
    required this.info,
    required this.onNavigate,
  });

  final ScreenInfo info;
  final NavigateTo onNavigate;

  @override
  State<MaterialsPage> createState() => _MaterialsPageState();
}

class _MaterialsPageState extends State<MaterialsPage> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  _StatusFilter _statusFilter = _StatusFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(LearningMaterial material) {
    Navigator.of(context).pushNamed(
      AppRoutes.materialDetail,
      arguments: material.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final dense = widget.info.isDense;
    final isMobile = widget.info.size == ScreenSize.mobile;

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          authProvider,
          materialService,
          profileService,
        ]),
        builder: (context, _) {
          final userId = authProvider.currentUser?.id ?? '';
          final all = materialService.materials;

          final notStartedCount =
              materialService.countByStatus(userId, MaterialStatus.notStarted);
          final inProgressCount =
              materialService.countByStatus(userId, MaterialStatus.inProgress);
          final completedCount =
              materialService.countByStatus(userId, MaterialStatus.completed);

          final filtered = all.where((m) {
            if (_selectedCategory != 'Semua' &&
                m.category != _selectedCategory) {
              return false;
            }
            final st = materialService.statusFor(userId, m.id);
            final statusOk = switch (_statusFilter) {
              _StatusFilter.all => true,
              _StatusFilter.notStarted => st == MaterialStatus.notStarted,
              _StatusFilter.inProgress => st == MaterialStatus.inProgress,
              _StatusFilter.completed => st == MaterialStatus.completed,
            };
            if (!statusOk) return false;
            if (_query.isEmpty) return true;
            final q = _query.toLowerCase();
            return m.title.toLowerCase().contains(q) ||
                m.category.toLowerCase().contains(q) ||
                m.summary.toLowerCase().contains(q);
          }).toList();

          return SingleChildScrollView(
            padding: EdgeInsets.all(
              AppSpacing.pagePadding(widget.info.size, dense: dense),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContent),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Materi Pembelajaran',
                      style: AppTextStyles.pageTitle(
                        context,
                        compact: isMobile || dense,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilih materi, pelajari modulnya, lalu lanjutkan ke quiz untuk menguji pemahamanmu.',
                      style: AppTextStyles.body(context),
                    ),
                    SizedBox(height: AppSpacing.headerGap(dense)),

                    // Ringkasan status materi
                    AutoGrid(
                      minItemWidth: 180,
                      children: [
                        StatCard(
                          icon: Icons.radio_button_unchecked_rounded,
                          value: '$notStartedCount',
                          label: 'Belum dimulai',
                          color: c.textSecondary,
                        ),
                        StatCard(
                          icon: Icons.timelapse_rounded,
                          value: '$inProgressCount',
                          label: 'Sedang dipelajari',
                          color: context.cs.secondary,
                        ),
                        StatCard(
                          icon: Icons.check_circle_rounded,
                          value: '$completedCount',
                          label: 'Materi selesai',
                          color: context.cs.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gap),

                    // Pencarian materi
                    TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      style: TextStyle(color: c.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Cari judul atau kategori materi…',
                        hintStyle: TextStyle(color: c.textSecondary),
                        prefixIcon:
                            Icon(Icons.search_rounded, color: c.textSecondary),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Hapus pencarian',
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: Icon(Icons.close_rounded,
                                    color: c.textSecondary),
                              ),
                        filled: true,
                        fillColor: c.cardColor,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusInner),
                          borderSide: BorderSide(color: c.cardBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusInner),
                          borderSide: BorderSide(color: c.cardBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusInner),
                          borderSide: BorderSide(color: c.accent, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Filter kategori
                    CategoryFilter(
                      categories: materialService.categories,
                      selected: _selectedCategory,
                      onSelected: (cat) =>
                          setState(() => _selectedCategory = cat),
                    ),
                    const SizedBox(height: 12),

                    // Filter status materi (SegmentedButton)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<_StatusFilter>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: _StatusFilter.all,
                            label: Text('Semua'),
                          ),
                          ButtonSegment(
                            value: _StatusFilter.notStarted,
                            label: Text('Belum'),
                          ),
                          ButtonSegment(
                            value: _StatusFilter.inProgress,
                            label: Text('Sedang'),
                          ),
                          ButtonSegment(
                            value: _StatusFilter.completed,
                            label: Text('Selesai'),
                          ),
                        ],
                        selected: {_statusFilter},
                        onSelectionChanged: (s) =>
                            setState(() => _statusFilter = s.first),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gap),

                    if (filtered.isEmpty)
                      EmptyState(
                        icon: Icons.menu_book_rounded,
                        mono: '// materi tidak ditemukan',
                        text:
                            'Coba ubah kata kunci pencarian, kategori, atau filter status.',
                        action: OutlinedButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _query = '';
                              _selectedCategory = 'Semua';
                              _statusFilter = _StatusFilter.all;
                            });
                          },
                          child: const Text('Reset filter'),
                        ),
                      )
                    else
                      AutoGrid(
                        minItemWidth: 320,
                        children: [
                          for (final m in filtered)
                            MaterialCard(
                              material: m,
                              status: materialService.statusFor(userId, m.id),
                              progress:
                                  materialService.progressRatioFor(userId, m.id),
                              onTap: () => _openDetail(m),
                            ),
                        ],
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
