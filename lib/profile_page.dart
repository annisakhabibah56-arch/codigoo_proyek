import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'app_state.dart';
import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Profile get p => app.profile!;
  bool get _isAdmin => p.role == 'admin' || app.isAdmin;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, lang, __) {
        final isEn = lang == 'en';
        final sub = _isAdmin
            ? (isEn
                ? 'Your system administrator profile for Codigoo.'
                : 'Profil administrator sistem Codigoo Anda.')
            : p.isTeacher
                ? (isEn
                    ? 'Your teacher profile for the Software Engineering (RPL) program.'
                    : 'Profil guru Anda untuk program Rekayasa Perangkat Lunak (RPL).')
                : (isEn
                    ? 'Your student profile for the Software Engineering (RPL) program.'
                    : 'Profil siswa Anda untuk program Rekayasa Perangkat Lunak (RPL).');

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            tr('My Profile'),
            subtitle: sub,
          ),
          _header(isEn),
          const SizedBox(height: 16),
          if (_isAdmin) ...[
            _adminStats(isEn),
            const SizedBox(height: 16),
          ] else if (!p.isTeacher) ...[
            _studentStats(),
            const SizedBox(height: 16),
          ],
          CCard(
            child: Column(children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dark mode', style: TextStyle(fontWeight: FontWeight.w800)),
                secondary: const Icon(Icons.dark_mode_rounded),
                value: app.dark,
                onChanged: app.toggleDark,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.translate_rounded),
                title: const Text('Language', style: TextStyle(fontWeight: FontWeight.w800)),
                trailing: const LangSwitch(),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout_rounded, color: kRed),
                title: const Text('Log out', style: TextStyle(fontWeight: FontWeight.w800, color: kRed)),
                onTap: app.logout,
              ),
            ]),
          ),
        ]);
      },
    );
  }

  Widget _header(bool isEn) {
    final roleTitle = _isAdmin
        ? (isEn ? 'Administrator • System Control Center' : 'Administrator • Pusat Kendali Sistem')
        : p.isTeacher
            ? (isEn ? 'Teacher • Software Engineering (RPL)' : 'Guru • Rekayasa Perangkat Lunak (RPL)')
            : (isEn ? 'Student • Software Engineering (RPL)' : 'Siswa • Rekayasa Perangkat Lunak (RPL)');

    final subtitle = _isAdmin
        ? [if (p.email.isNotEmpty) p.email, if (p.school.isNotEmpty) p.school else 'Codigoo System'].join(' • ')
        : p.isTeacher
            ? [if (p.subjects.isNotEmpty) p.subjects, if (p.school.isNotEmpty) p.school].join(' • ')
            : [if (p.className.isNotEmpty) p.className, if (p.school.isNotEmpty) p.school].join(' • ');

    final gradColors = _isAdmin
        ? const [Color(0xFF312E81), Color(0xFF1E1B4B)]
        : p.isTeacher
            ? const [Color(0xFF17428F), Color(0xFF0B2766)]
            : const [kBlue, kBlue2];

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(colors: gradColors),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: Colors.white,
          child: _isAdmin
              ? const Icon(Icons.admin_panel_settings_rounded, size: 36, color: Color(0xFF312E81))
              : Text(
                  p.fullName.isEmpty ? '?' : p.fullName[0].toUpperCase(),
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: kBlue),
                ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              p.fullName.isEmpty ? 'Unnamed' : p.fullName,
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 2),
            Text(
              roleTitle,
              style: const TextStyle(color: Color(0xFFCFE3FF), fontWeight: FontWeight.w700),
            ),
            if (subtitle.isNotEmpty)
              Text(subtitle, style: const TextStyle(color: Color(0xFFCFE3FF), fontSize: 12)),
          ]),
        ),
      ]),
    );
  }

  Widget _adminStats(bool isEn) {
    final totalStudents = app.allUsers.where((u) => u.role == 'student').length;
    final totalTeachers = app.allUsers.where((u) => u.role == 'teacher').length;
    final totalAdmins = app.allUsers.where((u) => u.role == 'admin').length;
    final modCount = app.modules.isEmpty ? 5 : app.modules.length;
    return RGrid(cols: 4, children: [
      StatTile(isEn ? 'Managed Students' : 'Siswa Terkelola', '$totalStudents', Icons.groups_rounded, kBlue),
      StatTile(isEn ? 'Managed Teachers' : 'Guru Terkelola', '$totalTeachers', Icons.school_rounded, kGreen),
      StatTile(isEn ? 'System Admins' : 'Admin Sistem', '$totalAdmins', Icons.admin_panel_settings_rounded, const Color(0xFF8B5CF6)),
      StatTile(isEn ? 'Active Modules' : 'Modul Aktif', '$modCount', Icons.menu_book_rounded, kOrange),
    ]);
  }

  Widget _studentStats() {
    final pre = app.preScore;
    final post = app.latestPostScore;
    final streak = app.userStreak;
    final bestStreak = app.bestStreak;
    return RGrid(cols: 4, children: [
      StatTile(tr('Streak'), tr('$streak days'), Icons.local_fire_department_rounded, kOrange),
      StatTile(tr('BP'), '${app.jar}/${AppState.maxJarBp}', Icons.science_rounded, kBlue),
      StatTile(tr('Stars'), '${app.stars}', Icons.star_rounded, const Color(0xFFF5B301)),
      StatTile(tr('Modules'), '${app.doneCount}/${app.modules.length}', Icons.library_books_rounded, kGreen),
      StatTile(tr('Pre Test'), pre == null ? '-' : '$pre', Icons.sports_esports_rounded, const Color(0xFF8B5CF6)),
      StatTile(tr('Post Test'), post == null ? '-' : '$post', Icons.fact_check_rounded, const Color(0xFF14B8A6)),
      StatTile(tr('Best streak'), tr('$bestStreak days'), Icons.emoji_events_rounded, const Color(0xFFFF8A3D)),
    ]);
  }
}