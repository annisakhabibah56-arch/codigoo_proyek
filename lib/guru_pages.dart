// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:convert';
import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'app_state.dart';
import 'data.dart';
import 'media.dart';
import 'repo.dart';
import 'theme.dart';
import 'widgets.dart';

bool get _isEn => langNotifier.value == 'en';

class _SharedStorage {
  static const _kModules = 'codigoo_shared_modules_v1';
  static const _kPreBank = 'codigoo_shared_pre_bank_v1';
  static const _kPostBank = 'codigoo_shared_post_bank_v1';

  static void saveModules(List<Module> list) {
    try {
      final raw = jsonEncode([
        for (final m in list)
          {
            'id': m.id,
            'position': m.position,
            'code': m.code,
            'title': m.title,
            'topics': m.topics,
            'content': m.content,
            'videoUrl': m.videoUrl,
            'pdfUrl': m.pdfUrl,
          }
      ]);
      html.window.localStorage[_kModules] = raw;
    } catch (_) {}
  }

  static List<Module>? loadModules() {
    try {
      final raw = html.window.localStorage[_kModules];
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw) as List;
      return [
        for (final item in decoded)
          Module(
            id: (item['id'] ?? '').toString(),
            position: (item['position'] as num?)?.toInt() ?? 0,
            code: (item['code'] ?? '').toString(),
            title: (item['title'] ?? '').toString(),
            topics: (item['topics'] ?? '').toString(),
            content: (item['content'] ?? '').toString(),
            videoUrl: (item['videoUrl'] ?? '').toString(),
            pdfUrl: (item['pdfUrl'] ?? '').toString(),
          )
      ];
    } catch (_) {
      return null;
    }
  }

  static void saveQuestions(String kind, List<Question> list) {
    try {
      final key = kind == 'pre' ? _kPreBank : _kPostBank;
      final raw = jsonEncode([
        for (final q in list)
          {
            'id': q.id,
            'testId': q.testId,
            'moduleId': q.moduleId,
            'position': q.position,
            'prompt': q.prompt,
            'options': q.options,
            'correct': q.correct,
            'explanation': q.explanation,
            'level': q.level,
          }
      ]);
      html.window.localStorage[key] = raw;
    } catch (_) {}
  }

  static List<Question>? loadQuestions(String kind) {
    try {
      final key = kind == 'pre' ? _kPreBank : _kPostBank;
      final raw = html.window.localStorage[key];
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw) as List;
      return [
        for (final item in decoded)
          Question(
            id: (item['id'] ?? '').toString(),
            testId: (item['testId'] ?? '').toString(),
            moduleId: (item['moduleId'] ?? '').toString(),
            position: (item['position'] as num?)?.toInt() ?? 0,
            prompt: (item['prompt'] ?? '').toString(),
            options: List<String>.from((item['options'] as List?) ?? const []),
            correct: (item['correct'] as num?)?.toInt() ?? 0,
            explanation: (item['explanation'] ?? '').toString(),
            level: (item['level'] ?? 'HOTS').toString(),
          )
      ];
    } catch (_) {
      return null;
    }
  }
}

const _builtinModules = [
  {
    'id': 'dasar_pemrograman',
    'titleId': 'Logika Pemrograman & Algoritma',
    'titleEn': 'Programming Logic & Algorithms',
    'topicsId': 'Computational Thinking, Algoritma, Flowchart, Pseudocode, Tipe Data, Variable',
    'topicsEn': 'Computational Thinking, Algorithms, Flowchart, Pseudocode, Data Types, Variables',
    'video': 'https://youtu.be/60K7zxIjHQo?si=Hd4q3Te42XjmGzyT',
    'contentId': '''
### 1. Pengertian Algoritma & Logika Pemrograman
**Algoritma** adalah urutan langkah-langkah logis dan sistematis yang disusun untuk menyelesaikan suatu masalah komputasi secara efektif dan efisien.

### 2. Empat Pilar Computational Thinking
- **Decomposition (Dekomposisi):** Memecah masalah kompleks menjadi sub-masalah kecil yang lebih mudah dikelola.
- **Pattern Recognition (Pengenalan Pola):** Menemukan kesamaan atau pola berulang di antara sub-masalah.
- **Abstraction (Abstraksi):** Menyaring informasi penting dan mengabaikan detail yang tidak relevan.
- **Algorithmic Design (Perancangan Algoritma):** Menyusun langkah penyelesaian secara terurut.

### 3. Struktur Dasar Kontrol Program
1. **Runtunan (Sequence):** Instruksi dijalankan berurutan baris demi baris.
2. **Percabangan (Selection):** Pengambilan keputusan berbasis kondisi (`if-else`, `switch-case`).
3. **Perulangan (Iteration/Looping):** Mengulang blok kode selama kondisi terpenuhi (`for`, `while`, `do-while`).
''',
    'contentEn': '''
### 1. Algorithms & Programming Logic
An **Algorithm** is a logical, step-by-step sequence of instructions designed to solve a computational problem effectively and efficiently.

### 2. Four Pillars of Computational Thinking
- **Decomposition:** Breaking down complex problems into smaller, manageable sub-problems.
- **Pattern Recognition:** Identifying recurring similarities across sub-problems.
- **Abstraction:** Filtering essential details while ignoring irrelevant complexity.
- **Algorithmic Design:** Formulating clear, ordered solution steps.

### 3. Core Control Structures
1. **Sequence:** Instructions execute line by line in order.
2. **Selection:** Conditional branching (`if-else`, `switch-case`).
3. **Iteration (Looping):** Repeating blocks while a condition holds (`for`, `while`, `do-while`).
''',
  },
  {
    'id': 'oop_pemrograman',
    'titleId': 'Pemrograman Berbasis Objek (OOP)',
    'titleEn': 'Object-Oriented Programming (OOP)',
    'topicsId': 'Class, Object, Encapsulation, Inheritance, Polymorphism, Abstraction',
    'topicsEn': 'Class, Object, Encapsulation, Inheritance, Polymorphism, Abstraction',
    'video': 'https://youtu.be/1PjHsUnOkes?si=vVCww69PMg2X7mSC',
    'contentId': '''
### 1. Konsep Class dan Object
- **Class:** Cetak biru (*blueprint*) yang mendefinisikan atribut (data) dan method (perilaku).
- **Object:** Instance nyata yang dibuat berdasarkan definisi sebuah Class.

### 2. Empat Pilar Utama OOP
1. **Encapsulation (Enkapsulasi):** Membungkus data dan method dalam satu kelas serta membatasi akses langsung menggunakan modifier (`private`, `protected`, `public`) beserta *getter/setter*.
2. **Inheritance (Pewarisan):** Kelas anak (*subclass*) mewarisi properti dan perilaku dari kelas induk (*superclass*).
3. **Polymorphism (Polimorfisme):** Kemampuan objek berbeda merespons method yang sama dengan cara berbeda (*overriding* & *overloading*).
4. **Abstraction (Abstraksi):** Menyembunyikan detail implementasi rumit melalui `abstract class` atau `interface`.
''',
    'contentEn': '''
### 1. Class and Object Concepts
- **Class:** A blueprint defining attributes (state) and methods (behavior).
- **Object:** A concrete instance created from a Class.

### 2. Four Core Pillars of OOP
1. **Encapsulation:** Bundling data and methods while restricting direct access via access modifiers (`private`, `protected`, `public`) and getters/setters.
2. **Inheritance:** A subclass inherits properties and methods from a superclass.
3. **Polymorphism:** Different classes responding to the same method interface in distinct ways (*overriding* & *overloading*).
4. **Abstraction:** Hiding complex implementation details using `abstract class` or `interface`.
''',
  },
  {
    'id': 'basis_data',
    'titleId': 'Basis Data Relasional & SQL',
    'titleEn': 'Relational Databases & SQL',
    'topicsId': 'RDBMS, Primary Key, Foreign Key, Normalisasi, DDL, DML, JOIN',
    'topicsEn': 'RDBMS, Primary Key, Foreign Key, Normalization, DDL, DML, JOIN',
    'video': 'https://youtu.be/V02WnfI1PnM?si=HPKwMAXV9x-g7TgA',
    'contentId': '''
### 1. Konsep RDBMS & Relasi Tabel
- **Primary Key (PK):** Kolom unik yang mengidentifikasi setiap baris dalam tabel (tidak boleh `NULL` atau duplikat).
- **Foreign Key (FK):** Kolom penghubung di tabel anak yang merujuk ke Primary Key di tabel induk.

### 2. Kelompok Perintah SQL
- **DDL (Data Definition Language):** `CREATE`, `ALTER`, `DROP` untuk mengelola struktur tabel.
- **DML (Data Manipulation Language):** `SELECT`, `INSERT`, `UPDATE`, `DELETE` untuk mengolah data.
- **JOIN:** Menggabungkan data antar tabel relasional (`INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`).
''',
    'contentEn': '''
### 1. RDBMS & Table Relationships
- **Primary Key (PK):** A unique column identifying every row in a table (cannot be `NULL` or duplicated).
- **Foreign Key (FK):** A referencing column in a child table linking to a Primary Key in a parent table.

### 2. SQL Command Categories
- **DDL (Data Definition Language):** `CREATE`, `ALTER`, `DROP` to define schema structures.
- **DML (Data Manipulation Language):** `SELECT`, `INSERT`, `UPDATE`, `DELETE` to manipulate records.
- **JOIN:** Combining rows across related tables (`INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`).
''',
  },
  {
    'id': 'frontend_web',
    'titleId': 'Pemrograman Web Front-End',
    'titleEn': 'Front-End Web Programming',
    'topicsId': 'HTML5 Semantik, CSS3 Flexbox & Grid, Responsive Layout, JavaScript DOM',
    'topicsEn': 'Semantic HTML5, CSS3 Flexbox & Grid, Responsive Layout, JavaScript DOM',
    'video': 'https://youtu.be/RUTV_5m4VeI?si=-VHSP1JR0BofOTmC',
    'contentId': '''
### 1. Fondasi Web Modern
- **HTML5 Semantik:** Struktur konten bermakna (`<header>`, `<nav>`, `<main>`, `<section>`, `<article>`, `<footer>`).
- **CSS3 Layout:** Mengatur tata letak responsif menggunakan **Flexbox** (`display: flex; flex-wrap: wrap;`) dan **CSS Grid**.

### 2. Interaktivitas JavaScript & DOM
- **DOM Manipulation:** Mengakses dan mengubah elemen HTML secara dinamis menggunakan `document.querySelector()` dan `addEventListener()`.
- **Fetch API:** Mengambil data asinkron dari server menggunakan `async/await`.
''',
    'contentEn': '''
### 1. Modern Web Foundations
- **Semantic HTML5:** Meaningful document structure (`<header>`, `<nav>`, `<main>`, `<section>`, `<article>`, `<footer>`).
- **CSS3 Layout:** Responsive layouts built with **Flexbox** (`display: flex; flex-wrap: wrap;`) and **CSS Grid**.

### 2. JavaScript & DOM Interactivity
- **DOM Manipulation:** Dynamically querying and updating elements via `document.querySelector()` and `addEventListener()`.
- **Fetch API:** Asynchronous server communication using `async/await`.
''',
  },
  {
    'id': 'backend_web',
    'titleId': 'Pengembangan Web Back-End & API',
    'titleEn': 'Back-End Web Development & API',
    'topicsId': 'RESTful API, HTTP Methods, Status Code, JSON, Autentikasi JWT',
    'topicsEn': 'RESTful API, HTTP Methods, Status Codes, JSON, JWT Authentication',
    'video': 'https://youtu.be/vQJJ_K1JbEA?si=dB_Lj0KViN_-vRrR',
    'contentId': '''
### 1. Arsitektur RESTful API
- **GET:** Mengambil data dari server (`200 OK`).
- **POST:** Membuat data/resource baru (`201 Created`).
- **PUT / PATCH:** Memperbarui data yang sudah ada.
- **DELETE:** Menghapus data dari server.

### 2. Keamanan & Autentikasi
- **JWT (JSON Web Token):** Token terenkripsi untuk memverifikasi identitas pengguna pada setiap request API terproteksi.
- **Validasi Input:** Mencegah serangan *SQL Injection* dan *XSS* di sisi server.
''',
    'contentEn': '''
### 1. RESTful API Architecture
- **GET:** Retrieve resources from the server (`200 OK`).
- **POST:** Create a new resource (`201 Created`).
- **PUT / PATCH:** Update an existing resource.
- **DELETE:** Remove a resource from the server.

### 2. Security & Authentication
- **JWT (JSON Web Token):** Signed token used to authenticate requests to protected endpoints.
- **Input Validation:** Preventing *SQL Injection* and *XSS* vulnerabilities on the server.
''',
  },
];

const Map<String, Map<String, dynamic>> _enQuestionTranslations = {
  'pre_q1': {
    'prompt': '1. What is the first phase in the Software Development Life Cycle (SDLC)?',
    'options': ['Requirements Analysis', 'System Design', 'Testing', 'Deployment'],
    'explanation': 'The SDLC begins with gathering and analyzing system requirements.',
  },
  'pre_q2': {
    'prompt': '2. What is the main characteristic of the Waterfall methodology?',
    'options': ['Linear & Sequential', 'Iterative & Flexible', 'Without Documentation', 'Random'],
    'explanation': 'Waterfall follows a strict sequential flow from top to bottom.',
  },
  'pre_q3': {
    'prompt': '3. Which of the following is a primary advantage of the Flutter framework?',
    'options': ['Cross-platform with a single codebase', 'Only runs on Android', 'Requires rewriting code per OS', 'Uses C++ only'],
    'explanation': 'Flutter builds multi-platform apps from a single Dart codebase.',
  },
  'pre_q4': {
    'prompt': '4. Which Flutter widget arranges its children vertically from top to bottom?',
    'options': ['Column', 'Row', 'Stack', 'Container'],
    'explanation': 'Column arranges widgets vertically along the main axis.',
  },
  'pre_q5': {
    'prompt': '5. What is the main function of the `flutter clean` command?',
    'options': ['Deletes the build folder and project cache', 'Deletes all Dart code', 'Installs new libraries', 'Launches the emulator'],
    'explanation': '`flutter clean` removes temporary build artifacts and cached compilation files.',
  },
  'post_hots_q1': {
    'prompt': '1. An e-commerce app crashes during peak transaction traffic. What is the best computational decomposition step?',
    'options': ['Separate search from checkout services & optimize RAM memory', 'Immediately buy new servers without changing code', 'Remove the product search feature', 'Rewrite the entire app in another language'],
    'explanation': 'Decomposition isolates system load into independent, manageable modules.',
  },
  'post_hots_q2': {
    'prompt': '2. In OOP, if a customer balance attribute can be modified freely from outside the class without validation, which pillar is violated?',
    'options': ['Encapsulation', 'Inheritance', 'Polymorphism', 'Abstraction'],
    'explanation': 'Encapsulation protects sensitive state using private modifiers and controlled getters/setters.',
  },
  'post_hots_q3': {
    'prompt': '3. A library database query runs slowly because there are no relationships between tables. What is the most effective SQL solution?',
    'options': ['Add Primary Keys, Foreign Keys, and use INNER JOIN queries', 'Merge all columns into one giant table', 'Delete the borrowing table', 'Run the DROP TABLE command'],
    'explanation': 'Primary Keys and Foreign Keys enforce relational integrity and optimize JOIN queries.',
  },
  'post_hots_q4': {
    'prompt': '4. The "Buy" button does not respond and the layout breaks on smartphone screens. What is the best Front-End fix?',
    'options': ['Fix the JS DOM Event Listener and add CSS3 Media Queries', 'Replace HTML5 with a static PDF', 'Delete the CSS3 and JS files', 'Change the button background color'],
    'explanation': 'JS event listeners handle user interactions while CSS3 Media Queries ensure responsive layouts.',
  },
  'post_hots_q5': {
    'prompt': '5. A financial app requires secure, stateless client-server communication. What is the best API architecture?',
    'options': ['RESTful API with proper HTTP methods & JWT Header authentication', 'Use a local database without an API', 'Use HTTP DELETE for user login', 'Send passwords via URL query parameters'],
    'explanation': 'Stateless REST APIs verify identity per request using signed JWT Authorization headers.',
  },
};

Question _localizeQuestion(Question q) {
  if (!_isEn) return q;
  if (q.id.startsWith('custom_')) return q;
  final trData = _enQuestionTranslations[q.id];
  if (trData != null) {
    return Question(
      id: q.id,
      testId: q.testId,
      moduleId: q.moduleId,
      position: q.position,
      prompt: trData['prompt'] as String,
      options: List<String>.from(trData['options'] as List),
      correct: q.correct,
      explanation: trData['explanation'] as String,
      level: q.level,
    );
  }
  return q;
}

int _builtinOrderIndex(Module m) {
  final idLow = m.id.toLowerCase();
  final titleLow = m.title.toLowerCase();
  if (idLow == 'dasar_pemrograman' || idLow == 'm1' || titleLow.contains('logika') || titleLow.contains('logic')) {
    return 1;
  }
  if (idLow == 'oop_pemrograman' || idLow == 'm2' || titleLow.contains('objek') || titleLow.contains('oop')) {
    return 2;
  }
  if (idLow == 'basis_data' || idLow == 'm3' || titleLow.contains('basis data') || titleLow.contains('database') || titleLow.contains('sql')) {
    return 3;
  }
  if (idLow == 'frontend_web' || idLow == 'm4' || titleLow.contains('front-end') || titleLow.contains('frontend')) {
    return 4;
  }
  if (idLow == 'backend_web' || idLow == 'm5' || titleLow.contains('back-end') || titleLow.contains('backend') || titleLow.contains('api')) {
    return 5;
  }
  return m.position > 0 ? m.position : 999;
}

Map<String, String>? _findBuiltinModule(Module m) {
  if (m.id.startsWith('custom_mod_')) return null;
  for (final b in _builtinModules) {
    if (b['id'] == m.id) return b;
  }
  final cleanTitle = m.title
      .replaceFirst(RegExp(r'^(MOD|Modul|Module)\s*[-_#]?\s*\d+\s*[:—–-]\s*', caseSensitive: false), '')
      .trim()
      .toLowerCase();
  for (final b in _builtinModules) {
    if (b['titleId']!.toLowerCase() == cleanTitle || b['titleEn']!.toLowerCase() == cleanTitle) {
      return b;
    }
  }
  if (cleanTitle.contains('logika') || cleanTitle.contains('algoritma') || cleanTitle.contains('logic')) {
    return _builtinModules[0];
  }
  if (cleanTitle.contains('objek') || cleanTitle.contains('oop')) {
    return _builtinModules[1];
  }
  if (cleanTitle.contains('basis data') || cleanTitle.contains('relational') || cleanTitle.contains('relasional') || cleanTitle.contains('sql')) {
    return _builtinModules[2];
  }
  if (cleanTitle.contains('front-end') || cleanTitle.contains('frontend')) {
    return _builtinModules[3];
  }
  if (cleanTitle.contains('back-end') || cleanTitle.contains('backend') || cleanTitle.contains('api')) {
    return _builtinModules[4];
  }
  return null;
}

String _getModuleYoutubeUrl(Module m) {
  if (m.videoUrl.trim().isNotEmpty) return m.videoUrl.trim();
  if (m.id.startsWith('custom_mod_')) {
    return '';
  }
  final b = _findBuiltinModule(m);
  if (b != null && (b['video'] ?? '').isNotEmpty) return b['video']!;
  return '';
}

String _resolveModuleContent(Module m) {
  final raw = m.content.trim();
  if (m.id.startsWith('custom_mod_')) return raw;
  final isPlaceholder = raw.isEmpty || raw.startsWith('Isi materi ') || raw.length < 30;
  if (!isPlaceholder) return raw;
  final b = _findBuiltinModule(m);
  if (b != null) {
    return _isEn ? b['contentEn']! : b['contentId']!;
  }
  return raw;
}

String _cleanGuruModuleTitle(String raw, [Module? m]) {
  if (m != null && !m.id.startsWith('custom_mod_')) {
    final b = _findBuiltinModule(m);
    if (b != null) {
      return _isEn ? b['titleEn']! : b['titleId']!;
    }
  }
  return raw
      .replaceFirst(RegExp(r'^(MOD|Modul|Module)\s*[-_#]?\s*\d+\s*[:—–-]\s*', caseSensitive: false), '')
      .trim();
}

String _translateGuruTopics(String raw, [Module? m]) {
  if (m != null && m.id.startsWith('custom_mod_')) return raw;
  if (m != null) {
    final b = _findBuiltinModule(m);
    if (b != null && raw.trim().isEmpty) {
      return _isEn ? b['topicsEn']! : b['topicsId']!;
    }
  }
  if (!_isEn) return raw;
  const dict = {
    'Pengenalan': 'Introduction',
    'Dasar-Dasar': 'Fundamentals',
    'Dasar': 'Basics',
    'Konsep': 'Concepts',
    'Algoritma': 'Algorithms',
    'Logika Pemrograman': 'Programming Logic',
    'Logika': 'Logic',
    'Struktur Kontrol': 'Control Structures',
    'Struktur Data': 'Data Structures',
    'Pemrograman Berbasis Objek': 'Object-Oriented Programming',
    'Pemrograman Berorientasi Objek': 'Object-Oriented Programming',
    'Basis Data Relasional': 'Relational Databases',
    'Basis Data Relational': 'Relational Databases',
    'Basis Data': 'Databases',
    'Normalisasi': 'Normalization',
    'Pemrograman Web': 'Web Programming',
    'Pengembangan Web': 'Web Development',
    'Keamanan': 'Security',
    'dan': 'and',
  };
  var out = raw;
  dict.forEach((idWord, enWord) {
    out = out.replaceAll(RegExp(idWord, caseSensitive: false), enWord);
  });
  return out;
}

class TeacherHome extends StatelessWidget {
  final Go go;
  const TeacherHome({super.key, required this.go});

  void _syncSavedStorage() {
    final savedMods = _SharedStorage.loadModules();
    if (savedMods != null && savedMods.isNotEmpty) {
      app.modules = savedMods;
    }
    final savedPre = _SharedStorage.loadQuestions('pre');
    if (savedPre != null) {
      app.defaultPreBank
        ..clear()
        ..addAll(savedPre);
    }
    final savedPost = _SharedStorage.loadQuestions('post');
    if (savedPost != null) {
      app.defaultPostBank
        ..clear()
        ..addAll(savedPost);
    }
  }

  void _showStudentsList(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.groups_rounded, color: kBlue),
          const SizedBox(width: 10),
          Text(
            _isEn ? 'Registered Students List' : 'Daftar Siswa Terdaftar',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ]),
        content: SizedBox(
          width: 520,
          child: app.students.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_isEn ? 'No students registered yet.' : 'Belum ada siswa terdaftar.'),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: app.students.length,
                  itemBuilder: (_, i) {
                    final s = app.students[i];
                    final st = app.statsFor(s);
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: kBlue.withValues(alpha: 0.15),
                        child: Text(
                          s.fullName.isNotEmpty ? s.fullName[0].toUpperCase() : 'S',
                          style: const TextStyle(color: kBlue, fontWeight: FontWeight.w900),
                        ),
                      ),
                      title: Text(
                        s.fullName.isEmpty ? (_isEn ? '(No Name)' : '(Tanpa Nama)') : s.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text('${s.className.isEmpty ? "RPL" : s.className}\n${s.email}'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${_isEn ? "Progress" : "Progres"}: ${(st.progress * 100).round()}%',
                            style: const TextStyle(fontWeight: FontWeight.w800, color: kGreen),
                          ),
                          Text(
                            'BP: ${st.bp} | ${_isEn ? "Stars" : "Bintang"}: ${st.stars}',
                            style: TextStyle(color: muted(context), fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_isEn ? 'Close' : 'Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _syncSavedStorage();
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final stats = [for (final s in app.students) app.statsFor(s)];
        double totalProgressSum = 0.0;
        for (final s in stats) {
          totalProgressSum += s.progress;
        }
        final avgProg = stats.isEmpty ? 0 : ((totalProgressSum / stats.length) * 100).round();
        final firstName = app.profile?.firstName ?? (_isEn ? 'Teacher' : 'Guru');
        final modCount = app.modules.isNotEmpty ? app.modules.length : _builtinModules.length;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            _isEn ? 'Welcome, $firstName!' : 'Selamat datang, $firstName!',
            subtitle: _isEn
                ? 'Monitor student progress and manage learning materials and Pre/Post Test question banks.'
                : 'Pantau progres siswa dan kelola materi serta bank soal Pre/Post Test.',
          ),
          RGrid(cols: 3, children: [
            InkWell(
              onTap: () => _showStudentsList(context),
              borderRadius: BorderRadius.circular(16),
              child: StatTile(
                _isEn ? 'Students (Click Details)' : 'Siswa (Klik Detail)',
                '${stats.length}',
                Icons.groups_rounded,
                const Color(0xFF8B5CF6),
              ),
            ),
            StatTile(_isEn ? 'Avg. progress' : 'Rata-rata progres', '$avgProg%', Icons.trending_up_rounded, kGreen),
            StatTile(_isEn ? 'Modules' : 'Modul', '$modCount', Icons.menu_book_rounded, kBlue),
          ]),
          const SizedBox(height: 16),
          RGrid(cols: 3, children: [
            ActionCard(
              icon: Icons.bar_chart_rounded,
              color: kBlue,
              title: _isEn ? 'Reports' : 'Laporan',
              sub: _isEn ? 'Analyze student scores & progress' : 'Analisis nilai & progres murid',
              onTap: () => go('reports'),
            ),
            ActionCard(
              icon: Icons.upload_file_rounded,
              color: kGreen,
              title: _isEn ? 'Materials' : 'Materi',
              sub: _isEn ? 'Manage & edit module materials' : 'Kelola & edit materi modul',
              onTap: () => go('materials'),
            ),
            ActionCard(
              icon: Icons.quiz_rounded,
              color: kOrange,
              title: _isEn ? 'Pre / Post Tests' : 'Pre / Post Test',
              sub: _isEn ? 'Manage & edit question bank' : 'Kelola & edit bank soal',
              onTap: () => go('tests'),
            ),
          ]),
        ]);
      },
    );
  }
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});
  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String q = '', cls = 'All';
  bool refreshing = false;

  @override
  void initState() {
    super.initState();
    _syncLatest();
  }

  Future<void> _syncLatest() async {
    if (refreshing) return;
    setState(() => refreshing = true);
    await app.refresh();
    if (mounted) setState(() => refreshing = false);
  }

  Widget _buildStreakCell(Profile p) {
    final s = p.streak;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    bool isBroken = false;
    if (p.lastActive != null) {
      final la = p.lastActive!.toLocal();
      final lastDay = DateTime(la.year, la.month, la.day);
      final diffDays = today.difference(lastDay).inDays;
      if (diffDays > 1) {
        isBroken = true;
      }
    }
    final isConsecutive = s >= 3 && !isBroken;
    final statusText = isConsecutive
        ? (_isEn ? '$s days (Consecutive)' : '$s hari (Berturut-turut)')
        : s > 0 && !isBroken
            ? (_isEn ? '$s day${s > 1 ? 's' : ''} (Not 3x consecutive yet)' : '$s hari (Belum 3x berturut-turut)')
            : (_isEn ? '$s (Not consecutive)' : '$s (Tidak berturut-turut)');
    return Tag(
      statusText,
      kind: isConsecutive ? 'ok' : 'warn',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final all = [for (final s in app.students) app.statsFor(s)];
        final classes = {
          'All',
          ...all.map((s) => s.p.className.isEmpty ? 'RPL' : s.p.className),
        }.toList();
        final list = all.where((s) {
          final studentClass = s.p.className.isEmpty ? 'RPL' : s.p.className;
          final okQ = q.isEmpty || s.p.fullName.toLowerCase().contains(q.toLowerCase());
          final okC = cls == 'All' || studentClass == cls;
          return okQ && okC;
        }).toList();
        final pres = list.map((s) => s.pre).whereType<int>().toList();
        final posts = list.map((s) => s.postAvg).whereType<double>().toList();
        double avgNum(Iterable<num> l) {
          if (l.isEmpty) return 0.0;
          double sum = 0.0;
          for (final x in l) {
            sum += x.toDouble();
          }
          return sum / l.length;
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            _isEn ? 'Student Reports' : 'Laporan Siswa',
            subtitle: _isEn
                ? 'Monitor statistical reports and exam results for all RPL students.'
                : 'Pantau laporan statistik dan hasil ujian seluruh siswa RPL.',
            trailing: OutlinedButton.icon(
              onPressed: refreshing
                  ? null
                  : () async {
                      await _syncLatest();
                      if (mounted) {
                        showToast(context, _isEn ? 'Report data refreshed!' : 'Data laporan diperbarui!');
                      }
                    },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(_isEn ? 'Refresh' : 'Muat Ulang'),
            ),
          ),
          RGrid(cols: 4, children: [
            StatTile(_isEn ? 'Students' : 'Siswa', '${list.length}', Icons.groups_rounded, const Color(0xFF8B5CF6)),
            StatTile(
              _isEn ? 'Avg. pre test' : 'Rata-rata pre test',
              pres.isEmpty ? '-' : avgNum(pres).round().toString(),
              Icons.sports_esports_rounded,
              kGreen,
            ),
            StatTile(
              _isEn ? 'Avg. post test' : 'Rata-rata post test',
              posts.isEmpty ? '-' : avgNum(posts).round().toString(),
              Icons.fact_check_rounded,
              kBlue,
            ),
            StatTile(
              _isEn ? 'Avg. progress' : 'Rata-rata progres',
              list.isEmpty ? '-' : '${avgNum(list.map((s) => (s.progress * 100)).toList()).round()}%',
              Icons.trending_up_rounded,
              kOrange,
            ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => q = v),
                decoration: InputDecoration(
                  hintText: _isEn ? 'Search student...' : 'Cari nama siswa...',
                  prefixIcon: const Icon(Icons.search),
                  fillColor: surfaceC(context),
                ),
              ),
            ),
            const SizedBox(width: 12),
            DropdownButton<String>(
              value: classes.contains(cls) ? cls : 'All',
              items: [
                for (final c in classes)
                  DropdownMenuItem(
                    value: c,
                    child: Text(c == 'All' ? (_isEn ? 'All classes' : 'Semua kelas') : c),
                  )
              ],
              onChanged: (v) => setState(() => cls = v ?? 'All'),
            ),
          ]),
          const SizedBox(height: 12),
          if (list.isEmpty)
            EmptyState(_isEn ? 'No students found.' : 'Tidak ada siswa ditemukan.', icon: Icons.groups_rounded)
          else
            CCard(
              padding: const EdgeInsets.all(8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  showCheckboxColumn: false,
                  columns: [
                    DataColumn(label: Text(_isEn ? 'Student' : 'Siswa')),
                    DataColumn(label: Text(_isEn ? 'Class' : 'Kelas')),
                    DataColumn(label: Text(_isEn ? 'Progress' : 'Progres')),
                    const DataColumn(label: Text('Pre')),
                    const DataColumn(label: Text('Post')),
                    const DataColumn(label: Text('BP')),
                    DataColumn(label: Text(_isEn ? 'Stars' : 'Bintang')),
                    DataColumn(label: Text(_isEn ? 'Streak Status' : 'Keterangan Streak')),
                  ],
                  rows: [
                    for (final s in list)
                      DataRow(
                        cells: [
                          DataCell(Text(
                            s.p.fullName.isEmpty ? (_isEn ? '(no name)' : '(tanpa nama)') : s.p.fullName,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          )),
                          DataCell(Text(s.p.className.isEmpty ? 'RPL' : s.p.className)),
                          DataCell(SizedBox(
                            width: 135,
                            child: Row(children: [
                              Expanded(child: ProgressBar(s.progress)),
                              const SizedBox(width: 6),
                              Text('${(s.progress * 100).round()}% (${s.modulesDone}/${s.totalModules})'),
                            ]),
                          )),
                          DataCell(Text(s.pre?.toString() ?? '-')),
                          DataCell(Text(s.postAvg == null ? '-' : s.postAvg!.round().toString())),
                          DataCell(Text('${s.bp}')),
                          DataCell(Text('${s.stars}')),
                          DataCell(_buildStreakCell(s.p)),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ]);
      },
    );
  }
}

class GuruMaterialsPage extends StatefulWidget {
  final Go go;
  final bool readOnly;
  const GuruMaterialsPage({super.key, required this.go, this.readOnly = false});
  @override
  State<GuruMaterialsPage> createState() => _GuruMaterialsPageState();
}

class _GuruMaterialsPageState extends State<GuruMaterialsPage> {
  ModuleList get _defaultGuruModules => [
        for (int i = 0; i < _builtinModules.length; i++)
          Module(
            id: _builtinModules[i]['id']!,
            code: '',
            title: _isEn ? _builtinModules[i]['titleEn']! : _builtinModules[i]['titleId']!,
            topics: _isEn ? _builtinModules[i]['topicsEn']! : _builtinModules[i]['topicsId']!,
            content: _isEn ? _builtinModules[i]['contentEn']! : _builtinModules[i]['contentId']!,
            videoUrl: _builtinModules[i]['video']!,
            position: i + 1,
          ),
      ];

  void _ensureModulesInitialized() {
    final saved = _SharedStorage.loadModules();
    if (saved != null && saved.isNotEmpty) {
      app.modules = saved;
    } else if (app.modules.isEmpty) {
      app.modules = List<Module>.from(_defaultGuruModules);
      _SharedStorage.saveModules(app.modules);
    }
    app.modules.sort((a, b) => _builtinOrderIndex(a).compareTo(_builtinOrderIndex(b)));
  }

  @override
  void initState() {
    super.initState();
    _ensureModulesInitialized();
  }

  void _editModuleDialog([Module? m]) {
    if (widget.readOnly) return;
    final cleanExistingTitle = m == null ? '' : _cleanGuruModuleTitle(m.title, m);
    final existingTopics = m == null ? '' : _translateGuruTopics(m.topics, m);
    final existingContent = m == null ? '' : _resolveModuleContent(m);
    final titleC = TextEditingController(text: cleanExistingTitle);
    final topicsC = TextEditingController(text: existingTopics);
    final contentC = TextEditingController(text: existingContent);
    final videoC = TextEditingController(text: m != null ? _getModuleYoutubeUrl(m) : '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          m == null
              ? (_isEn ? 'Add New Module' : 'Tambah Modul Baru')
              : (_isEn ? 'Edit Material: $cleanExistingTitle' : 'Edit Materi: $cleanExistingTitle'),
        ),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                controller: titleC,
                decoration: InputDecoration(
                  labelText: _isEn ? 'Learning Material Title' : 'Judul Materi Pembelajaran',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: topicsC,
                decoration: InputDecoration(
                  labelText: _isEn ? 'Summary Topics' : 'Topik Ringkas',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: videoC,
                decoration: InputDecoration(
                  labelText: _isEn ? 'YouTube Video Link (Optional)' : 'Link Video YouTube (Opsional)',
                  hintText: _isEn ? 'Leave empty if no video' : 'Kosongkan jika tidak ada video',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contentC,
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: _isEn ? 'Learning Material Text' : 'Isi Teks Pembelajaran',
                  alignLabelWithHint: true,
                ),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isEn ? 'Cancel' : 'Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleC.text.trim().isEmpty) {
                showToast(ctx, _isEn ? 'Title is required!' : 'Judul materi wajib diisi!');
                return;
              }
              _ensureModulesInitialized();
              final isNew = m == null;
              final pos = isNew
                  ? (app.modules.length + 1)
                  : (m.position > 0 ? m.position : _builtinOrderIndex(m));
              final modId = isNew
                  ? 'custom_mod_${DateTime.now().millisecondsSinceEpoch}'
                  : (m.id.startsWith('custom_mod_')
                      ? m.id
                      : 'custom_mod_${pos}_${DateTime.now().millisecondsSinceEpoch}');
              final cleanVideoUrl = videoC.text.trim();
              final savedMod = Module(
                id: modId,
                position: pos,
                code: m?.code.isNotEmpty == true ? m!.code : 'MOD-${pos.toString().padLeft(2, '0')}',
                title: titleC.text.trim(),
                topics: topicsC.text.trim(),
                content: contentC.text.trim(),
                videoUrl: cleanVideoUrl,
                pdfUrl: m?.pdfUrl ?? '',
              );
              setState(() {
                if (isNew) {
                  app.modules.add(savedMod);
                } else {
                  final idx = app.modules.indexWhere((item) => item.id == m.id);
                  if (idx >= 0) {
                    app.modules[idx] = savedMod;
                  } else {
                    app.modules.add(savedMod);
                  }
                }
                app.modules.sort((a, b) => _builtinOrderIndex(a).compareTo(_builtinOrderIndex(b)));
                _SharedStorage.saveModules(app.modules);
              });
              // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
              app.notifyListeners();
              try {
                await Repo.saveModule(savedMod);
                await app.refresh();
              } catch (_) {}
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                showToast(
                  context,
                  isNew
                      ? (_isEn ? 'New module added & synced!' : 'Modul baru ditambahkan & tersinkron!')
                      : (_isEn ? 'Material updated & synced!' : 'Materi diperbarui & tersinkron!'),
                );
              }
            },
            child: Text(_isEn ? 'Save' : 'Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteModule(Module m) async {
    if (widget.readOnly) return;
    final cleanTitle = _cleanGuruModuleTitle(m.title, m);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(_isEn ? 'Delete Material?' : 'Hapus Materi?'),
        content: Text(
          _isEn
              ? 'Are you sure you want to delete "$cleanTitle"?'
              : 'Apakah Anda yakin ingin menghapus materi "$cleanTitle"?',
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
    if (confirm != true) return;
    _ensureModulesInitialized();
    setState(() {
      app.modules.removeWhere((item) => item.id == m.id);
      for (int i = 0; i < app.modules.length; i++) {
        final cur = app.modules[i];
        app.modules[i] = Module(
          id: cur.id,
          position: i + 1,
          code: cur.code,
          title: cur.title,
          topics: cur.topics,
          content: cur.content,
          videoUrl: cur.videoUrl,
          pdfUrl: cur.pdfUrl,
        );
      }
      _SharedStorage.saveModules(app.modules);
    });
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    app.notifyListeners();
    try {
      if (m.id.isNotEmpty) {
        await Repo.deleteModule(m.id);
      }
    } catch (_) {}
    if (mounted) {
      showToast(
        context,
        _isEn ? 'Material "$cleanTitle" deleted.' : 'Materi "$cleanTitle" berhasil dihapus.',
      );
    }
  }

  void _viewModuleDetail(Module m) {
    final cleanTitle = _cleanGuruModuleTitle(m.title, m);
    final topicsText = _translateGuruTopics(m.topics, m);
    final fullContent = _resolveModuleContent(m);
    final ytUrl = _getModuleYoutubeUrl(m);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(cleanTitle, style: const TextStyle(fontWeight: FontWeight.w900)),
        content: SizedBox(
          width: 640,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (topicsText.isNotEmpty) ...[
                  Text(
                    '${_isEn ? "Topics" : "Topik"}: $topicsText',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 6),
                ],
                RichContent(fullContent),
                if (ytUrl.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  VideoBox(ytUrl),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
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
        _ensureModulesInitialized();
        final modules = app.modules;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            widget.readOnly
                ? (_isEn ? 'Learning Materials (Admin View-Only)' : 'Daftar Materi Modul (Mode Cek Admin)')
                : (_isEn ? 'Learning Materials (Teacher Mode)' : 'Materi Pembelajaran (Mode Guru)'),
            subtitle: widget.readOnly
                ? (_isEn
                    ? 'Inspect RPL modules, learning contents, and video availability.'
                    : 'Tinjau daftar modul RPL, isi materi pembelajaran, dan ketersediaan video.')
                : (_isEn
                    ? 'Manage RPL modules, preview learning content, and manage video lessons.'
                    : 'Kelola modul RPL, lihat isi materi, dan kelola video pembelajaran.'),
            trailing: widget.readOnly
                ? Tag(_isEn ? 'View-Only Mode' : 'Mode Baca Saja', kind: 'ok')
                : ElevatedButton.icon(
                    onPressed: () => _editModuleDialog(),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(_isEn ? 'Add Module' : 'Tambah Modul'),
                  ),
          ),
          if (modules.isEmpty)
            EmptyState(
              _isEn ? 'No modules available yet.' : 'Belum ada modul tersedia.',
              icon: Icons.menu_book_rounded,
            )
          else
            for (int i = 0; i < modules.length; i++)
              Builder(builder: (context) {
                final hasVideo = _getModuleYoutubeUrl(modules[i]).isNotEmpty;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CCard(
                    child: Row(children: [
                      CircleAvatar(
                        backgroundColor: kBlue,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            _cleanGuruModuleTitle(modules[i].title, modules[i]),
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _translateGuruTopics(modules[i].topics, modules[i]),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: muted(context), fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          Wrap(spacing: 8, children: [
                            Tag(
                              hasVideo
                                  ? (_isEn ? 'Has video' : 'Ada video')
                                  : (_isEn ? 'No video' : 'Tanpa video'),
                              kind: hasVideo ? 'ok' : 'warn',
                            ),
                            Tag(_isEn ? 'PDF ready' : 'PDF tersedia', kind: 'ok'),
                          ]),
                        ]),
                      ),
                      IconButton(
                        tooltip: _isEn ? 'Preview Material' : 'Lihat Materi',
                        icon: const Icon(Icons.visibility_rounded, color: kGreen),
                        onPressed: () => _viewModuleDetail(modules[i]),
                      ),
                      if (!widget.readOnly) ...[
                        IconButton(
                          tooltip: _isEn ? 'Edit Module' : 'Edit Modul',
                          icon: const Icon(Icons.edit_rounded, color: kBlue),
                          onPressed: () => _editModuleDialog(modules[i]),
                        ),
                        IconButton(
                          tooltip: _isEn ? 'Delete Module' : 'Hapus Modul',
                          icon: const Icon(Icons.delete_rounded, color: kRed),
                          onPressed: () => _deleteModule(modules[i]),
                        ),
                      ],
                    ]),
                  ),
                );
              }),
        ]);
      },
    );
  }
}

class GuruTestsPage extends StatefulWidget {
  final Go go;
  final bool readOnly;
  const GuruTestsPage({super.key, required this.go, this.readOnly = false});
  @override
  State<GuruTestsPage> createState() => _GuruTestsPageState();
}

class _GuruTestsPageState extends State<GuruTestsPage> {
  String currentKind = 'pre';

  void _syncQuestionsStorage() {
    final savedPre = _SharedStorage.loadQuestions('pre');
    if (savedPre != null) {
      app.defaultPreBank
        ..clear()
        ..addAll(savedPre);
    } else {
      _SharedStorage.saveQuestions('pre', app.defaultPreBank);
    }
    final savedPost = _SharedStorage.loadQuestions('post');
    if (savedPost != null) {
      app.defaultPostBank
        ..clear()
        ..addAll(savedPost);
    } else {
      _SharedStorage.saveQuestions('post', app.defaultPostBank);
    }
  }

  @override
  void initState() {
    super.initState();
    _syncQuestionsStorage();
    _loadTestsFromCloud();
  }

  Future<void> _loadTestsFromCloud() async {
    try {
      final cloudTests = await Repo.tests();
      if (cloudTests.isNotEmpty) {
        app.tests = cloudTests;
      } else if (app.tests.isEmpty) {
        app.tests = [
          TestInfo('pre', 'pre', 'Pre-Test Dino Quiz', '5 Soal Interaktif'),
          TestInfo('post_1', 'post', 'Post Test Akhir RPL', '5 Soal HOTS'),
        ];
      }
      final preT = app.tests.firstWhereOrNull((t) => t.kind == 'pre');
      if (preT != null) {
        final qPre = await Repo.questions(preT.id);
        if (qPre.isNotEmpty) {
          app.defaultPreBank
            ..clear()
            ..addAll(qPre);
          _SharedStorage.saveQuestions('pre', app.defaultPreBank);
        }
      }
      final postT = app.tests.firstWhereOrNull((t) => t.kind == 'post');
      if (postT != null) {
        final qPost = await Repo.questions(postT.id);
        if (qPost.isNotEmpty) {
          app.defaultPostBank
            ..clear()
            ..addAll(qPost);
          _SharedStorage.saveQuestions('post', app.defaultPostBank);
        }
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  void _switchKind(String kind) {
    setState(() {
      currentKind = kind;
    });
  }

  void _editQuestionDialog([Question? q]) {
    if (widget.readOnly) return;
    final localizedQ = q == null ? null : _localizeQuestion(q);
    final promptC = TextEditingController(text: localizedQ?.prompt ?? '');
    final opt1C = TextEditingController(text: localizedQ != null && localizedQ.options.isNotEmpty ? localizedQ.options[0] : '');
    final opt2C = TextEditingController(text: localizedQ != null && localizedQ.options.length > 1 ? localizedQ.options[1] : '');
    final opt3C = TextEditingController(text: localizedQ != null && localizedQ.options.length > 2 ? localizedQ.options[2] : '');
    final opt4C = TextEditingController(text: localizedQ != null && localizedQ.options.length > 3 ? localizedQ.options[3] : '');
    final explC = TextEditingController(text: localizedQ?.explanation ?? '');
    int correctIdx = localizedQ?.correct ?? 0;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: Text(
            q == null
                ? (_isEn ? 'Add New Question' : 'Tambah Soal Baru')
                : (_isEn ? 'Edit Question' : 'Edit Soal'),
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(
                  controller: promptC,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: _isEn ? 'Question / Prompt' : 'Pertanyaan / Prompt',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(controller: opt1C, decoration: InputDecoration(labelText: _isEn ? 'Option A' : 'Opsi A')),
                const SizedBox(height: 6),
                TextField(controller: opt2C, decoration: InputDecoration(labelText: _isEn ? 'Option B' : 'Opsi B')),
                const SizedBox(height: 6),
                TextField(controller: opt3C, decoration: InputDecoration(labelText: _isEn ? 'Option C' : 'Opsi C')),
                const SizedBox(height: 6),
                TextField(controller: opt4C, decoration: InputDecoration(labelText: _isEn ? 'Option D' : 'Opsi D')),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  value: correctIdx,
                  decoration: InputDecoration(
                    labelText: _isEn ? 'Correct Answer Key' : 'Kunci Jawaban Benar',
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('A')),
                    DropdownMenuItem(value: 1, child: Text('B')),
                    DropdownMenuItem(value: 2, child: Text('C')),
                    DropdownMenuItem(value: 3, child: Text('D')),
                  ],
                  onChanged: (v) => setDState(() => correctIdx = v ?? 0),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: explC,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: _isEn ? 'Answer Explanation (Optional)' : 'Penjelasan Kunci Jawaban (Opsional)',
                  ),
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_isEn ? 'Cancel' : 'Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (promptC.text.trim().isEmpty ||
                    opt1C.text.trim().isEmpty ||
                    opt2C.text.trim().isEmpty ||
                    opt3C.text.trim().isEmpty ||
                    opt4C.text.trim().isEmpty) {
                  showToast(
                    ctx,
                    _isEn
                        ? 'Please fill in the question and all 4 options!'
                        : 'Harap isi pertanyaan dan semua 4 pilihan jawaban!',
                  );
                  return;
                }
                final bank = currentKind == 'pre' ? app.defaultPreBank : app.defaultPostBank;
                final isNew = q == null;
                final editedId = isNew
                    ? 'custom_${DateTime.now().millisecondsSinceEpoch}'
                    : (q.id.startsWith('custom_')
                        ? q.id
                        : 'custom_${DateTime.now().millisecondsSinceEpoch}');
                if (app.tests.isEmpty) {
                  try {
                    app.tests = await Repo.tests();
                  } catch (_) {}
                }
                final targetTest = app.tests.firstWhereOrNull((t) => t.kind == currentKind);
                final newQ = Question(
                  id: editedId,
                  testId: targetTest?.id ?? (currentKind == 'pre' ? 'pre' : 'post_1'),
                  position: q?.position ?? (bank.length + 1),
                  prompt: promptC.text.trim(),
                  options: [
                    opt1C.text.trim(),
                    opt2C.text.trim(),
                    opt3C.text.trim(),
                    opt4C.text.trim(),
                  ],
                  correct: correctIdx,
                  explanation: explC.text.trim().isEmpty
                      ? (_isEn ? 'Answer Explanation' : 'Penjelasan Kunci Jawaban')
                      : explC.text.trim(),
                  level: 'HOTS',
                );
                setState(() {
                  if (isNew) {
                    bank.add(newQ);
                  } else {
                    final idx = bank.indexWhere((x) => x.id == q.id);
                    if (idx >= 0) {
                      bank[idx] = newQ;
                    } else {
                      bank.add(newQ);
                    }
                  }
                  _SharedStorage.saveQuestions(currentKind, bank);
                });
                // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
                app.notifyListeners();
                try {
                  if (targetTest != null && targetTest.id.isNotEmpty) {
                    await Repo.saveQuestion(newQ);
                  }
                } catch (_) {}
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  showToast(
                    context,
                    isNew
                        ? (_isEn
                            ? 'New question added & synced!'
                            : 'Soal baru ditambahkan & tersinkron!')
                        : (_isEn
                            ? 'Question updated & synced!'
                            : 'Soal diperbarui & tersinkron!'),
                  );
                }
              },
              child: Text(_isEn ? 'Save' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteQuestion(Question q) async {
    if (widget.readOnly) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(_isEn ? 'Delete Question?' : 'Hapus Soal?'),
        content: Text(
          _isEn
              ? 'Are you sure you want to delete this question?'
              : 'Apakah Anda yakin ingin menghapus soal ini?',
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
    if (confirm != true) return;
    setState(() {
      final bank = currentKind == 'pre' ? app.defaultPreBank : app.defaultPostBank;
      bank.removeWhere((x) => x.id == q.id);
      _SharedStorage.saveQuestions(currentKind, bank);
    });
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    app.notifyListeners();
    try {
      await Repo.deleteQuestion(q.id);
    } catch (_) {}
    if (mounted) {
      showToast(context, _isEn ? 'Question deleted.' : 'Soal berhasil dihapus.');
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncQuestionsStorage();
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final rawQuestions = currentKind == 'pre' ? app.defaultPreBank : app.defaultPostBank;
        final questions = [for (final q in rawQuestions) _localizeQuestion(q)];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            widget.readOnly
                ? (_isEn ? 'Question Bank (Admin View-Only)' : 'Bank Soal Pre & Post Test (Mode Cek Admin)')
                : (_isEn ? 'Pre & Post Test Question Bank' : 'Bank Soal Pre & Post Test'),
            subtitle: widget.readOnly
                ? (_isEn
                    ? 'Inspect Pre-Test and Post-Test questions along with correct answer keys.'
                    : 'Tinjau daftar soal Pre-Test dan Post-Test beserta kunci jawaban.')
                : (_isEn
                    ? 'Manage, add, edit, and delete exam questions.'
                    : 'Kelola, tambah, edit, dan hapus soal-soal ujian.'),
            trailing: widget.readOnly
                ? Tag(_isEn ? 'View-Only Mode' : 'Mode Baca Saja', kind: 'ok')
                : ElevatedButton.icon(
                    onPressed: () => _editQuestionDialog(),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(_isEn ? 'Add Question' : 'Tambah Soal'),
                  ),
          ),
          Row(children: [
            ChoiceChip(
              selected: currentKind == 'pre',
              label: Text(_isEn ? 'Pre Test (Dino Quiz Game)' : 'Pre Test (Game Kuis Dino)'),
              onSelected: (_) => _switchKind('pre'),
            ),
            const SizedBox(width: 10),
            ChoiceChip(
              selected: currentKind == 'post',
              label: const Text('Post Test (HOTS)'),
              onSelected: (_) => _switchKind('post'),
            ),
          ]),
          const SizedBox(height: 16),
          if (questions.isEmpty)
            EmptyState(
              _isEn
                  ? 'No questions available for ${currentKind.toUpperCase()} Test.'
                  : 'Belum ada soal untuk ${currentKind.toUpperCase()} Test.',
              icon: Icons.quiz_rounded,
            )
          else
            for (int i = 0; i < questions.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CCard(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(
                      backgroundColor: kBlue,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          questions[i].prompt,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        const SizedBox(height: 6),
                        for (int k = 0; k < questions[i].options.length; k++)
                          Text(
                            '${String.fromCharCode(65 + k)}. ${questions[i].options[k]}',
                            style: TextStyle(
                              color: k == questions[i].correct ? kGreen : muted(context),
                              fontWeight: k == questions[i].correct ? FontWeight.w900 : FontWeight.w500,
                            ),
                          ),
                      ]),
                    ),
                    if (!widget.readOnly) ...[
                      IconButton(
                        tooltip: _isEn ? 'Edit Question' : 'Edit Soal',
                        icon: const Icon(Icons.edit_rounded, color: kBlue),
                        onPressed: () => _editQuestionDialog(rawQuestions[i]),
                      ),
                      IconButton(
                        tooltip: _isEn ? 'Delete Question' : 'Hapus Soal',
                        icon: const Icon(Icons.delete_rounded, color: kRed),
                        onPressed: () => _deleteQuestion(rawQuestions[i]),
                      ),
                    ],
                  ]),
                ),
              ),
        ]);
      },
    );
  }
}