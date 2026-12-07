// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:async' as async;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';
import 'repo.dart';

typedef ModuleList = List<Module>;
typedef TestList = List<TestInfo>;
typedef AttemptList = List<Attempt>;
typedef ProfileList = List<Profile>;
typedef QuestionList = List<Question>;
typedef ProgressMap = Map<String, dynamic>;
typedef ProgressList = List<ProgressMap>;

String cleanError(Object e) {
  var s = e.toString();
  s = s.replaceAll('Exception: ', '').replaceAll('PostgrestException', '').trim();
  final m = RegExp(r'message: ([^,}]+)').firstMatch(s);
  if (m != null) s = m.group(1)!;
  return s;
}

class AppState extends ChangeNotifier {
  static const int maxJarBp = 200;
  static const String _activeSessionKey = 'codigoo_active_session_v1';

  Profile? profile;
  bool ready = false, dark = false;
  String? loadError;
  ModuleList modules = [];
  Set<String> done = {};
  TestList tests = [];
  AttemptList attempts = [];
  int bp = 0;
  int hintTokens = 0;
  Set<String> revealedHints = {};
  bool streakBonusClaimed = false;
  bool preRewardClaimed = false;
  bool postRewardClaimed = false;
  int loginStreakCount = 0;
  Ticket? ticket;
  Set<String> streakDays = {};
  bool streakPending = false;
  List<dynamic> projects = [];
  Map<String, dynamic> mySubs = {};
  Set<String> redeemedRemedials = {};
  String? activeRemedialTestId;

  bool _unloadListenerRegistered = false;

  // Bank Soal Pre Test (1 paket global untuk Guru, Siswa & Admin)
  QuestionList defaultPreBank = [
    Question(
      id: 'pre_q1',
      testId: 'pre',
      moduleId: 'm1',
      prompt: '1. Apa tahapan pertama dalam siklus pengembangan perangkat lunak (SDLC)?',
      options: ['Requirements Analysis', 'System Design', 'Testing', 'Deployment'],
      correct: 0,
      explanation: 'Tahapan SDLC selalu dimulai dengan analisis kebutuhan (Requirements Analysis).',
      level: 'HOTS',
    ),
    Question(
      id: 'pre_q2',
      testId: 'pre',
      moduleId: 'm2',
      prompt: '2. Sifat utama dari metodologi Waterfall adalah...',
      options: ['Linier & Sekuensial', 'Iteratif & Fleksibel', 'Tanpa Dokumentasi', 'Acak'],
      correct: 0,
      explanation: 'Waterfall bersifat linier/sekuensial di mana fase berikutnya dimulai setelah fase sebelumnya selesai.',
      level: 'HOTS',
    ),
    Question(
      id: 'pre_q3',
      testId: 'pre',
      moduleId: 'm3',
      prompt: '3. Di bawah ini yang merupakan keuntungan dari Framework Flutter adalah...',
      options: [
        'Cross-platform dengan single codebase',
        'Hanya bisa running di Android',
        'Perlu coding ulang tiap platform',
        'Menggunakan bahasa C++ saja'
      ],
      correct: 0,
      explanation: 'Flutter memungkinkan pembuatan aplikasi Android, iOS, Web, dan Desktop dari satu basis kode.',
      level: 'HOTS',
    ),
    Question(
      id: 'pre_q4',
      testId: 'pre',
      moduleId: 'm4',
      prompt: '4. Widget di Flutter yang digunakan untuk menyusun elemen secara vertikal adalah...',
      options: ['Column', 'Row', 'Stack', 'Container'],
      correct: 0,
      explanation: 'Column menyusun elemen secara vertikal ke bawah, sedangkan Row secara horizontal.',
      level: 'HOTS',
    ),
    Question(
      id: 'pre_q5',
      testId: 'pre',
      moduleId: 'm5',
      prompt: '5. Fungsi utama dari perintah `flutter clean` adalah...',
      options: [
        'Menghapus folder build dan cache proyek',
        'Menghapus kode Dart',
        'Menginstal library baru',
        'Menjalankan emulator'
      ],
      correct: 0,
      explanation: '`flutter clean` berfungsi membersihkan file kompilasi di folder build untuk mengatasi cache bug.',
      level: 'HOTS',
    ),
  ];

  // Bank Soal Post Test HOTS (1 sumber tunggal untuk Guru, Siswa & Admin)
  QuestionList defaultPostBank = [
    Question(
      id: 'post_hots_q1',
      testId: 'post_1',
      moduleId: 'm1',
      prompt:
          '1. Sebuah tim pengembang aplikasi e-commerce sering mengalami kegagalan sistem saat puncak diskon tahunan karena alokasi memori server yang tidak efisien dan algoritma pencarian produk yang lambat. Sebagai seorang Software Engineer, tindakan mana yang paling tepat berdasarkan prinsip Logika & Algoritma?',
      options: [
        'Melakukan dekomposisi masalah untuk memisahkan logika pencarian produk dari pemrosesan transaksi, serta mengoptimalkan struktur data dan penggunaan memori RAM.',
        'Mengabaikan struktur kode lama dan langsung membeli server tambahan dengan kapasitas RAM terbesar tanpa mengubah algoritma.',
        'Menghapus fitur pencarian produk agar beban alokasi memori pada server langsung berkurang secara drastis.',
        'Mengubah bahasa pemrograman aplikasi ke bahasa lain tanpa menganalisis pemikiran komputasional terlebih dahulu.'
      ],
      correct: 0,
      explanation:
          'Dekomposisi dan pemikiran komputasional membantu mengidentifikasi akar masalah pada algoritma dan alokasi memori sebelum melakukan eskalasi infrastruktur.',
      level: 'HOTS',
    ),
    Question(
      id: 'post_hots_q2',
      testId: 'post_1',
      moduleId: 'm2',
      prompt:
          '2. Dalam pengembangan aplikasi perbankan berbasis OOP, terdapat kelas `RekeningBank` dengan saldo pelanggan. Jika pengembang luar dapat mengubah saldo secara langsung tanpa melewati validasi transaksi, pilar OOP manakah yang dilanggar dan bagaimana solusi terbaiknya?',
      options: [
        'Encapsulation; variabel saldo harus diubah menjadi private dan hanya diakses melalui method getter/setter atau method transfer/tarik yang tervalidasi.',
        'Inheritance; kelas `RekeningBank` harus diwariskan ke seluruh kelas pengguna agar saldo otomatis terlindungi.',
        'Polymorphism; method penarikan saldo harus memiliki nama yang sama dengan nama kelasnya.',
        'Abstraction; kelas saldo harus dihapus dan digantikan dengan interface tanpa variabel.'
      ],
      correct: 0,
      explanation:
          'Encapsulation bertujuan menyembunyikan data sensitif (private) dan hanya memberi akses tervalidasi melalui metode resmi.',
      level: 'HOTS',
    ),
    Question(
      id: 'post_hots_q3',
      testId: 'post_1',
      moduleId: 'm3',
      prompt:
          '3. Sebuah basis data perpustakaan memiliki tabel `Anggota` dan `Peminjaman`. Saat dilakukan pencarian laporan transaksi, query terasa sangat lambat karena tidak ada hubungan resmi antar tabel. Pendekatan perancangan SQL manakah yang paling efektif?',
      options: [
        'Menambahkan Primary Key pada `Anggota`, Foreign Key pada `Peminjaman`, lalu menggunakan query `INNER JOIN` saat mengambil data transaksi.',
        'Menggabungkan seluruh kolom tabel `Anggota` dan `Peminjaman` menjadi satu tabel tunggal tanpa Primary Key.',
        'Menghapus tabel `Peminjaman` dan mencatat seluruh histori peminjaman ke dalam file teks terpisah.',
        'Menggunakan perintah DDL `DROP TABLE` setiap kali query mengalami penurunan performa.'
      ],
      correct: 0,
      explanation:
          'Relasi RDBMS dengan Primary Key, Foreign Key, serta query JOIN memungkinkan pemrosesan data relasional terstruktur dan cepat.',
      level: 'HOTS',
    ),
    Question(
      id: 'post_hots_q4',
      testId: 'post_1',
      moduleId: 'm4',
      prompt:
          '4. Pengguna mengeluhkan bahwa tombol "Beli Sekarang" pada sebuah situs toko online tidak merespons ketika diklik, serta tampilannya berantakan saat dibuka melalui layar smartphone. Solusi Front-End manakah yang paling tepat?',
      options: [
        'Memperbaiki Event Listener JavaScript pada DOM untuk menangani event klik, dan menerapkan Media Queries CSS3 untuk layout responsif.',
        'Mengganti seluruh kode HTML5 dengan dokumen PDF agar tampilan di smartphone selalu konsisten.',
        'Menghapus file CSS3 dan JavaScript, lalu mengandalkan elemen teks HTML biasa saja.',
        'Mengubah warna background tombol menjadi merah tanpa memeriksa struktur DOM dan CSS layout.'
      ],
      correct: 0,
      explanation:
          'Aksesibilitas tombol membutuhkan Event Handling DOM JavaScript, sedangkan kompatibilitas layar seluler ditangani oleh CSS3 responsive layout.',
      level: 'HOTS',
    ),
    Question(
      id: 'post_hots_q5',
      testId: 'post_1',
      moduleId: 'm5',
      prompt:
          '5. Aplikasi mobile finansial memerlukan komunikasi data yang aman dengan server back-end. Setiap kali pengguna melakukan request data profil, server harus memastikan pengguna telah login tanpa perlu menyimpan session di server. Arsitektur Back-End & API manakah yang sesuai?',
      options: [
        'RESTful API dengan metode HTTP GET yang dilengkapi dengan otentikasi stateless menggunakan JSON Web Token (JWT) pada header request.',
        'Membuat database lokal di dalam HP pengguna agar tidak perlu menggunakan REST API dan HTTP method.',
        'Menggunakan metode HTTP DELETE untuk mengirim data kredensial login pengguna ke server.',
        'Mengirimkan kata sandi secara langsung dalam format teks biasa melalui query parameter URL.'
      ],
      correct: 0,
      explanation:
          'REST API stateless memanfaatkan otentikasi JWT token untuk memverifikasi hak akses pengguna secara aman pada setiap permintaan HTTP.',
      level: 'HOTS',
    ),
  ];

  static const Map<String, String> postQuestionHints = {
    'post_hots_q1': 'Hint Soal 1: Fokus pada pemecahan masalah besar menjadi bagian-bagian kecil (modul pencarian vs transaksi) agar tidak saling membebani.',
    'post_hots_q2': 'Hint Soal 2: Ingat pilar OOP yang bertugas membungkus dan melindungi data sensitif (private) agar tidak diakses sembarangan.',
    'post_hots_q3': 'Hint Soal 3: Kunci tamu yang menjadi penghubung dari tabel anak ke kunci utama tabel induk.',
    'post_hots_q4': 'Hint Soal 4: Periksa mekanisme penangkap klik pada DOM JavaScript serta aturan CSS3 untuk layar kecil.',
    'post_hots_q5': 'Hint Soal 5: Gunakan arsitektur API stateless dengan token otentikasi pada header HTTP.',
  };

  String hintForPostQuestion(Question q, int index) {
    if (postQuestionHints.containsKey(q.id)) {
      return postQuestionHints[q.id]!;
    }
    const fallbackHints = [
      'Hint: Pecah masalah sistem menjadi modul kecil yang terisolasi.',
      'Hint: Perhatikan pilar OOP yang mengatur hak akses (private/public) pada atribut.',
      'Hint: Identifikasi kolom penghubung relasi antar dua tabel database.',
      'Hint: Pilih teknik tata letak responsif yang otomatis menyesuaikan ukuran layar.',
      'Hint: Periksa mekanisme otentikasi token stateless pada RESTful API.',
    ];
    return fallbackHints[index % fallbackHints.length];
  }

  // Teacher & Admin Data
  ProfileList students = [];
  ProfileList allUsers = [];
  AttemptList allAttempts = [];
  ProgressList allProgress = [];
  Map<String, int> bpByUser = {};
  Map<String, int> streakByUser = {};

  bool get isAdmin => profile?.role == 'admin';
  bool get isTeacher => profile?.isTeacher ?? false;
  bool get isStudent => profile != null && !profile!.isTeacher && !isAdmin;

  String _storageKey(String uid) => 'codigoo_user_state_$uid';

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  bool _isValidUuid(String val) => _uuidPattern.hasMatch(val.trim());

  int _computeWindowStreak(Iterable<String> dayStrings) {
    final visible = visibleWeekDays.map((d) => fmtDate(d)).toSet();
    final matched = dayStrings.where((d) => visible.contains(d)).toSet().length;
    return matched > 0 ? matched : 1;
  }

  void _registerWindowCloseSync() {
    if (_unloadListenerRegistered) return;
    _unloadListenerRegistered = true;
    try {
      html.window.onBeforeUnload.listen((_) {
        _persistUserState();
        if (isStudent) {
          _syncStudentToCloud();
        }
      });
    } catch (_) {}
  }

  Future<void> _saveActiveSessionMarker() async {
    final p = profile;
    if (p == null) return;
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString(
        _activeSessionKey,
        jsonEncode({
          'id': p.id,
          'role': p.role,
          'full_name': p.fullName,
          'email': p.email,
          'school': p.school,
          'class_name': p.className,
          'subjects': p.subjects,
          'streak': p.streak,
          'longest': p.longest,
        }),
      );
    } catch (_) {}
  }

  Future<void> _clearActiveSessionMarker() async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.remove(_activeSessionKey);
    } catch (_) {}
  }

  async.Future<void> _persistUserState() async {
    final uid = profile?.id ?? '';
    if (uid.isEmpty || !isStudent) return;
    try {
      final sp = await SharedPreferences.getInstance();
      final payload = {
        'done': done.toList(),
        'bp': bp,
        'streak': userStreak,
        'hintTokens': hintTokens,
        'preRewardClaimed': preRewardClaimed,
        'postRewardClaimed': postRewardClaimed,
        'streakBonusClaimed': streakBonusClaimed,
        'redeemedRemedials': redeemedRemedials.toList(),
        'activeRemedialTestId': activeRemedialTestId,
        'streakDays': streakDays.toList(),
        'attempts': [
          for (final a in attempts)
            {
              'id': a.id,
              'user_id': uid,
              'test_id': a.testId,
              'kind': a.kind,
              'score': a.score,
              'correct': a.correct,
              'total': a.total,
              'is_remedial': a.isRemedial,
              'created_at': (a.createdAt ?? DateTime.now()).toIso8601String(),
              'answers': a.answers,
            }
        ],
      };
      await sp.setString(_storageKey(uid), jsonEncode(payload));
    } catch (_) {}
  }

  async.Future<void> _restoreUserState(String uid) async {
    if (uid.isEmpty) return;
    try {
      final sp = await SharedPreferences.getInstance();
      final raw = sp.getString(_storageKey(uid));
      if (raw == null || raw.isEmpty) return;
      final data = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final savedDone = (data['done'] as List? ?? []).map((e) => e.toString()).toSet();
      done.addAll(savedDone);
      final savedBp = (data['bp'] as num?)?.toInt() ?? 0;
      if (savedBp > bp) bp = savedBp.clamp(0, maxJarBp);
      hintTokens = (data['hintTokens'] as num?)?.toInt() ?? hintTokens;
      preRewardClaimed = data['preRewardClaimed'] == true || preRewardClaimed;
      postRewardClaimed = data['postRewardClaimed'] == true || postRewardClaimed;
      streakBonusClaimed = data['streakBonusClaimed'] == true || streakBonusClaimed;
      final rem = (data['redeemedRemedials'] as List? ?? []).map((e) => e.toString()).toSet();
      redeemedRemedials.addAll(rem);
      activeRemedialTestId = data['activeRemedialTestId']?.toString() ?? activeRemedialTestId;
      final sDays = (data['streakDays'] as List? ?? []).map((e) => e.toString()).toSet();
      streakDays.addAll(sDays);
      final savedAttempts = (data['attempts'] as List? ?? [])
          .map((e) => Attempt.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (savedAttempts.isNotEmpty) {
        for (final sa in savedAttempts) {
          if (!attempts.any((x) => x.id == sa.id)) {
            attempts.add(sa);
          }
        }
        if (attempts.any((a) => a.kind == 'pre')) preRewardClaimed = true;
        if (attempts.any((a) => a.kind == 'post')) postRewardClaimed = true;
      }
    } catch (_) {}
  }

  String _resolveCloudTestId(String kind, String fallbackId) {
    if (_isValidUuid(fallbackId)) return fallbackId;
    final found = tests.firstWhereOrNull((t) => t.kind == kind && _isValidUuid(t.id));
    return found?.id ?? '';
  }

  String _resolveCloudModuleId(String rawMid) {
    if (_isValidUuid(rawMid)) return rawMid;
    final idxMap = {
      'm1': 0,
      'dasar_pemrograman': 0,
      'm2': 1,
      'oop_pemrograman': 1,
      'm3': 2,
      'basis_data': 2,
      'm4': 3,
      'frontend_web': 3,
      'm5': 4,
      'backend_web': 4,
    };
    final pos = idxMap[rawMid];
    if (pos != null && pos < modules.length && _isValidUuid(modules[pos].id)) {
      return modules[pos].id;
    }
    final byTitle = modules.firstWhereOrNull((m) => m.id == rawMid && _isValidUuid(m.id));
    return byTitle?.id ?? '';
  }

  async.Future<void> _syncBpToCloud(String uid, int targetBp) async {
    if (uid.isEmpty) return;
    try {
      final rows = await Repo.sb.from('bp_log').select('amount').eq('user_id', uid);
      int currentSum = 0;
      for (final r in (rows as List)) {
        currentSum += (r['amount'] as num?)?.toInt() ?? 0;
      }
      final diff = targetBp - currentSum;
      if (diff != 0) {
        await Repo.sb.from('bp_log').insert({
          'user_id': uid,
          'amount': diff,
          'reason': diff > 0 ? 'Sync BP Siswa' : 'Penukaran BP',
        });
      }
    } catch (_) {}
  }

  async.Future<void> _syncStudentToCloud() async {
    final uid = profile?.id ?? '';
    if (uid.isEmpty || !isStudent) return;
    try {
      await Repo.sb.from('profiles').upsert({
        'id': uid,
        'role': 'student',
        'full_name': profile?.fullName ?? 'Siswa RPL',
        'email': profile?.email ?? '',
        'streak': userStreak,
        'longest_streak': bestStreak,
        'class_name': (profile?.className.isEmpty ?? true) ? 'RPL' : profile!.className,
      });
    } catch (_) {
      try {
        await Repo.sb.from('profiles').update({
          'streak': userStreak,
        }).eq('id', uid);
      } catch (_) {}
    }

    // Simpan hari streak hari ini ke database agar langsung terbaca Guru & Admin
    final todayStr = fmtDate(DateTime.now());
    try {
      await Repo.sb.from('streaks').upsert({'user_id': uid, 'day': todayStr});
    } catch (_) {}
    try {
      await Repo.sb.from('streak_days').upsert({'user_id': uid, 'day': todayStr});
    } catch (_) {}

    await _syncBpToCloud(uid, bp);

    if (modules.isEmpty) {
      try {
        modules = await Repo.modules();
      } catch (_) {}
    }
    for (final mid in done) {
      final cloudMid = _resolveCloudModuleId(mid);
      if (cloudMid.isEmpty) continue;
      try {
        await Repo.completeModule(cloudMid);
      } catch (_) {
        try {
          await Repo.sb.from('material_progress').upsert(
            {'user_id': uid, 'material_id': cloudMid},
            onConflict: 'user_id,material_id',
          );
        } catch (_) {}
      }
    }

    if (tests.isEmpty) {
      try {
        tests = await Repo.tests();
      } catch (_) {}
    }
    for (final a in attempts) {
      final cloudTestId = _resolveCloudTestId(a.kind, a.testId);
      if (cloudTestId.isEmpty) continue;
      try {
        final existing = await Repo.sb
            .from('attempts')
            .select('id')
            .eq('user_id', uid)
            .eq('test_id', cloudTestId)
            .eq('score', a.score)
            .limit(1);
        if ((existing as List).isEmpty) {
          await Repo.sb.from('attempts').insert({
            'user_id': uid,
            'test_id': cloudTestId,
            'kind': a.kind,
            'score': a.score,
            'correct': a.correct,
            'total': a.total,
            'is_remedial': a.isRemedial,
          });
        }
      } catch (_) {}
    }
  }

  async.Future<ProgressList> _loadAllCachedStudentStates() async {
    final ProgressList out = [];
    try {
      final sp = await SharedPreferences.getInstance();
      for (final k in sp.getKeys()) {
        if (k.startsWith('codigoo_user_state_')) {
          final uid = k.replaceFirst('codigoo_user_state_', '');
          final raw = sp.getString(k);
          if (raw != null && raw.isNotEmpty) {
            final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
            map['uid'] = uid;
            out.add(map);
          }
        }
      }
    } catch (_) {}
    return out;
  }

  List<DateTime> get visibleWeekDays {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [for (int i = 6; i >= 0; i--) today.subtract(Duration(days: i))];
  }

  int get userStreak {
    if (streakDays.isEmpty) return 1;
    return _computeWindowStreak(streakDays);
  }

  int get consecutiveStreak {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (streakDays.isEmpty) return 1;
    int count = 0;
    DateTime cursor = today;
    while (streakDays.contains(fmtDate(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count > 0 ? count : 1;
  }

  int get bestStreak => userStreak;
  double get streakMultiplier => 1.0;

  void addBp(int baseAmount) {
    int calculatedBp = (baseAmount * streakMultiplier).round();
    bp = (bp + calculatedBp).clamp(0, maxJarBp);
    _persistUserState();
    final uid = profile?.id ?? '';
    if (uid.isNotEmpty && isStudent) {
      _syncBpToCloud(uid, bp);
    }
    notifyListeners();
  }

  void markModuleDone(String id) {
    if (!done.contains(id)) {
      done.add(id);
      addBp(15);
      _persistUserState();
      _syncStudentToCloud();
    }
  }

  void recordAttempt(Attempt a) {
    final withUid = Attempt(
      id: a.id,
      userId: a.userId.isNotEmpty ? a.userId : (profile?.id ?? ''),
      testId: a.testId,
      kind: a.kind,
      score: a.score,
      correct: a.correct,
      total: a.total,
      isRemedial: a.isRemedial,
      createdAt: a.createdAt ?? DateTime.now(),
      answers: a.answers,
    );
    if (withUid.kind == 'pre') {
      attempts.removeWhere((x) => x.kind == 'pre' || x.testId.contains('pre'));
      attempts.add(withUid);
      if (!preRewardClaimed) {
        preRewardClaimed = true;
        addBp(25);
      }
    } else if (withUid.kind == 'post') {
      attempts.add(withUid);
      if (!postRewardClaimed) {
        postRewardClaimed = true;
        addBp(40);
      }
      if (activeRemedialTestId == withUid.testId) {
        activeRemedialTestId = null;
      }
    } else {
      attempts.add(withUid);
    }
    _persistUserState();
    _syncStudentToCloud();
    notifyListeners();
  }

  void adminSaveUser(Profile user) {
    allUsers.removeWhere((u) => u.id == user.id);
    allUsers.add(user);
    students = allUsers.where((u) => u.role == 'student').toList();
    notifyListeners();
  }

  void adminDeleteUser(String userId) {
    allUsers.removeWhere((u) => u.id == userId);
    students = allUsers.where((u) => u.role == 'student').toList();
    notifyListeners();
  }

  async.Future<void> loadDemoFallback() async {
    if (profile == null) return;
    _registerWindowCloseSync();
    await _saveActiveSessionMarker();
    if (isStudent) {
      await _restoreUserState(profile!.id);
      streakDays.add(fmtDate(DateTime.now()));
      loginStreakCount = userStreak;
      streakPending = true;
      await _persistUserState();
      await _syncStudentToCloud();
    }
    await refresh();
    notifyListeners();
  }

  async.Future<void> init() async {
    _registerWindowCloseSync();
    try {
      if (Repo.sb.auth.currentSession != null) {
        await loadAll();
      } else {
        // Pulihkan sesi akun demo apabila Chrome sebelumnya ditutup tanpa klik Logout
        final sp = await SharedPreferences.getInstance();
        final rawSession = sp.getString(_activeSessionKey);
        if (rawSession != null && rawSession.isNotEmpty) {
          final map = Map<String, dynamic>.from(jsonDecode(rawSession) as Map);
          profile = Profile.fromMap(map);
          await loadDemoFallback();
        }
      }
    } catch (e) {
      loadError = cleanError(e);
    }
    ready = true;
    notifyListeners();
  }

  async.Future<void> afterAuth(String expectedRole) async {
    final p = await Repo.myProfile();
    if (p == null) {
      await Repo.signOut();
      throw 'Profile not found.';
    }
    if (p.role != expectedRole) {
      await Repo.signOut();
      throw 'Role account mismatched.';
    }
    await loadAll();
  }

  async.Future<void> loadAll() async {
    profile = await Repo.myProfile();
    if (profile == null) return;
    loadError = null;
    _registerWindowCloseSync();
    await _saveActiveSessionMarker();

    if (isStudent) {
      await _restoreUserState(profile!.id);
      try {
        await Repo.touchStreak();
        final serverDays = await Repo.streakDays();
        streakDays.addAll(serverDays);
      } catch (_) {}
      streakDays.add(fmtDate(DateTime.now()));
      loginStreakCount = userStreak;
      streakPending = true;
      profile = Profile(
        id: profile!.id,
        role: profile!.role,
        fullName: profile!.fullName,
        email: profile!.email,
        school: profile!.school,
        className: profile!.className.isEmpty ? 'RPL' : profile!.className,
        subjects: profile!.subjects,
        streak: userStreak,
        longest: bestStreak,
      );
    }
    await refresh();
    if (isStudent) {
      if (consecutiveStreak >= 3 && !streakBonusClaimed) {
        streakBonusClaimed = true;
        bp = (bp + 10).clamp(0, maxJarBp);
      }
      await _persistUserState();
      await _syncStudentToCloud();
    }
    notifyListeners();
  }

  async.Future<void> refresh() async {
    try {
      final cloudModules = await Repo.modules();
      if (cloudModules.isNotEmpty) {
        modules = cloudModules;
      } else if (modules.isEmpty) {
        modules = getDefaultModules();
      }
      tests = await Repo.tests();
      if (isStudent) {
        try {
          final completedModules = await Repo.completed();
          if (completedModules.isNotEmpty) {
            done.addAll(completedModules);
          }
        } catch (_) {}
        try {
          final serverAttempts = await Repo.myAttempts();
          if (serverAttempts.isNotEmpty) {
            for (final sa in serverAttempts) {
              if (!attempts.any((x) => x.id == sa.id)) {
                attempts.add(sa);
              }
            }
            if (attempts.any((a) => a.kind == 'pre')) preRewardClaimed = true;
            if (attempts.any((a) => a.kind == 'post')) postRewardClaimed = true;
          }
        } catch (_) {}
        try {
          final serverBp = await Repo.bpBalance();
          if (serverBp > bp) {
            bp = serverBp.clamp(0, maxJarBp);
          }
        } catch (_) {}
        try {
          ticket = await Repo.activeTicket();
        } catch (_) {}
        await _persistUserState();
      } else if (isTeacher || isAdmin) {
        try {
          final r = await Repo.sb.from('profiles').select().order('full_name');
          final fetchedAll = (r as List)
              .map((e) => Profile.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList();
          if (fetchedAll.isNotEmpty) {
            allUsers = fetchedAll;
            students = fetchedAll.where((u) => u.role == 'student').toList();
          } else {
            students = await Repo.students();
          }
        } catch (_) {
          try {
            students = await Repo.students();
          } catch (_) {}
        }
        try {
          allAttempts = await Repo.allAttempts();
        } catch (_) {}
        try {
          allProgress = await Repo.allProgress();
        } catch (_) {}
        try {
          final bpRows = await Repo.allBp();
          final map = <String, int>{};
          for (final r in bpRows) {
            final uid = (r['user_id'] ?? '').toString();
            final amt = (r['amount'] as num?)?.toInt() ?? 0;
            if (uid.isNotEmpty) {
              map[uid] = (map[uid] ?? 0) + amt;
            }
          }
          bpByUser = map;
        } catch (_) {}

        // Sinkronkan Bank Soal dari Supabase agar soal tambahan Guru langsung tampil di Admin & Siswa
        try {
          final preT = tests.firstWhereOrNull((t) => t.kind == 'pre');
          if (preT != null) {
            final qPre = await Repo.questions(preT.id);
            if (qPre.isNotEmpty) {
              defaultPreBank
                ..clear()
                ..addAll(qPre);
            }
          }
          final postT = tests.firstWhereOrNull((t) => t.kind == 'post');
          if (postT != null) {
            final qPost = await Repo.questions(postT.id);
            if (qPost.isNotEmpty) {
              defaultPostBank
                ..clear()
                ..addAll(qPost);
            }
          }
        } catch (_) {}

        final byUserStreakDays = <String, Set<String>>{};
        try {
          final sRows = await Repo.sb.from('streaks').select('user_id, day');
          for (final r in (sRows as List)) {
            final uid = (r['user_id'] ?? '').toString();
            final day = (r['day'] ?? '').toString();
            if (uid.isNotEmpty && day.isNotEmpty) {
              byUserStreakDays.putIfAbsent(uid, () => <String>{}).add(day);
            }
          }
        } catch (_) {}
        try {
          final sdRows = await Repo.sb.from('streak_days').select('user_id, day').limit(5000);
          for (final r in (sdRows as List)) {
            final uid = (r['user_id'] ?? '').toString();
            final day = (r['day'] ?? '').toString();
            if (uid.isNotEmpty && day.isNotEmpty) {
              byUserStreakDays.putIfAbsent(uid, () => <String>{}).add(day);
            }
          }
        } catch (_) {}

        final cachedStates = await _loadAllCachedStudentStates();
        for (final cs in cachedStates) {
          final uid = cs['uid']?.toString() ?? '';
          if (uid.isEmpty) continue;
          final cDone = (cs['done'] as List? ?? []).map((e) => e.toString());
          for (final mid in cDone) {
            final exists = allProgress.any(
              (row) => row['user_id']?.toString() == uid && row['material_id']?.toString() == mid,
            );
            if (!exists) {
              allProgress.add({'user_id': uid, 'material_id': mid});
            }
          }
          final cAttempts = (cs['attempts'] as List? ?? [])
              .map((e) => Attempt.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList();
          for (final ca in cAttempts) {
            if (!allAttempts.any((x) => x.id == ca.id)) {
              allAttempts.add(ca);
            }
          }
          final cBp = (cs['bp'] as num?)?.toInt() ?? 0;
          if (cBp > (bpByUser[uid] ?? 0)) {
            bpByUser[uid] = cBp;
          }
          final cDays = (cs['streakDays'] as List? ?? []).map((e) => e.toString());
          if (cDays.isNotEmpty) {
            byUserStreakDays.putIfAbsent(uid, () => <String>{}).addAll(cDays);
          }
        }

        final newStreakMap = <String, int>{};
        byUserStreakDays.forEach((uid, daySet) {
          newStreakMap[uid] = _computeWindowStreak(daySet);
        });
        for (final s in students) {
          if (!newStreakMap.containsKey(s.id)) {
            newStreakMap[s.id] = s.streak > 0 ? s.streak.clamp(1, 7) : 1;
          }
        }
        streakByUser = newStreakMap;

        students = [
          for (final s in students)
            Profile(
              id: s.id,
              role: s.role,
              fullName: s.fullName,
              email: s.email,
              school: s.school,
              className: s.className.isEmpty ? 'RPL' : s.className,
              subjects: s.subjects,
              streak: streakByUser[s.id] ?? (s.streak > 0 ? s.streak : 1),
              longest: streakByUser[s.id] ?? (s.longest > 0 ? s.longest : 1),
            ),
        ];

        final mergedUsers = <String, Profile>{
          for (final u in allUsers)
            u.id: u.role == 'student'
                ? Profile(
                    id: u.id,
                    role: u.role,
                    fullName: u.fullName,
                    email: u.email,
                    school: u.school,
                    className: u.className.isEmpty ? 'RPL' : u.className,
                    subjects: u.subjects,
                    streak: streakByUser[u.id] ?? (u.streak > 0 ? u.streak : 1),
                    longest: streakByUser[u.id] ?? (u.longest > 0 ? u.longest : 1),
                  )
                : u,
          for (final s in students) s.id: s,
          if (profile != null) profile!.id: profile!,
        };
        allUsers = mergedUsers.values.toList()
          ..sort((a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));
      }
      loadError = null;
    } catch (e) {
      loadError = 'Could not load data: ${cleanError(e)}';
    }
    notifyListeners();
  }

  async.Future<void> reloadProfile() async {
    profile = await Repo.myProfile();
    await _saveActiveSessionMarker();
    notifyListeners();
  }

  async.Future<void> logout() async {
    await _persistUserState();
    await _syncStudentToCloud();
    await _clearActiveSessionMarker();
    try {
      await Repo.signOut();
    } catch (_) {}
    profile = null;
    modules = [];
    done = {};
    attempts = [];
    students = [];
    allUsers = [];
    allAttempts = [];
    allProgress = [];
    bpByUser = {};
    streakByUser = {};
    streakDays = {};
    redeemedRemedials.clear();
    revealedHints.clear();
    activeRemedialTestId = null;
    streakBonusClaimed = false;
    preRewardClaimed = false;
    postRewardClaimed = false;
    bp = 0;
    hintTokens = 0;
    streakPending = false;
    notifyListeners();
  }

  void toggleDark(bool v) {
    dark = v;
    notifyListeners();
  }

  double get progress => modules.isEmpty
      ? 0
      : done.where((id) => modules.any((m) => m.id == id)).length / modules.length;

  int get doneCount => done.length;
  int get jar => bp.clamp(0, maxJarBp);
  TestInfo? get preTest => tests.firstWhereOrNull((t) => t.kind == 'pre');
  TestList get postTests => tests.where((t) => t.kind == 'post').toList();
  TestInfo? testById(String id) => tests.firstWhereOrNull((t) => t.id == id);

  int? bestScore(String testId) {
    final l = attempts
        .where((a) => a.testId == testId || a.kind == 'post')
        .map((a) => a.score)
        .toList();
    if (l.isEmpty) return null;
    return l.last;
  }

  int? get preScore {
    final l = attempts
        .where((a) => a.kind == 'pre' || a.testId.contains('pre'))
        .map((a) => a.score)
        .toList();
    if (l.isEmpty) return null;
    return l.last;
  }

  int? get latestPostScore {
    final l = attempts
        .where((a) => a.kind == 'post' || a.testId.contains('post'))
        .toList();
    if (l.isEmpty) return null;
    return l.last.score;
  }

  int get stars {
    int count = 0;
    if (preScore == 100) count += 1;
    final postSc = latestPostScore;
    if (postSc != null && postSc == 100) count += 1;
    return count;
  }

  double? get postAvg {
    final latest = latestPostScore;
    return latest?.toDouble();
  }

  bool redeemRemedialTicketFor(String testId) {
    if (redeemedRemedials.contains(testId)) return false;
    if (bp >= 100) {
      bp -= 100;
      redeemedRemedials.add(testId);
      activeRemedialTestId = testId;
      _persistUserState();
      final uid = profile?.id ?? '';
      if (uid.isNotEmpty) _syncBpToCloud(uid, bp);
      notifyListeners();
      return true;
    }
    return false;
  }

  bool redeemRemedialAndHintFor(String testId) {
    if (redeemedRemedials.contains(testId)) return false;
    if (bp >= 150) {
      bp -= 150;
      hintTokens = 5;
      revealedHints.clear();
      redeemedRemedials.add(testId);
      activeRemedialTestId = testId;
      _persistUserState();
      final uid = profile?.id ?? '';
      if (uid.isNotEmpty) _syncBpToCloud(uid, bp);
      notifyListeners();
      return true;
    }
    return false;
  }

  bool revealHintForQuestion(String questionId) {
    if (revealedHints.contains(questionId)) return true;
    if (hintTokens > 0) {
      hintTokens--;
      revealedHints.add(questionId);
      _persistUserState();
      notifyListeners();
      return true;
    }
    return false;
  }

  StudentStats statsFor(Profile p) {
    final totalMods = modules.isNotEmpty ? modules.length : 5;
    final validModIds = modules.map((m) => m.id).toSet();
    final userCompletedIds = allProgress
        .where((row) => row['user_id']?.toString() == p.id)
        .map((row) => row['material_id']?.toString() ?? '')
        .where((mid) => mid.isNotEmpty && (validModIds.isEmpty || validModIds.contains(mid)))
        .toSet();
    final completedCount = userCompletedIds.length.clamp(0, totalMods);
    final userAttempts = allAttempts.where((a) => a.userId == p.id).toList();
    final preList = userAttempts
        .where((a) => a.kind == 'pre' || a.testId.toLowerCase().contains('pre'))
        .toList();
    final int? pre = preList.isEmpty ? null : preList.last.score;
    final postList = userAttempts
        .where((a) => a.kind == 'post' || a.testId.toLowerCase().contains('post'))
        .toList();
    final best = <String, int>{};
    for (final a in postList) {
      final prev = best[a.testId];
      if (prev == null || a.score > prev) {
        best[a.testId] = a.score;
      }
    }
    final double? postAvgVal = postList.isEmpty
        ? null
        : postList.map((a) => a.score).reduce((a, b) => a + b) / postList.length;
    final starCount = (pre == 100 ? 1 : 0) + (postList.any((a) => a.score == 100) ? 1 : 0);
    final rawBp = bpByUser[p.id];
    final computedBp = (completedCount * 15) + (pre != null ? 25 : 0) + (postList.isNotEmpty ? 40 : 0);
    final userBp = (rawBp != null && rawBp > 0 ? rawBp : computedBp).clamp(0, maxJarBp);
    final effectiveStreak = streakByUser[p.id] ?? (p.streak > 0 ? p.streak : 1);
    final effectiveProfile = Profile(
      id: p.id,
      role: p.role,
      fullName: p.fullName,
      email: p.email,
      school: p.school,
      className: p.className.isEmpty ? 'RPL' : p.className,
      subjects: p.subjects,
      streak: effectiveStreak,
      longest: effectiveStreak > p.longest ? effectiveStreak : p.longest,
    );
    return StudentStats(
      effectiveProfile,
      completedCount,
      totalMods,
      pre,
      postAvgVal,
      userBp,
      starCount,
      {},
      best,
    );
  }
}

final AppState app = AppState();