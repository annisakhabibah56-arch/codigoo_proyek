import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'admin_pages.dart';
import 'ai_page.dart';
import 'app_state.dart';
import 'bp_page.dart';
import 'data.dart';
import 'guru_pages.dart';
import 'lab3d.dart';
import 'pages.dart';
import 'profile_page.dart';
import 'tests_pages.dart';
import 'theme.dart';
import 'widgets.dart';

class NavItem {
  final String key, label;
  final IconData icon;
  const NavItem(this.key, this.label, this.icon);
}

const List<NavItem> studentNav = [
  NavItem('home', 'Home', Icons.home_rounded),
  NavItem('pretest', 'Pre Test', Icons.sports_esports_rounded),
  NavItem('materials', 'Materials', Icons.library_books_rounded),
  NavItem('posttest', 'Post Test', Icons.fact_check_rounded),
  NavItem('bp', 'BP Jar', Icons.science_rounded),
  NavItem('ai', 'AI Assistant', Icons.smart_toy_rounded),
  NavItem('lab3d', '3D Lab', Icons.view_in_ar_rounded),
  NavItem('profile', 'Profile', Icons.person_rounded),
];

const List<NavItem> teacherNav = [
  NavItem('home', 'Home', Icons.home_rounded),
  NavItem('reports', 'Reports', Icons.bar_chart_rounded),
  NavItem('materials', 'Materials', Icons.library_books_rounded),
  NavItem('tests', 'Pre / Post Tests', Icons.quiz_rounded),
  NavItem('profile', 'Profile', Icons.person_rounded),
];

const List<NavItem> adminNav = [
  NavItem('home', 'Dashboard', Icons.dashboard_rounded),
  NavItem('users', 'User Management', Icons.admin_panel_settings_rounded),
  NavItem('reports', 'Rekap Laporan', Icons.bar_chart_rounded),
  NavItem('materials', 'Materi Modul', Icons.library_books_rounded),
  NavItem('tests', 'Bank Soal', Icons.quiz_rounded),
  NavItem('system_logs', 'System Logs', Icons.list_alt_rounded),
  NavItem('profile', 'Profile', Icons.person_rounded),
];

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});
  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  final GlobalKey<ScaffoldState> _scaffold = GlobalKey<ScaffoldState>();
  String page = 'home';
  String? arg;

  bool get _teacher => app.isTeacher;
  bool get _admin => app.isAdmin;

  List<NavItem> get _currentNavItems {
    if (_admin) return adminNav;
    if (_teacher) return teacherNav;
    return studentNav;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (app.streakPending && mounted) {
        app.streakPending = false;
        showDialog<void>(context: context, builder: (_) => const StreakDialog());
      }
    });
  }

  void go(String p, [String? a]) {
    setState(() {
      page = p;
      arg = a;
    });
    if (_scaffold.currentState?.isDrawerOpen ?? false) Navigator.of(context).pop();
  }

  void _search(String q) {
    final v = q.toLowerCase().trim();
    if (v.isEmpty) return;
    final items = _currentNavItems;
    for (final n in items) {
      if (n.label.toLowerCase().contains(v) || n.key.contains(v)) {
        go(n.key);
        return;
      }
    }
    final m = app.modules.firstWhereOrNull(
        (x) => x.title.toLowerCase().contains(v) || x.topics.toLowerCase().contains(v));
    if (m != null) {
      go('materials', m.id);
      return;
    }
    showToast(context, 'Nothing found for "$q"');
  }

  Widget _adminBody() {
    switch (page) {
      case 'users':
        return const AdminUsersPage();
      case 'reports':
        return const AdminReportsPage();
      case 'materials':
        return GuruMaterialsPage(go: go, readOnly: true);
      case 'tests':
        return GuruTestsPage(go: go, readOnly: true);
      case 'system_logs':
        return const AdminLogsPage();
      case 'profile':
        return const ProfilePage();
      default:
        return AdminHome(go: go);
    }
  }

  Widget _body() {
    if (_admin) {
      return _adminBody();
    }
    if (_teacher) {
      switch (page) {
        case 'reports':
          return const ReportsPage();
        case 'materials':
          return GuruMaterialsPage(go: go);
        case 'tests':
          return GuruTestsPage(go: go);
        case 'profile':
          return const ProfilePage();
        default:
          return TeacherHome(go: go);
      }
    }
    switch (page) {
      case 'pretest':
        return PreTestPage(go: go);
      case 'materials':
        return MaterialsPage(arg: arg, go: go);
      case 'posttest':
        return PostTestPage(arg: arg, go: go);
      case 'bp':
        return BpPage(go: go);
      case 'ai':
        return const AiPage();
      case 'lab3d':
        return const Lab3DPage();
      case 'profile':
        return const ProfilePage();
      default:
        return StudentHome(go: go);
    }
  }

  Widget _sidebar() {
    final items = _currentNavItems;
    return Container(
      width: 245,
      color: surfaceC(context),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const CodigooLogo(size: 36, tagline: false),
        const SizedBox(height: 22),
        Expanded(
          child: ListView(children: [
            for (final n in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Material(
                  color: n.key == page ? kBlue : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => go(n.key),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      child: Row(children: [
                        Icon(n.icon, size: 20, color: n.key == page ? Colors.white : kBlue),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            n.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: n.key == page ? Colors.white : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        Row(children: [
          const DinoIcon(size: 36),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _admin ? 'Admin Panel\nControl Center' : (_teacher ? 'Great Teachers,\nGreat Students!' : 'Keep Going!'),
              style: const TextStyle(color: kBlue, fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _chip(IconData i, Color c, String t, {VoidCallback? onTap}) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: c.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(99)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, size: 16, color: c),
            const SizedBox(width: 4),
            Text(t, style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 12)),
          ]),
        ),
      );

  Widget _topbar(bool wide) {
    final p = app.profile!;
    final streakCount = app.userStreak;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(children: [
        if (!wide)
          IconButton(icon: const Icon(Icons.menu_rounded), onPressed: () => _scaffold.currentState?.openDrawer()),
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                height: 44,
                child: TextField(
                  onSubmitted: _search,
                  decoration: InputDecoration(
                    hintText: tr('Search modules or menus...'),
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    fillColor: surfaceC(context),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        if (!_teacher && !_admin && wide) ...[
          if (app.hintTokens > 0)
            _chip(Icons.lightbulb_rounded, kOrange, '${app.hintTokens} Hint'),
          _chip(
            Icons.local_fire_department_rounded,
            kOrange,
            '$streakCount',
            onTap: () => showDialog<void>(context: context, builder: (_) => const StreakDialog()),
          ),
          _chip(Icons.science_rounded, kBlue, '${app.jar} BP', onTap: () => go('bp')),
        ],
        const LangSwitch(),
        CircleAvatar(
          backgroundColor: kBlue,
          child: Text(p.fullName.isEmpty ? '?' : p.fullName[0].toUpperCase(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ),
        if (wide) ...[
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text('Hello, ${p.firstName}!', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            Text(_admin ? 'Admin | System' : (_teacher ? 'Teacher | RPL' : '${p.className.isEmpty ? 'RPL' : p.className} | RPL'),
                style: TextStyle(color: muted(context), fontSize: 11)),
          ]),
        ],
        const SizedBox(width: 6),
        IconButton(tooltip: tr('Log out'), icon: const Icon(Icons.logout_rounded), onPressed: app.logout),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, box) {
      final wide = box.maxWidth >= 900;
      return Scaffold(
        key: _scaffold,
        drawer: wide ? null : Drawer(child: SafeArea(child: _sidebar())),
        body: SafeArea(
          child: Row(children: [
            if (wide) _sidebar(),
            Expanded(
              child: Column(children: [
                _topbar(wide),
                if (app.loadError != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFFFE9CC), borderRadius: BorderRadius.circular(10)),
                    child: Text(app.loadError!, style: const TextStyle(color: Color(0xFFC76A00), fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: KeyedSubtree(key: ValueKey('$page|$arg'), child: _body()),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      );
    });
  }
}

class StreakDialog extends StatelessWidget {
  const StreakDialog({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, lang, __) {
        final isId = lang == 'id';
        final streak = app.userStreak;
        final longest = app.bestStreak;
        final now = DateTime.now();
        final days = app.visibleWeekDays;
        const lettersEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
        const lettersId = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
        final letters = isId ? lettersId : lettersEn;
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.4, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                  builder: (_, v, child) => Transform.scale(scale: v, child: child),
                  child: const Icon(Icons.local_fire_department_rounded, size: 96, color: kOrange),
                ),
                Text('$streak', style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: kOrange, height: 1)),
                Text(
                  isId ? 'hari streak!' : 'day streak!',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  streak <= 1
                      ? (isId
                          ? 'Streak kamu dimulai hari ini. Kembalilah besok!'
                          : 'Your streak starts today. Come back tomorrow!')
                      : (isId
                          ? 'Kamu luar biasa! Masuk setiap hari untuk mempertahankannya.'
                          : 'You are on fire! Log in every day to keep it going.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted(context), fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 18),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  for (final d in days)
                    Column(children: [
                      Text(letters[d.weekday - 1], style: TextStyle(color: muted(context), fontSize: 11, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: app.streakDays.contains(fmtDate(d)) ? kOrange : softC(context),
                          border: d.day == now.day ? Border.all(color: kBlue, width: 2) : null,
                        ),
                        child: app.streakDays.contains(fmtDate(d))
                            ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                            : null,
                      ),
                    ]),
                ]),
                const SizedBox(height: 20),
                Text(
                  isId ? 'Streak terpanjang: $longest hari' : 'Longest streak: $longest days',
                  style: TextStyle(color: muted(context), fontSize: 12),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(isId ? 'Lanjutkan' : 'Continue'),
                  ),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }
}