// =====================================================================
// edit_profile_page.dart — ubah nama, bio, avatar, dan level belajar
// - Form + validasi, tombol Simpan dengan state loading
// - Penjaga perubahan belum disimpan (PopScope + dialog konfirmasi)
// - Menutup dengan pop(true) agar halaman Profil bisa menampilkan SnackBar
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../shared/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/services/auth_service.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final UserModel _user = authProvider.currentUser!;
  late final TextEditingController _name = TextEditingController(text: _user.name);
  late final TextEditingController _bio = TextEditingController(text: _user.bio);
  late final TextEditingController _email = TextEditingController(text: _user.email);
  late LearningLevel _level = _user.level;
  late String _avatar = _user.avatarEmoji;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _email.dispose();
    super.dispose();
  }

  /// Ada perubahan yang belum disimpan?
  bool get _dirty =>
      _name.text.trim() != _user.name ||
      _bio.text.trim() != _user.bio ||
      _level != _user.level ||
      _avatar != _user.avatarEmoji;

  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: const Text('Perubahan yang belum disimpan akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Lanjut edit'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Buang'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    try {
      await authProvider.updateProfile(
        _user.copyWith(
          name: _name.text.trim(),
          bio: _bio.text.trim(),
          level: _level,
          avatarEmoji: _avatar,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cc;

    return PopScope(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && context.mounted) Navigator.of(context).pop(false);
      },
      child: Scaffold(
        appBar: const CustomAppBar(title: Text('Edit profil')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: _formKey,
                  // setiap input berubah -> hitung ulang _dirty
                  onChanged: () => setState(() {}),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Avatar', style: AppTextStyles.sectionTitle(context)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final emoji in AppConstants.avatarOptions)
                            _AvatarChoice(
                              emoji: emoji,
                              selected: emoji == _avatar,
                              onTap: () => setState(() => _avatar = emoji),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      CustomTextField(
                        label: 'Nama',
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Icons.person_outline_rounded,
                        validator: Validators.displayName,
                      ),
                      const SizedBox(height: 16),

                      // Email dikunci: dipakai sebagai kunci login.
                      CustomTextField(
                        label: 'Email',
                        controller: _email,
                        enabled: false,
                        prefixIcon: Icons.alternate_email_rounded,
                        helperText: 'Email tidak bisa diubah',
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        label: 'Bio',
                        controller: _bio,
                        maxLines: 3,
                        maxLength: AppConstants.bioMaxLength,
                        prefixIcon: Icons.notes_rounded,
                      ),
                      const SizedBox(height: 8),

                      Text('Level belajar',
                          style: AppTextStyles.sectionTitle(context)),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<LearningLevel>(
                          showSelectedIcon: false,
                          segments: [
                            for (final l in LearningLevel.values)
                              ButtonSegment<LearningLevel>(
                                value: l,
                                label: Text(l.label),
                              ),
                          ],
                          selected: {_level},
                          onSelectionChanged: (s) =>
                              setState(() => _level = s.first),
                        ),
                      ),
                      const SizedBox(height: 28),

                      CustomButton(
                        label: 'Simpan perubahan',
                        icon: Icons.check_rounded,
                        loading: _saving,
                        // nonaktif sampai ada perubahan
                        onPressed: _dirty ? _save : null,
                      ),
                      const SizedBox(height: 10),
                      CustomButton(
                        label: 'Batal',
                        outlined: true,
                        onPressed:
                            _saving ? null : () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _dirty
                            ? 'Ada perubahan yang belum disimpan.'
                            : 'Belum ada perubahan.',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pilihan avatar berbentuk lingkaran (area sentuh 56 dp).
class _AvatarChoice extends StatelessWidget {
  const _AvatarChoice({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Avatar $emoji',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.badgeBg,
            border: Border.all(
              color: selected ? c.accent : Colors.transparent,
              width: 3,
            ),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 28)),
        ),
      ),
    );
  }
}
