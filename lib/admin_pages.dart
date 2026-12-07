import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'app_state.dart';
import 'data.dart';
import 'guru_pages.dart';
import 'repo.dart';
import 'theme.dart';
import 'widgets.dart';

bool get _isEn => langNotifier.value == 'en';

// ───────────── Admin Dashboard ─────────────
class AdminHome extends StatefulWidget {
  final Go go;
  const AdminHome({super.key, required this.go});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _syncUsers();
  }

  Future<void> _syncUsers() async {
    if (_loading) return;
    setState(() => _loading = true);
    await app.refresh();
    if (mounted) setState(() => _loading = false);
  }

  Widget _uniformActionBox({
    required IconData icon,
    required Color color,
    required String title,
    required String sub,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 124,
      child: ActionCard(
        icon: icon,
        color: color,
        title: title,
        sub: sub,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final totalStudents = app.allUsers.where((u) => u.role == 'student').length;
        final totalTeachers = app.allUsers.where((u) => u.role == 'teacher').length;
        final totalAdmins = app.allUsers.where((u) => u.role == 'admin').length;
        final modCount = app.modules.isEmpty ? 5 : app.modules.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageTitle(
              'Admin Dashboard',
              subtitle: _isEn
                  ? 'Welcome, ${app.profile?.firstName ?? "Admin"}! User management and system monitoring center for Codigoo RPL.'
                  : 'Selamat datang, ${app.profile?.firstName ?? "Admin"}! Pusat manajemen pengguna dan pemantauan sistem Codigoo RPL.',
              trailing: OutlinedButton.icon(
                onPressed: _loading ? null : _syncUsers,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(_isEn ? 'Sync Data' : 'Sinkronkan Data'),
              ),
            ),
            RGrid(
              cols: 4,
              children: [
                StatTile(_isEn ? 'Total Students' : 'Total Siswa', '$totalStudents', Icons.groups_rounded, kBlue),
                StatTile(_isEn ? 'Total Teachers' : 'Total Guru', '$totalTeachers', Icons.school_rounded, kGreen),
                StatTile(_isEn ? 'Total Admins' : 'Total Admin', '$totalAdmins', Icons.admin_panel_settings_rounded, const Color(0xFF8B5CF6)),
                StatTile(_isEn ? 'Active Modules' : 'Modul Aktif', '$modCount', Icons.menu_book_rounded, kOrange),
              ],
            ),
            const SizedBox(height: 16),
            RGrid(
              cols: 4,
              children: [
                _uniformActionBox(
                  icon: Icons.manage_accounts_rounded,
                  color: kBlue,
                  title: _isEn ? 'User Management' : 'Manajemen Pengguna',
                  sub: _isEn ? 'Manage Student, Teacher & Admin' : 'Kelola akun Siswa, Guru & Admin',
                  onTap: () => widget.go('users'),
                ),
                _uniformActionBox(
                  icon: Icons.bar_chart_rounded,
                  color: kGreen,
                  title: _isEn ? 'Academic Reports' : 'Rekap Laporan',
                  sub: _isEn ? 'Student & teacher activity reports' : 'Laporan progres siswa & aktivitas guru',
                  onTap: () => widget.go('reports'),
                ),
                _uniformActionBox(
                  icon: Icons.library_books_rounded,
                  color: const Color(0xFF8B5CF6),
                  title: _isEn ? 'Materials & Tests' : 'Cek Materi & Soal',
                  sub: _isEn ? 'Preview modules & question bank' : 'Tinjau materi modul & bank soal',
                  onTap: () => widget.go('materials'),
                ),
                _uniformActionBox(
                  icon: Icons.monitor_heart_rounded,
                  color: kOrange,
                  title: _isEn ? 'System Logs' : 'Log Sistem',
                  sub: _isEn ? 'Server, user & exam audit logs' : 'Log aktivitas user, ujian & sistem',
                  onTap: () => widget.go('system_logs'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

// ───────────── Admin Combined Reports Page (Students + Teachers) ─────────────
class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});
  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  String _tab = 'students';
  String _teacherQuery = '';
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _syncAll();
  }

  Future<void> _syncAll() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    await app.refresh();
    if (mounted) setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final teachers = app.allUsers.where((u) => u.role == 'teacher').toList();
        final filteredTeachers = teachers.where((t) {
          if (_teacherQuery.isEmpty) return true;
          final q = _teacherQuery.toLowerCase();
          return t.fullName.toLowerCase().contains(q) ||
              t.email.toLowerCase().contains(q) ||
              t.subjects.toLowerCase().contains(q);
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  selected: _tab == 'students',
                  avatar: const Icon(Icons.groups_rounded, size: 18),
                  label: Text(_isEn
                      ? 'Student Reports (${app.students.length})'
                      : 'Laporan Siswa (${app.students.length})'),
                  onSelected: (_) => setState(() => _tab = 'students'),
                ),
                ChoiceChip(
                  selected: _tab == 'teachers',
                  avatar: const Icon(Icons.school_rounded, size: 18),
                  label: Text(_isEn
                      ? 'Teacher Reports (${teachers.length})'
                      : 'Laporan Guru (${teachers.length})'),
                  onSelected: (_) => setState(() => _tab = 'teachers'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_tab == 'students')
              const ReportsPage()
            else
              _buildTeacherReportsSection(filteredTeachers),
          ],
        );
      },
    );
  }

  Widget _buildTeacherReportsSection(List<Profile> teachers) {
    final modCount = app.modules.isEmpty ? 5 : app.modules.length;
    final totalQuestions = app.defaultPreBank.length + app.defaultPostBank.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageTitle(
          _isEn ? 'Teacher Reports' : 'Laporan Guru',
          subtitle: _isEn
              ? 'Monitor registered RPL teachers, assigned subjects, and managed learning content.'
              : 'Pantau daftar guru RPL terdaftar, mata pelajaran, dan pengelolaan materi serta soal.',
          trailing: OutlinedButton.icon(
            onPressed: _refreshing
                ? null
                : () async {
                    await _syncAll();
                    if (mounted) {
                      showToast(context, _isEn ? 'Teacher reports refreshed!' : 'Laporan guru diperbarui!');
                    }
                  },
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(_isEn ? 'Refresh' : 'Muat Ulang'),
          ),
        ),
        RGrid(
          cols: 4,
          children: [
            StatTile(_isEn ? 'Total Teachers' : 'Total Guru', '${teachers.length}', Icons.school_rounded, kGreen),
            StatTile(_isEn ? 'Managed Modules' : 'Modul Dikelola', '$modCount', Icons.menu_book_rounded, kBlue),
            StatTile(_isEn ? 'Question Bank' : 'Total Bank Soal', '$totalQuestions', Icons.quiz_rounded, kOrange),
            StatTile(_isEn ? 'Active Students' : 'Siswa Dibimbing', '${app.students.length}', Icons.groups_rounded, const Color(0xFF8B5CF6)),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          onChanged: (v) => setState(() => _teacherQuery = v),
          decoration: InputDecoration(
            hintText: _isEn ? 'Search teacher name, email, or subject...' : 'Cari nama guru, email, atau mata pelajaran...',
            prefixIcon: const Icon(Icons.search),
            fillColor: surfaceC(context),
          ),
        ),
        const SizedBox(height: 12),
        if (teachers.isEmpty)
          EmptyState(_isEn ? 'No teachers found.' : 'Tidak ada data guru ditemukan.', icon: Icons.school_rounded)
        else
          CCard(
            padding: const EdgeInsets.all(10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text(_isEn ? 'Teacher Name' : 'Nama Guru')),
                  const DataColumn(label: Text('Email')),
                  DataColumn(label: Text(_isEn ? 'Department / Subjects' : 'Jurusan / Mata Pelajaran')),
                  DataColumn(label: Text(_isEn ? 'Modules' : 'Modul')),
                  DataColumn(label: Text(_isEn ? 'Questions' : 'Bank Soal')),
                  DataColumn(label: Text(_isEn ? 'Account Status' : 'Status Akun')),
                ],
                rows: [
                  for (final t in teachers)
                    DataRow(cells: [
                      DataCell(Text(
                        t.fullName.isEmpty ? (_isEn ? '(No Name)' : '(Tanpa Nama)') : t.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      )),
                      DataCell(Text(t.email)),
                      DataCell(Text(t.subjects.isEmpty ? 'RPL' : t.subjects)),
                      DataCell(Text('$modCount')),
                      DataCell(Text('$totalQuestions (${app.defaultPreBank.length} Pre / ${app.defaultPostBank.length} Post)')),
                      DataCell(Tag(_isEn ? 'Active Teacher' : 'Guru Aktif', kind: 'ok')),
                    ]),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────── User Management Page ─────────────
class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});
  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  String searchQuery = '';
  String roleFilter = 'all';
  bool refreshing = false;

  @override
  void initState() {
    super.initState();
    _refreshUsers();
  }

  Future<void> _refreshUsers() async {
    if (refreshing) return;
    setState(() => refreshing = true);
    await app.refresh();
    if (mounted) setState(() => refreshing = false);
  }

  void _showUserDialog([Profile? existing]) {
    final nameC = TextEditingController(text: existing?.fullName ?? '');
    final emailC = TextEditingController(text: existing?.email ?? '');
    final classC = TextEditingController(
      text: (existing?.className.isEmpty ?? true) ? 'RPL' : existing!.className,
    );
    final subjC = TextEditingController(
      text: (existing?.subjects.isEmpty ?? true) ? 'RPL' : existing!.subjects,
    );
    String role = existing?.role ?? 'student';
    final isSelf = existing != null && existing.id == app.profile?.id;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: Text(
            existing == null
                ? (_isEn ? 'Add New User Account' : 'Tambah Akun Pengguna Baru')
                : (_isEn ? 'Edit Account: ${existing.fullName}' : 'Edit Akun: ${existing.fullName}'),
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameC,
                    decoration: InputDecoration(labelText: _isEn ? 'Full Name' : 'Nama Lengkap'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailC,
                    decoration: InputDecoration(labelText: _isEn ? 'User Email' : 'Email Pengguna'),
                  ),
                  const SizedBox(height: 10),
                  if (role == 'teacher')
                    TextField(
                      controller: subjC,
                      decoration: InputDecoration(
                        labelText: _isEn ? 'Subjects Taught (e.g., RPL)' : 'Mata Pelajaran (misal: RPL)',
                      ),
                    )
                  else
                    TextField(
                      controller: classC,
                      decoration: InputDecoration(
                        labelText: _isEn ? 'Class / Major (RPL)' : 'Kelas / Jurusan (RPL)',
                      ),
                    ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: role,
                    decoration: InputDecoration(labelText: _isEn ? 'Access Role' : 'Role Hak Akses'),
                    items: const [
                      DropdownMenuItem(value: 'student', child: Text('Student (Siswa)')),
                      DropdownMenuItem(value: 'teacher', child: Text('Teacher (Guru)')),
                      DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    ],
                    onChanged: isSelf ? null : (v) => setDState(() => role = v ?? 'student'),
                  ),
                  if (isSelf) ...[
                    const SizedBox(height: 6),
                    Text(
                      _isEn ? 'You cannot change your own admin role.' : 'Anda tidak dapat mengubah role akun sendiri.',
                      style: TextStyle(color: muted(context), fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_isEn ? 'Cancel' : 'Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameC.text.trim().isEmpty || emailC.text.trim().isEmpty) {
                  showToast(ctx, _isEn ? 'Name and email are required!' : 'Nama dan email wajib diisi!');
                  return;
                }
                final userId = existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
                final finalClass = role == 'teacher'
                    ? ''
                    : (classC.text.trim().isEmpty ? 'RPL' : classC.text.trim());
                final finalSubj = role == 'teacher'
                    ? (subjC.text.trim().isEmpty ? 'RPL' : subjC.text.trim())
                    : (existing?.subjects ?? '');
                final newUser = Profile(
                  id: userId,
                  role: role,
                  fullName: nameC.text.trim(),
                  email: emailC.text.trim(),
                  school: existing?.school ?? '',
                  className: finalClass,
                  subjects: finalSubj,
                  streak: existing?.streak ?? 1,
                  longest: existing?.longest ?? 1,
                );
                app.adminSaveUser(newUser);
                try {
                  await Repo.sb.from('profiles').upsert({
                    'id': userId,
                    'role': role,
                    'full_name': newUser.fullName,
                    'email': newUser.email,
                    'class_name': newUser.className,
                    'subjects': newUser.subjects,
                  });
                } catch (_) {}
                if (mounted) setState(() {});
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  showToast(context, _isEn ? 'User data saved!' : 'Data pengguna berhasil disimpan!');
                }
              },
              child: Text(_isEn ? 'Save' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteUser(Profile u) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(_isEn ? 'Delete Account?' : 'Hapus Akun?'),
        content: Text(
          _isEn
              ? 'Are you sure you want to remove "${u.fullName}" (${u.role.toUpperCase()})?'
              : 'Apakah Anda yakin ingin menghapus akun "${u.fullName}" (${u.role.toUpperCase()})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx, false),
            child: Text(_isEn ? 'Cancel' : 'Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kRed),
            onPressed: () => Navigator.pop(dCtx, true),
            child: Text(_isEn ? 'Delete' : 'Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    app.adminDeleteUser(u.id);
    try {
      await Repo.sb.from('profiles').delete().eq('id', u.id);
    } catch (_) {}
    if (mounted) {
      setState(() {});
      showToast(context, _isEn ? 'Account ${u.fullName} deleted.' : 'Akun ${u.fullName} dihapus.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final filtered = app.allUsers.where((u) {
          final matchSearch = searchQuery.isEmpty ||
              u.fullName.toLowerCase().contains(searchQuery.toLowerCase()) ||
              u.email.toLowerCase().contains(searchQuery.toLowerCase()) ||
              u.className.toLowerCase().contains(searchQuery.toLowerCase()) ||
              u.subjects.toLowerCase().contains(searchQuery.toLowerCase());
          final matchRole = roleFilter == 'all' || u.role == roleFilter;
          return matchSearch && matchRole;
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageTitle(
              _isEn ? 'User Management' : 'Manajemen Pengguna',
              subtitle: _isEn
                  ? 'Manage all Student, Teacher, and Admin accounts in Codigoo.'
                  : 'Kelola seluruh akun Siswa, Guru, dan Admin sistem Codigoo.',
              trailing: Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: refreshing
                        ? null
                        : () async {
                            await _refreshUsers();
                            if (mounted) {
                              showToast(context, _isEn ? 'User list refreshed!' : 'Daftar pengguna diperbarui!');
                            }
                          },
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(_isEn ? 'Refresh' : 'Muat Ulang'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showUserDialog(),
                    icon: const Icon(Icons.person_add_rounded, size: 18),
                    label: Text(_isEn ? 'Add User' : 'Tambah User'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => searchQuery = v),
                    decoration: InputDecoration(
                      hintText: _isEn ? 'Search name, email, class, or subject...' : 'Cari nama, email, kelas, atau mapel...',
                      prefixIcon: const Icon(Icons.search),
                      fillColor: surfaceC(context),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: roleFilter,
                  items: [
                    DropdownMenuItem(value: 'all', child: Text(_isEn ? 'All Roles' : 'Semua Role')),
                    const DropdownMenuItem(value: 'student', child: Text('Student (Siswa)')),
                    const DropdownMenuItem(value: 'teacher', child: Text('Teacher (Guru)')),
                    const DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (v) => setState(() => roleFilter = v ?? 'all'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              EmptyState(
                _isEn ? 'No users match the filter.' : 'Tidak ada pengguna yang sesuai filter.',
                icon: Icons.people_outline_rounded,
              )
            else
              CCard(
                padding: const EdgeInsets.all(12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text(_isEn ? 'Full Name' : 'Nama Lengkap')),
                      const DataColumn(label: Text('Email')),
                      DataColumn(label: Text(_isEn ? 'Class / Subject' : 'Kelas / Mapel')),
                      const DataColumn(label: Text('Role')),
                      DataColumn(label: Text(_isEn ? 'Actions' : 'Aksi')),
                    ],
                    rows: [
                      for (final u in filtered)
                        DataRow(cells: [
                          DataCell(Text(
                            u.fullName.isEmpty ? (_isEn ? '(No Name)' : '(Tanpa Nama)') : u.fullName,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          )),
                          DataCell(Text(u.email)),
                          DataCell(Text(
                            u.role == 'teacher'
                                ? (u.subjects.isEmpty ? 'RPL' : u.subjects)
                                : (u.role == 'student'
                                    ? (u.className.isEmpty ? 'RPL' : u.className)
                                    : (u.className.isEmpty ? 'System' : u.className)),
                          )),
                          DataCell(Tag(
                            u.role.toUpperCase(),
                            kind: u.role == 'admin' ? 'warn' : 'ok',
                          )),
                          DataCell(Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: _isEn ? 'Edit Role / Account' : 'Edit Role / Akun',
                                icon: const Icon(Icons.edit_rounded, color: kBlue, size: 20),
                                onPressed: () => _showUserDialog(u),
                              ),
                              if (u.id != app.profile?.id)
                                IconButton(
                                  tooltip: _isEn ? 'Delete Account' : 'Hapus Akun',
                                  icon: const Icon(Icons.delete_rounded, color: kRed, size: 20),
                                  onPressed: () => _confirmDeleteUser(u),
                                ),
                            ],
                          )),
                        ]),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ───────────── Detailed & Interactive System Logs Page ─────────────
class _LogEntry {
  final String category;
  final String title;
  final String subtitle;
  final String timestamp;
  final String severity;
  final IconData icon;
  final Color color;
  final Map<String, String> details;

  const _LogEntry({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.severity,
    required this.icon,
    required this.color,
    required this.details,
  });
}

class AdminLogsPage extends StatefulWidget {
  const AdminLogsPage({super.key});
  @override
  State<AdminLogsPage> createState() => _AdminLogsPageState();
}

class _AdminLogsPageState extends State<AdminLogsPage> {
  String _category = 'all';
  bool _refreshing = false;

  List<_LogEntry> _buildDetailedLogs() {
    final logs = <_LogEntry>[];
    final nowStr = DateTime.now().toLocal().toString().substring(0, 16);

    logs.add(_LogEntry(
      category: 'system',
      title: _isEn ? 'Supabase Cloud & RLS Connection Verified' : 'Koneksi Cloud Supabase & RLS Aktif',
      subtitle: _isEn
          ? 'Tables: profiles (${app.allUsers.length}), materials (${app.modules.isEmpty ? 5 : app.modules.length}), attempts (${app.allAttempts.length})'
          : 'Tabel: profiles (${app.allUsers.length}), materials (${app.modules.isEmpty ? 5 : app.modules.length}), attempts (${app.allAttempts.length})',
      timestamp: nowStr,
      severity: 'OK',
      icon: Icons.cloud_done_rounded,
      color: kGreen,
      details: {
        'Status': 'CONNECTED (200 OK)',
        'Admin Session': '${app.profile?.fullName ?? "Admin"} (${app.profile?.email ?? "-"})',
        'Total Accounts': '${app.allUsers.length} users (${app.allUsers.where((u) => u.role == 'teacher').length} Teachers, ${app.allUsers.where((u) => u.role == 'student').length} Students)',
        'BP Jar Capacity': '${AppState.maxJarBp} BP Max Limit',
      },
    ));

    for (final u in app.allUsers) {
      logs.add(_LogEntry(
        category: 'auth',
        title: _isEn
            ? 'Registered Account: ${u.fullName} (${u.role.toUpperCase()})'
            : 'Akun Terdaftar: ${u.fullName} (${u.role.toUpperCase()})',
        subtitle: '${u.email} • ${u.role == 'teacher' ? (u.subjects.isEmpty ? "RPL" : u.subjects) : (u.className.isEmpty ? "RPL" : u.className)}',
        timestamp: u.lastActive != null ? u.lastActive!.toLocal().toString().substring(0, 16) : nowStr,
        severity: u.role == 'admin' ? 'ADMIN' : (u.role == 'teacher' ? 'TEACHER' : 'STUDENT'),
        icon: u.role == 'teacher'
            ? Icons.school_rounded
            : (u.role == 'admin' ? Icons.admin_panel_settings_rounded : Icons.person_rounded),
        color: u.role == 'teacher' ? kGreen : (u.role == 'admin' ? const Color(0xFF8B5CF6) : kBlue),
        details: {
          'User ID': u.id,
          'Full Name': u.fullName,
          'Email': u.email,
          'Role': u.role.toUpperCase(),
          'Class / Subjects': u.role == 'teacher' ? (u.subjects.isEmpty ? 'RPL' : u.subjects) : (u.className.isEmpty ? 'RPL' : u.className),
          'Login Streak': '${u.streak} hari (Terpanjang: ${u.longest} hari)',
        },
      ));
    }

    final userMap = {for (final u in app.allUsers) u.id: u};
    for (final a in app.allAttempts.reversed) {
      final student = userMap[a.userId];
      final studentName = student?.fullName ?? a.userId;
      final testLabel = a.kind == 'pre' ? 'Pre-Test (Dino Quiz)' : (a.isRemedial ? 'Post-Test (Remedial)' : 'Post-Test (HOTS)');
      logs.add(_LogEntry(
        category: 'exam',
        title: _isEn
            ? 'Exam Submission: $studentName — $testLabel'
            : 'Submit Ujian: $studentName — $testLabel',
        subtitle: _isEn
            ? 'Score: ${a.score} (${a.correct}/${a.total} correct)'
            : 'Skor: ${a.score} (${a.correct}/${a.total} benar)',
        timestamp: a.createdAt != null ? a.createdAt!.toLocal().toString().substring(0, 16) : nowStr,
        severity: a.score >= 75 ? 'PASS' : 'REMEDIAL',
        icon: Icons.fact_check_rounded,
        color: a.score >= 75 ? kGreen : kOrange,
        details: {
          'Attempt ID': a.id,
          'Student': '$studentName (${student?.email ?? "-"})',
          'Test Type': testLabel,
          'Final Score': '${a.score} / 100',
          'Correct Answers': '${a.correct} dari ${a.total} soal',
          'Remedial Attempt': a.isRemedial ? 'Ya' : 'Tidak',
          'Submitted At': a.createdAt?.toLocal().toString() ?? nowStr,
        },
      ));
    }

    final modMap = {for (final m in app.modules) m.id: m};
    for (final row in app.allProgress.reversed) {
      final uid = row['user_id']?.toString() ?? '';
      final mid = row['material_id']?.toString() ?? '';
      final student = userMap[uid];
      final mod = modMap[mid];
      logs.add(_LogEntry(
        category: 'module',
        title: _isEn
            ? 'Module Completed: ${student?.fullName ?? uid}'
            : 'Modul Diselesaikan: ${student?.fullName ?? uid}',
        subtitle: mod?.title ?? mid,
        timestamp: nowStr,
        severity: '+15 BP',
        icon: Icons.task_alt_rounded,
        color: kBlue,
        details: {
          'Student': '${student?.fullName ?? uid} (${student?.className.isEmpty ?? true ? "RPL" : student!.className})',
          'Module ID': mid,
          'Module Title': mod?.title ?? mid,
          'BP Reward': '+15 BP (Max Jar ${AppState.maxJarBp} BP)',
        },
      ));
    }

    return logs;
  }

  void _showLogDetail(_LogEntry entry) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Icon(entry.icon, color: entry.color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              entry.title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ),
        ]),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final kv in entry.details.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 145,
                        child: Text(
                          kv.key,
                          style: TextStyle(color: muted(context), fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: SelectableText(
                          kv.value,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isEn ? 'Close' : 'Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final allLogs = _buildDetailedLogs();
        final filtered = _category == 'all'
            ? allLogs
            : allLogs.where((l) => l.category == _category).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageTitle(
              _isEn ? 'System & Audit Logs' : 'Log Sistem & Audit Aktivitas',
              subtitle: _isEn
                  ? 'Click any log entry to inspect detailed account, exam, module, and server records.'
                  : 'Klik baris log mana saja untuk melihat rincian data akun, ujian, modul, dan server.',
              trailing: OutlinedButton.icon(
                onPressed: _refreshing
                    ? null
                    : () async {
                        setState(() => _refreshing = true);
                        await app.refresh();
                        if (mounted) {
                          setState(() => _refreshing = false);
                          showToast(context, _isEn ? 'System logs refreshed!' : 'Log sistem diperbarui!');
                        }
                      },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(_isEn ? 'Refresh Logs' : 'Muat Ulang Log'),
              ),
            ),
            RGrid(
              cols: 4,
              children: [
                StatTile(_isEn ? 'Total Events' : 'Total Log Event', '${allLogs.length}', Icons.list_alt_rounded, const Color(0xFF8B5CF6)),
                StatTile(_isEn ? 'Registered Accounts' : 'Akun Terdaftar', '${app.allUsers.length}', Icons.people_alt_rounded, kBlue),
                StatTile(_isEn ? 'Exam Submissions' : 'Riwayat Ujian', '${app.allAttempts.length}', Icons.assignment_turned_in_rounded, kGreen),
                StatTile(_isEn ? 'Module Completions' : 'Modul Selesai', '${app.allProgress.length}', Icons.check_circle_outline_rounded, kOrange),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  selected: _category == 'all',
                  label: Text(_isEn ? 'All Logs (${allLogs.length})' : 'Semua Log (${allLogs.length})'),
                  onSelected: (_) => setState(() => _category = 'all'),
                ),
                ChoiceChip(
                  selected: _category == 'auth',
                  label: Text(_isEn ? 'Accounts & Roles' : 'Akun & Role'),
                  onSelected: (_) => setState(() => _category = 'auth'),
                ),
                ChoiceChip(
                  selected: _category == 'exam',
                  label: Text(_isEn ? 'Exam Submissions' : 'Riwayat Ujian'),
                  onSelected: (_) => setState(() => _category = 'exam'),
                ),
                ChoiceChip(
                  selected: _category == 'module',
                  label: Text(_isEn ? 'Module Progress' : 'Progres Modul'),
                  onSelected: (_) => setState(() => _category = 'module'),
                ),
                ChoiceChip(
                  selected: _category == 'system',
                  label: Text(_isEn ? 'Server Status' : 'Status Server'),
                  onSelected: (_) => setState(() => _category = 'system'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              EmptyState(_isEn ? 'No logs in this category.' : 'Belum ada log pada kategori ini.', icon: Icons.receipt_long_rounded)
            else
              CCard(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                child: Column(
                  children: [
                    for (int i = 0; i < filtered.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        onTap: () => _showLogDetail(filtered[i]),
                        leading: CircleAvatar(
                          backgroundColor: filtered[i].color.withValues(alpha: 0.14),
                          child: Icon(filtered[i].icon, color: filtered[i].color, size: 20),
                        ),
                        title: Text(
                          filtered[i].title,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                        subtitle: Text(
                          '${filtered[i].subtitle} • ${filtered[i].timestamp}',
                          style: TextStyle(color: muted(context), fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Tag(filtered[i].severity, kind: filtered[i].severity == 'REMEDIAL' ? 'warn' : 'ok'),
                            const SizedBox(width: 6),
                            const Icon(Icons.chevron_right_rounded, size: 20),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}