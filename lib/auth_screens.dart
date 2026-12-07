import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_state.dart';
import 'data.dart';
import 'repo.dart';
import 'theme.dart';
import 'widgets.dart';

/// Initial screen: login / register. The role selector defaults to Student.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  String _role = 'student';
  bool _register = false, _hide = true, _loading = false;
  String _err = '', _info = '';
  final _name = TextEditingController();
  final _user = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  final _code = TextEditingController();

  bool get _teacher => _role == 'teacher';
  bool get _admin => _role == 'admin';

  static const Map<String, Map<String, String>> _demoMeta = {
    'siswa@codigoo.id': {
      'role': 'student',
      'full_name': 'Siswa Demo RPL',
      'username': 'siswademo',
      'class_name': 'RPL',
      'code': '',
    },
    'guru@codigoo.id': {
      'role': 'teacher',
      'full_name': 'Guru Demo RPL',
      'username': 'gurudemo',
      'class_name': 'RPL',
      'code': 'GURU2026',
    },
    'admin@codigoo.id': {
      'role': 'admin',
      'full_name': 'Super Admin',
      'username': 'superadmin',
      'class_name': 'System',
      'code': 'ADMIN2026',
    },
  };

  @override
  void dispose() {
    for (final c in [_name, _user, _email, _pw, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _ensureDemoInSupabase(String email, String password, String expectedRole) async {
    final meta = _demoMeta[email.toLowerCase()]!;
    try {
      await Repo.signIn(email, password);
    } catch (_) {
      final res = await Repo.signUp(email, password, {
        'role': meta['role']!,
        'full_name': meta['full_name']!,
        'username': meta['username']!,
        'class_name': meta['class_name']!,
        'teacher_code': meta['code']!,
      });
      if (res.session == null) {
        await Repo.signIn(email, password);
      }
    }

    // Pastikan baris di tabel profiles tercatat & memiliki role + kelas yang tepat
    final uid = Repo.sb.auth.currentUser?.id;
    if (uid != null && uid.isNotEmpty) {
      try {
        await Repo.sb.from('profiles').upsert({
          'id': uid,
          'role': meta['role']!,
          'full_name': meta['full_name']!,
          'email': email,
          'class_name': meta['role'] == 'student' ? 'RPL' : meta['class_name']!,
          'subjects': meta['role'] == 'teacher' ? 'RPL' : '',
        });
      } catch (_) {}
    }
    await app.afterAuth(expectedRole);
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    if (email.isEmpty || _pw.text.isEmpty) {
      setState(() => _err = 'Please enter your email and password.');
      return;
    }

    if (_register) {
      if (_name.text.trim().isEmpty) {
        setState(() => _err = 'Please enter your full name.');
        return;
      }
      if (_pw.text.length < 6) {
        setState(() => _err = 'Password must be at least 6 characters.');
        return;
      }
    }

    setState(() {
      _loading = true;
      _err = '';
      _info = '';
    });

    try {
      // Login akun demo (siswa@codigoo.id, guru@codigoo.id, admin@codigoo.id) langsung ke Supabase agar permanen & terkoneksi
      final demoEntry = _demoMeta[email.toLowerCase()];
      if (!_register && demoEntry != null && demoEntry['role'] == _role) {
        try {
          await _ensureDemoInSupabase(email, _pw.text, _role);
          return;
        } catch (_) {
          // Fallback hanya jika proyek Supabase mewajibkan konfirmasi email
          final fallbackId = _role == 'admin'
              ? '00000000-0000-0000-0000-000000000001'
              : (_role == 'teacher'
                  ? '00000000-0000-0000-0000-000000000002'
                  : '00000000-0000-0000-0000-000000000003');
          app.profile = Profile(
            id: fallbackId,
            role: _role,
            fullName: demoEntry['full_name']!,
            email: email,
            className: _role == 'student' ? 'RPL' : demoEntry['class_name']!,
            subjects: _role == 'teacher' ? 'RPL' : '',
            streak: 1,
            longest: 1,
          );
          try {
            await Repo.sb.from('profiles').upsert({
              'id': fallbackId,
              'role': _role,
              'full_name': demoEntry['full_name']!,
              'email': email,
              'class_name': _role == 'student' ? 'RPL' : demoEntry['class_name']!,
              'subjects': _role == 'teacher' ? 'RPL' : '',
            });
          } catch (_) {}
          await app.loadDemoFallback();
          return;
        }
      }

      if (_register) {
        if (_teacher && !await Repo.checkTeacherCode(_code.text.trim())) {
          throw 'Invalid teacher access code. Ask your school administrator.';
        }
        if (_admin && _code.text.trim() != 'ADMIN2026') {
          throw 'Invalid admin access code. Ask system owner.';
        }
        final res = await Repo.signUp(email, _pw.text, {
          'role': _role,
          'full_name': _name.text.trim(),
          'username': _user.text.trim(),
          'class_name': _role == 'student' ? 'RPL' : '',
          'teacher_code': _code.text.trim(),
        });
        if (res.session == null) {
          if (mounted) {
            setState(() {
              _register = false;
              _info = 'Account created! Check your email to confirm it, then log in.';
            });
          }
          return;
        }
        await app.afterAuth(_role);
      } else {
        await Repo.signIn(email, _pw.text);
        await app.afterAuth(_role);
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _err = e.message);
    } catch (e) {
      if (mounted) setState(() => _err = cleanError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _hero() {
    Widget chip(IconData i, String t) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(99)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, size: 16, color: kBlue),
            const SizedBox(width: 6),
            Text(t, style: const TextStyle(color: kNavy, fontWeight: FontWeight.w800, fontSize: 12)),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const CodigooLogo(size: 44),
        const SizedBox(height: 36),
        const Text('Learn to Code.\nBuild Your Future.',
            style: TextStyle(fontSize: 40, height: 1.1, fontWeight: FontWeight.w900, color: kNavy)),
        const SizedBox(height: 14),
        const Text(
          'An interactive learning platform for Software Engineering (RPL) students and teachers.',
          style: TextStyle(color: Color(0xFF34507F), fontWeight: FontWeight.w600, height: 1.5),
        ),
        const SizedBox(height: 20),
        Wrap(spacing: 8, runSpacing: 8, children: [
          chip(Icons.sports_esports_rounded, 'Dino Quiz'),
          chip(Icons.library_books_rounded, 'Modules & Videos'),
          chip(Icons.view_in_ar_rounded, '3D Lab'),
          chip(Icons.smart_toy_rounded, 'AI Assistant'),
          chip(Icons.local_fire_department_rounded, 'Daily Streak'),
        ]),
        const SizedBox(height: 28),
        const Row(children: [DinoIcon(size: 64), SizedBox(width: 20), RobotIcon(size: 70)]),
      ]),
    );
  }

  Color? _buttonColor() {
    if (_admin) return const Color(0xFF8B5CF6);
    if (_teacher) return kOrange;
    return null;
  }

  String _roleLabel() {
    if (_admin) return 'Admin';
    if (_teacher) return 'Teacher';
    return 'Student';
  }

  Widget _form() {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: surfaceC(context),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x1F1F6FEB), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Align(alignment: Alignment.centerRight, child: LangSwitch()),
        Text(_register ? 'Create your account' : 'Welcome back!',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(
          _register
              ? 'Join Codigoo and start your learning journey.'
              : 'Log in to continue learning.',
          style: TextStyle(color: muted(context), fontSize: 13),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'student', label: Text('Student'), icon: Icon(Icons.school_rounded, size: 16)),
              ButtonSegment(value: 'teacher', label: Text('Teacher'), icon: Icon(Icons.co_present_rounded, size: 16)),
              ButtonSegment(value: 'admin', label: Text('Admin'), icon: Icon(Icons.admin_panel_settings_rounded, size: 16)),
            ],
            selected: {_role},
            onSelectionChanged: (s) => setState(() {
              _role = s.first;
              _err = '';
              _info = '';
            }),
          ),
        ),
        const SizedBox(height: 14),
        if (_register) ...[
          TextField(
            controller: _name,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(hintText: tr('Full name'), prefixIcon: const Icon(Icons.badge_outlined)),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _user,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(hintText: tr('Username'), prefixIcon: const Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 10),
        ],
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(hintText: tr('Email'), prefixIcon: const Icon(Icons.mail_outline)),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _pw,
          obscureText: _hide,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: tr('Password'),
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _hide = !_hide),
            ),
          ),
        ),
        if (_register && (_teacher || _admin)) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _code,
            decoration: InputDecoration(
              hintText: _admin ? 'Admin access code (ADMIN2026)' : tr('Teacher access code'),
              prefixIcon: const Icon(Icons.key_rounded),
            ),
          ),
        ],
        SizedBox(
          height: 34,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _err.isNotEmpty ? _err : _info,
              maxLines: 2,
              style: TextStyle(
                color: _err.isNotEmpty ? kRed : kGreen,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: _buttonColor() != null ? ElevatedButton.styleFrom(backgroundColor: _buttonColor()) : null,
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(_register ? 'Create account' : 'Log in as ${_roleLabel()}'),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: () => setState(() {
              _register = !_register;
              _err = '';
              _info = '';
            }),
            child: Text(_register ? 'Already have an account? Log in' : "Don't have an account? Register"),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEAF5FF), Color(0xFFBCDCFF)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: LayoutBuilder(builder: (ctx, box) {
                  final wide = box.maxWidth > 780;
                  if (wide) {
                    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                      Expanded(child: _hero()),
                      const SizedBox(width: 24),
                      SizedBox(width: 440, child: _form()),
                    ]);
                  }
                  return Column(children: [
                    const CodigooLogo(size: 40),
                    const SizedBox(height: 18),
                    _form(),
                  ]);
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}