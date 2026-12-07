// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'app_state.dart';
import 'data.dart';
import 'media.dart';
import 'repo.dart';
import 'theme.dart';
import 'widgets.dart';

bool get _isEn => langNotifier.value == 'en';

// Memuat modul yang sudah disimpan/diedit/dihapus oleh guru dari localStorage
List<Module> _getSyncedModules() {
  try {
    final raw = html.window.localStorage['codigoo_shared_modules_v1'];
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List;
      final list = [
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
      app.modules = list;
    }
  } catch (_) {}
  final sorted = List<Module>.from(app.modules)
    ..sort((a, b) => _studentModuleOrderIndex(a).compareTo(_studentModuleOrderIndex(b)));
  return sorted;
}

int _studentModuleOrderIndex(Module m) {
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

String _cleanModuleTitle(String raw, [Module? m]) {
  final cleaned = raw
      .replaceFirst(RegExp(r'^(MOD|Modul|Module)\s*[-_#]?\s*\d+\s*[:—–-]\s*', caseSensitive: false), '')
      .trim();
  if (m != null && m.id.startsWith('custom_mod_')) return cleaned;
  if (!_isEn) return cleaned;
  final lower = cleaned.toLowerCase();
  if (lower.contains('logika') || lower.contains('algoritma')) {
    return 'Programming Logic & Algorithms';
  }
  if (lower.contains('objek') || lower.contains('oop')) {
    return 'Object-Oriented Programming (OOP)';
  }
  if (lower.contains('basis data') || lower.contains('sql')) {
    return 'Relational Databases & SQL';
  }
  if (lower.contains('front-end') || lower.contains('frontend')) {
    return 'Front-End Web Programming';
  }
  if (lower.contains('back-end') || lower.contains('backend') || lower.contains('api')) {
    return 'Back-End Web Development & API';
  }
  return cleaned;
}

String _translateTopics(String raw, [Module? m]) {
  if (m != null && m.id.startsWith('custom_mod_')) return raw;
  if (!_isEn) return raw;
  return raw
      .replaceAll('Algoritma', 'Algorithms')
      .replaceAll('Logika Pemrograman', 'Programming Logic')
      .replaceAll('Struktur Kontrol', 'Control Structures')
      .replaceAll('Pemrograman Berbasis Objek', 'Object-Oriented Programming')
      .replaceAll('Basis Data Relasional', 'Relational Databases')
      .replaceAll('Normalisasi', 'Normalization')
      .replaceAll('Pemrograman Web', 'Web Programming')
      .replaceAll('Pengembangan Web', 'Web Development')
      .replaceAll('Keamanan', 'Security');
}

const List<String> _moduleYoutubeCatalog = [
  'https://youtu.be/60K7zxIjHQo?si=Hd4q3Te42XjmGzyT', // 1. Logika Pemrograman & Algoritma
  'https://youtu.be/1PjHsUnOkes?si=vVCww69PMg2X7mSC', // 2. Pemrograman Berbasis Objek (OOP)
  'https://youtu.be/V02WnfI1PnM?si=HPKwMAXV9x-g7TgA', // 3. Basis Data Relasional & SQL
  'https://youtu.be/RUTV_5m4VeI?si=-VHSP1JR0BofOTmC', // 4. Pemrograman Web Front-End
  'https://youtu.be/vQJJ_K1JbEA?si=dB_Lj0KViN_-vRrR', // 5. Pengembangan Web Back-End & API
];

const Map<String, String> _defaultModuleContentsId = {
  'logika': '''
# Logika Pemrograman & Algoritma
**1. Konsep Dasar Algoritma**
Algoritma adalah urutan langkah logis dan sistematis yang disusun untuk menyelesaikan suatu permasalahan komputasi. Setiap algoritma yang baik harus memiliki input yang jelas, proses yang terdefinisi dengan tepat (definite), berhenti setelah sejumlah langkah terbatas (finiteness), serta menghasilkan output yang akurat.
**2. Computational Thinking (Berpikir Komputasional)**
- **Dekomposisi (Decomposition):** Memecah masalah kompleks menjadi sub-masalah yang lebih kecil agar mudah dikelola dan diuji.
- **Pengenalan Pola (Pattern Recognition):** Menemukan kesamaan pola antar masalah untuk menerapkan solusi yang efisien.
- **Abstraksi (Abstraction):** Menyaring informasi penting dan mengabaikan detail yang tidak relevan.
- **Perancangan Algoritma:** Menyusun langkah penyelesaian menggunakan Flowchart atau Pseudocode.
**3. Struktur Kontrol & Kompleksitas**
- **Sekuensial (Sequence):** Eksekusi instruksi secara berurutan dari atas ke bawah.
- **Percabangan (Selection):** Pengambilan keputusan berdasarkan kondisi logika (`if`, `else if`, `switch`).
- **Perulangan (Iteration):** Eksekusi blok kode berulang kali selama kondisi terpenuhi (`for`, `while`, `do-while`).
''',
  'oop': '''
# Pemrograman Berbasis Objek (OOP)
**1. Class dan Object**
- **Class:** Cetak biru (blueprint) atau kerangka dasar yang mendefinisikan atribut (data) dan method (perilaku).
- **Object:** Instance nyata yang diciptakan dari sebuah Class dan menempati alokasi memori saat program berjalan.
**2. Empat Pilar Utama OOP**
- **Encapsulation (Enkapsulasi):** Membungkus data dan method dalam satu unit kelas serta membatasi akses langsung menggunakan access modifier (`private`, `protected`, `public`) dan getter/setter.
- **Inheritance (Pewarisan):** Kemampuan suatu kelas turunan (subclass) mewarisi atribut dan method dari kelas induk (superclass) untuk meningkatkan reusability kode.
- **Polymorphism (Polimorfisme):** Kemampuan objek memiliki banyak bentuk perilaku melalui *Method Overloading* dan *Method Overriding*.
- **Abstraction (Abstraksi):** Menyembunyikan detail implementasi internal dan hanya menampilkan antarmuka fungsional melalui `abstract class` atau `interface`.
''',
  'sql': '''
# Basis Data Relasional & SQL
**1. Konsep RDBMS & Kunci Relasi**
Relational Database Management System (RDBMS) menyimpan data dalam bentuk tabel yang saling terhubung:
- **Primary Key (PK):** Kolom unik yang mengidentifikasi setiap baris data secara tunggal dan tidak boleh bernilai NULL.
- **Foreign Key (FK):** Kolom pada tabel anak yang merujuk ke Primary Key pada tabel induk untuk menjaga integritas referensial.
- **Normalisasi:** Proses merancang struktur tabel (1NF, 2NF, 3NF) untuk mengurangi redundansi dan anomali data.
**2. Kategori Perintah SQL**
- **DDL (Data Definition Language):** `CREATE`, `ALTER`, `DROP` untuk mendefinisikan struktur tabel.
- **DML (Data Manipulation Language):** `SELECT`, `INSERT`, `UPDATE`, `DELETE` untuk mengolah data.
- **JOIN Query:** `INNER JOIN`, `LEFT JOIN`, dan `RIGHT JOIN` untuk menggabungkan data lintas tabel secara efisien.
''',
  'frontend': '''
# Pemrograman Web Front-End
**1. Fondasi Web Modern**
- **HTML5 Semantik:** Menyusun struktur halaman web yang bermakna dan ramah aksesibilitas menggunakan tag seperti `<header>`, `<nav>`, `<main>`, `<section>`, dan `<footer>`.
- **CSS3 & Responsive Layout:** Mengatur tata letak adaptif di berbagai ukuran layar (Desktop, Tablet, Smartphone) menggunakan **Flexbox**, **CSS Grid**, dan **Media Queries**.
**2. Interaktivitas dengan JavaScript & DOM**
- **DOM Manipulation:** Mengakses dan mengubah elemen HTML maupun gaya CSS secara dinamis saat halaman berjalan.
- **Event Handling:** Menangani interaksi pengguna seperti `click`, `submit`, dan `input` melalui `addEventListener`.
- **Fetch API / Asynchronous JS:** Mengambil data dari server menggunakan `async/await` tanpa memuat ulang seluruh halaman.
''',
  'backend': '''
# Pengembangan Web Back-End & API
**1. Arsitektur Client-Server & RESTful API**
Back-End bertugas mengelola logika bisnis, validasi data, keamanan, dan komunikasi ke basis data. RESTful API menjadi standar pertukaran data berbasis format **JSON** melalui protokol HTTP.
**2. Metode HTTP & Status Code**
- **GET:** Mengambil data dari server (Status sukses: `200 OK`).
- **POST:** Membuat data baru di server (Status sukses: `201 Created`).
- **PUT / PATCH:** Memperbarui data yang sudah ada.
- **DELETE:** Menghapus data tertentu.
**3. Keamanan & Autentikasi Stateless (JWT)**
JSON Web Token (JWT) memungkinkan server memverifikasi identitas pengguna pada setiap request melalui header `Authorization: Bearer <token>` tanpa perlu menyimpan sesi di memori server.
''',
};

const Map<String, String> _defaultModuleContentsEn = {
  'logika': '''
# Programming Logic & Algorithms
**1. Fundamental Concepts of Algorithms**
An algorithm is a logical and systematic sequence of steps designed to solve a computational problem. Every effective algorithm must have clear inputs, precisely defined processes (definiteness), terminate after a finite number of steps (finiteness), and produce accurate outputs.
**2. Computational Thinking**
- **Decomposition:** Breaking complex problems down into smaller, manageable sub-problems that are easier to build and test.
- **Pattern Recognition:** Identifying recurring patterns across problems to apply efficient, reusable solutions.
- **Abstraction:** Filtering out essential information while ignoring irrelevant implementation details.
- **Algorithm Design:** Structuring step-by-step solutions using Flowcharts or Pseudocode.
**3. Control Structures & Complexity**
- **Sequence:** Executing instructions strictly in order from top to bottom.
- **Selection:** Making decisions based on logical conditions (`if`, `else if`, `switch`).
- **Iteration:** Repeating a block of code as long as a specified condition holds true (`for`, `while`, `do-while`).
''',
  'oop': '''
# Object-Oriented Programming (OOP)
**1. Classes and Objects**
- **Class:** A blueprint or template that defines attributes (data) and methods (behavior).
- **Object:** A concrete instance created from a Class that occupies memory at runtime.
**2. Four Core Pillars of OOP**
- **Encapsulation:** Bundling data and methods into a single class unit while restricting direct access via access modifiers (`private`, `protected`, `public`) and getters/setters.
- **Inheritance:** Allowing a child class (subclass) to inherit attributes and methods from a parent class (superclass) to maximize code reusability.
- **Polymorphism:** Enabling objects to take multiple forms of behavior through *Method Overloading* and *Method Overriding*.
- **Abstraction:** Hiding internal implementation details and exposing only essential interfaces through an `abstract class` or `interface`.
''',
  'sql': '''
# Relational Databases & SQL
**1. RDBMS Concepts & Relational Keys**
A Relational Database Management System (RDBMS) organizes data into interconnected tables:
- **Primary Key (PK):** A unique column that uniquely identifies each row in a table and cannot be NULL.
- **Foreign Key (FK):** A column in a child table referencing the Primary Key of a parent table to enforce referential integrity.
- **Normalization:** Structuring database tables (1NF, 2NF, 3NF) to minimize data redundancy and anomalies.
**2. SQL Command Categories**
- **DDL (Data Definition Language):** `CREATE`, `ALTER`, `DROP` for defining database schemas and table structures.
- **DML (Data Manipulation Language):** `SELECT`, `INSERT`, `UPDATE`, `DELETE` for querying and modifying records.
- **JOIN Queries:** `INNER JOIN`, `LEFT JOIN`, and `RIGHT JOIN` to combine related records across multiple tables efficiently.
''',
  'frontend': '''
# Front-End Web Programming
**1. Modern Web Foundations**
- **Semantic HTML5:** Structuring meaningful and accessible web pages using semantic tags such as `<header>`, `<nav>`, `<main>`, `<section>`, and `<footer>`.
- **CSS3 & Responsive Layouts:** Building adaptive layouts across screen sizes (Desktop, Tablet, Mobile) using **Flexbox**, **CSS Grid**, and **Media Queries**.
**2. Interactivity with JavaScript & DOM**
- **DOM Manipulation:** Dynamically accessing and updating HTML elements and CSS styles while the page is running.
- **Event Handling:** Responding to user interactions such as `click`, `submit`, and `input` via `addEventListener`.
- **Fetch API / Asynchronous JS:** Retrieving data from servers using `async/await` without reloading the entire web page.
''',
  'backend': '''
# Back-End Web Development & API
**1. Client-Server Architecture & RESTful API**
The Back-End handles business logic, data validation, security, and database communication. RESTful APIs serve as the standard for exchanging **JSON**-formatted data over the HTTP protocol.
**2. HTTP Methods & Status Codes**
- **GET:** Retrieves data from the server (Success status: `200 OK`).
- **POST:** Creates new data on the server (Success status: `201 Created`).
- **PUT / PATCH:** Updates existing data records.
- **DELETE:** Removes specific resources from the server.
**3. Stateless Security & Authentication (JWT)**
JSON Web Tokens (JWT) allow the server to verify user identity on every request via the `Authorization: Bearer <token>` header without storing session state in server memory.
''',
};

// Jika modul custom dari guru tidak diisi videoUrl, kembalikan '' (tidak tampil video)
String _resolveModuleYoutube(Module m, int index) {
  if (m.id.startsWith('custom_mod_')) {
    return m.videoUrl.trim();
  }
  final lowerTitle = m.title.toLowerCase();
  if (lowerTitle.contains('logika') || lowerTitle.contains('algoritma') || m.id == 'm1' || m.id == 'dasar_pemrograman') {
    return 'https://youtu.be/60K7zxIjHQo?si=Hd4q3Te42XjmGzyT';
  }
  if (lowerTitle.contains('objek') || lowerTitle.contains('oop') || m.id == 'm2' || m.id == 'oop_pemrograman') {
    return 'https://youtu.be/1PjHsUnOkes?si=vVCww69PMg2X7mSC';
  }
  if (lowerTitle.contains('basis data') || lowerTitle.contains('sql') || m.id == 'm3' || m.id == 'basis_data') {
    return 'https://youtu.be/V02WnfI1PnM?si=HPKwMAXV9x-g7TgA';
  }
  if (lowerTitle.contains('front-end') || lowerTitle.contains('frontend') || m.id == 'm4' || m.id == 'frontend_web') {
    return 'https://youtu.be/RUTV_5m4VeI?si=-VHSP1JR0BofOTmC';
  }
  if (lowerTitle.contains('back-end') || lowerTitle.contains('backend') || lowerTitle.contains('api') || m.id == 'm5' || m.id == 'backend_web') {
    return 'https://youtu.be/vQJJ_K1JbEA?si=dB_Lj0KViN_-vRrR';
  }
  if (m.videoUrl.trim().isNotEmpty) {
    return m.videoUrl.trim();
  }
  return '';
}

String _moduleKeyByTitle(Module m, int index) {
  final lowerTitle = m.title.toLowerCase();
  if (lowerTitle.contains('logika') || lowerTitle.contains('algoritma') || m.id == 'm1' || m.id == 'dasar_pemrograman') {
    return 'logika';
  }
  if (lowerTitle.contains('objek') || lowerTitle.contains('oop') || m.id == 'm2' || m.id == 'oop_pemrograman') {
    return 'oop';
  }
  if (lowerTitle.contains('basis data') || lowerTitle.contains('sql') || m.id == 'm3' || m.id == 'basis_data') {
    return 'sql';
  }
  if (lowerTitle.contains('front-end') || lowerTitle.contains('frontend') || m.id == 'm4' || m.id == 'frontend_web') {
    return 'frontend';
  }
  if (lowerTitle.contains('back-end') || lowerTitle.contains('backend') || lowerTitle.contains('api') || m.id == 'm5' || m.id == 'backend_web') {
    return 'backend';
  }
  const keys = ['logika', 'oop', 'sql', 'frontend', 'backend'];
  return keys[index % keys.length];
}

String _resolveModuleBody(Module m, int index) {
  if (m.id.startsWith('custom_mod_')) {
    return m.content.trim();
  }
  final key = _moduleKeyByTitle(m, index);
  if (_isEn) {
    return _defaultModuleContentsEn[key]!;
  }
  if (m.content.trim().length > 40) return m.content.trim();
  return _defaultModuleContentsId[key]!;
}

String _resolveModuleSummary(Module m) {
  return '';
}

String _resolveModulePdfUrl(Module m) {
  final raw = m.pdfUrl.trim();
  if (raw.isEmpty || raw.contains('example.com') || raw.contains('localhost')) {
    return '';
  }
  return raw;
}

String _extractYoutubeId(String url) {
  final reg = RegExp(
    r'(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?)\/|.*[?&]v=)|youtu\.be\/)([^"&?\/\s]{11})',
    caseSensitive: false,
  );
  final match = reg.firstMatch(url);
  return match?.group(1) ?? '60K7zxIjHQo';
}

final Set<String> _registeredYtViews = <String>{};

class _InlineYoutubePlayer extends StatelessWidget {
  final String url;
  const _InlineYoutubePlayer({required this.url});

  @override
  Widget build(BuildContext context) {
    final videoId = _extractYoutubeId(url);
    final viewType = 'yt-embed-$videoId';
    if (!_registeredYtViews.contains(viewType)) {
      _registeredYtViews.add(viewType);
      ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
        final iframe = html.IFrameElement()
          ..src = 'https://www.youtube.com/embed/$videoId'
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%'
          ..allow = 'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture'
          ..allowFullscreen = true;
        return iframe;
      });
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          color: Colors.black,
          child: HtmlElementView(key: ValueKey(viewType), viewType: viewType),
        ),
      ),
    );
  }
}

Uint8List _buildRealPdfBytes(String title, String topics, String summary, String body) {
  String sanitize(String s) => s
      .replaceAll(RegExp(r'[^\x20-\x7E\n]'), ' ')
      .replaceAll(r'\', r'\\')
      .replaceAll('(', r'\(')
      .replaceAll(')', r'\)');
  final rawLines = <String>[
    _isEn ? 'CODIGOO RPL - LEARNING MODULE' : 'CODIGOO RPL - MODUL PEMBELAJARAN',
    title.toUpperCase(),
    '${_isEn ? 'Topics' : 'Topik'}: $topics',
    '============================================================',
    if (summary.isNotEmpty) ...[_isEn ? 'SUMMARY:' : 'RINGKASAN:', summary, ''],
    _isEn ? 'FULL MATERIAL:' : 'MATERI LENGKAP:',
    ...body.replaceAll('**', '').replaceAll('# ', '').split('\n'),
  ];
  final wrapped = <String>[];
  for (final line in rawLines) {
    final clean = sanitize(line.trim());
    if (clean.isEmpty) {
      wrapped.add('');
      continue;
    }
    for (int i = 0; i < clean.length; i += 82) {
      wrapped.add(clean.substring(i, i + 82 > clean.length ? clean.length : i + 82));
    }
  }
  const linesPerPage = 44;
  final pages = <List<String>>[];
  for (int i = 0; i < wrapped.length; i += linesPerPage) {
    pages.add(wrapped.sublist(i, i + linesPerPage > wrapped.length ? wrapped.length : i + linesPerPage));
  }
  if (pages.isEmpty) pages.add([sanitize(title)]);
  final objects = <String>[];
  objects.add('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');
  final pageObjNums = <int>[];
  int nextObj = 4;
  for (int p = 0; p < pages.length; p++) {
    pageObjNums.add(nextObj);
    nextObj += 2;
  }
  objects.add('2 0 obj\n<< /Type /Pages /Kids [${pageObjNums.map((n) => '$n 0 R').join(' ')}] /Count ${pages.length} >>\nendobj\n');
  objects.add('3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n');
  for (int p = 0; p < pages.length; p++) {
    final pageObj = pageObjNums[p];
    final contentObj = pageObj + 1;
    final sb = StringBuffer('BT\n/F1 11 Tf\n48 780 Td\n15 TL\n');
    for (final l in pages[p]) {
      sb.writeln('($l) Tj T*');
    }
    sb.write('ET');
    final stream = sb.toString();
    objects.add(
      '$pageObj 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
      '/Resources << /Font << /F1 3 0 R >> >> /Contents $contentObj 0 R >>\nendobj\n',
    );
    objects.add(
      '$contentObj 0 obj\n<< /Length ${stream.length} >>\nstream\n$stream\nendstream\nendobj\n',
    );
  }
  final pdf = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[0];
  for (final obj in objects) {
    offsets.add(pdf.length);
    pdf.write(obj);
  }
  final xrefStart = pdf.length;
  pdf.writeln('xref');
  pdf.writeln('0 ${objects.length + 1}');
  pdf.writeln('0000000000 65535 f ');
  for (int i = 1; i < offsets.length; i++) {
    pdf.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
  }
  pdf.writeln('trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>');
  pdf.writeln('startxref\n$xrefStart\n%%EOF');
  return Uint8List.fromList(latin1.encode(pdf.toString()));
}

// ───────────── Student Home Page ─────────────
class StudentHome extends StatelessWidget {
  final Go go;
  const StudentHome({super.key, required this.go});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final name = app.profile?.firstName ?? 'Student';
        final mods = _getSyncedModules();
        final doneN = mods.where((m) => app.done.contains(m.id)).length;
        final pct = mods.isEmpty ? 0.0 : doneN / mods.length;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            tr('Hello, $name! 👋'),
            subtitle: tr('Ready to learn something new today? Pick a menu on the left and let us go!'),
          ),
          RGrid(
            cols: 4,
            children: [
              StatTile(tr('Learning Progress'), '${(pct * 100).round()}%', Icons.trending_up_rounded, kBlue),
              StatTile(tr('Login Streak'), '${app.userStreak}x Login', Icons.local_fire_department_rounded, kOrange),
              StatTile(tr('BP Jar'), '${app.jar}/150 BP', Icons.science_rounded, kGreen),
              StatTile(tr('Stars'), tr('${app.stars} stars'), Icons.star_rounded, const Color(0xFFEAB308)),
            ],
          ),
          const SizedBox(height: 16),
          RGrid(
            cols: 3,
            children: [
              ActionCard(
                icon: Icons.sports_esports_rounded,
                color: kGreen,
                title: tr('Pre Test'),
                sub: tr('Test initial understanding via Dino Game'),
                onTap: () => go('pretest'),
              ),
              ActionCard(
                icon: Icons.menu_book_rounded,
                color: kBlue,
                title: tr('Materials'),
                sub: tr('Study Software Engineering (RPL) modules'),
                onTap: () => go('materials'),
              ),
              ActionCard(
                icon: Icons.fact_check_rounded,
                color: kOrange,
                title: tr('Post Test'),
                sub: tr('Final evaluation of module mastery'),
                onTap: () => go('posttest'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.menu_book_rounded, color: kBlue),
                const SizedBox(width: 8),
                Text(
                  tr('Learning Progress'),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const Spacer(),
                Text(
                  _isEn
                      ? '$doneN/${mods.length} modules completed'
                      : '$doneN/${mods.length} modul selesai',
                  style: TextStyle(color: muted(context), fontWeight: FontWeight.w700),
                ),
              ]),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 10,
                  backgroundColor: softC(context),
                  valueColor: const AlwaysStoppedAnimation(kBlue),
                ),
              ),
            ]),
          ),
        ]);
      },
    );
  }
}

// ───────────── Learning Materials Page ─────────────
class MaterialsPage extends StatefulWidget {
  final Go go;
  final String? arg;
  const MaterialsPage({super.key, required this.go, this.arg});
  @override
  State<MaterialsPage> createState() => _MaterialsPageState();
}

class _MaterialsPageState extends State<MaterialsPage> {
  int idx = 0;
  bool saving = false;

  List<Module> get mods => _getSyncedModules();

  @override
  void initState() {
    super.initState();
    _syncArg();
  }

  @override
  void didUpdateWidget(covariant MaterialsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.arg != oldWidget.arg) _syncArg();
  }

  void _syncArg() {
    if (widget.arg != null && widget.arg!.isNotEmpty) {
      final found = mods.indexWhere((m) => m.id == widget.arg);
      if (found >= 0) idx = found;
    }
  }

  void _downloadPdfFile(Module m, int index) {
    final existingPdf = _resolveModulePdfUrl(m);
    if (existingPdf.isNotEmpty) {
      html.window.open(existingPdf, '_blank');
      return;
    }
    final cleanTitle = _cleanModuleTitle(m.title, m);
    final summaryText = _resolveModuleSummary(m);
    final bodyText = _resolveModuleBody(m, index);
    final pdfBytes = _buildRealPdfBytes(cleanTitle, _translateTopics(m.topics, m), summaryText, bodyText);
    final blob = html.Blob([pdfBytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final fileName = '${cleanTitle.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_')}.pdf';
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', fileName)
      ..click();
    html.Url.revokeObjectUrl(url);
    anchor.remove();
    showToast(context, tr('PDF module downloaded!'));
  }

  Future<void> _completeModule(Module m) async {
    if (saving) return;
    setState(() => saving = true);
    app.markModuleDone(m.id);
    try {
      await Repo.completeModule(m.id);
    } catch (_) {}
    if (mounted) {
      setState(() => saving = false);
      showToast(context, tr('+15 BP added to your jar!'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final currentMods = mods;
        if (currentMods.isEmpty) {
          return EmptyState(tr('No modules yet.'), icon: Icons.menu_book_rounded);
        }
        final safeIdx = idx.clamp(0, currentMods.length - 1);
        final m = currentMods[safeIdx];
        final cleanTitle = _cleanModuleTitle(m.title, m);
        final isDone = app.done.contains(m.id);
        final ytUrl = _resolveModuleYoutube(m, safeIdx);
        final displayBody = _resolveModuleBody(m, safeIdx);

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            tr('Learning Materials'),
            subtitle: tr('Select a module to read materials, download PDFs, and watch videos.'),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (int i = 0; i < currentMods.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: app.done.contains(currentMods[i].id)
                        ? Icon(Icons.check_circle_rounded, size: 16, color: i == safeIdx ? Colors.white : kGreen)
                        : null,
                    label: Text(_cleanModuleTitle(currentMods[i].title, currentMods[i])),
                    selected: i == safeIdx,
                    selectedColor: kBlue,
                    labelStyle: TextStyle(
                      color: i == safeIdx ? Colors.white : null,
                      fontWeight: FontWeight.w800,
                    ),
                    onSelected: (_) => setState(() => idx = i),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          CCard(
            padding: const EdgeInsets.all(22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(cleanTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    if (m.topics.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${_isEn ? 'Topics' : 'Topik'}: ${_translateTopics(m.topics, m)}',
                        style: TextStyle(color: muted(context), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ]),
                ),
                const SizedBox(width: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  OutlinedButton.icon(
                    onPressed: () => _downloadPdfFile(m, safeIdx),
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 18, color: kRed),
                    label: Text(_isEn ? 'Download PDF' : 'Unduh PDF'),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: isDone ? kGreen : kBlue),
                    onPressed: (isDone || saving) ? null : () => _completeModule(m),
                    icon: Icon(isDone ? Icons.check_circle_rounded : Icons.task_alt_rounded, size: 18),
                    label: Text(
                      isDone
                          ? (_isEn ? 'Completed (+15 BP)' : 'Selesai (+15 BP)')
                          : (_isEn ? 'Mark as Completed (+15 BP)' : 'Tandai Selesai (+15 BP)'),
                    ),
                  ),
                ]),
              ]),
              if (ytUrl.isNotEmpty) ...[
                const Divider(height: 28),
                Text(
                  _isEn ? 'Video Lesson' : 'Video Pembelajaran',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const SizedBox(height: 10),
                _InlineYoutubePlayer(url: ytUrl),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.play_circle_fill_rounded, color: kRed, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SelectableText(
                      ytUrl,
                      style: const TextStyle(color: kBlue, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => html.window.open(ytUrl, '_blank'),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: Text(_isEn ? 'Watch on YouTube' : 'Tonton di YouTube'),
                  ),
                ]),
              ],
              const Divider(height: 28),
              RichContent(displayBody),
              const Divider(height: 28),
              Row(children: [
                if (safeIdx > 0)
                  OutlinedButton(
                    onPressed: () => setState(() => idx = safeIdx - 1),
                    child: Text(_isEn ? '← Previous' : '← Sebelumnya'),
                  ),
                const Spacer(),
                if (safeIdx < currentMods.length - 1)
                  ElevatedButton(
                    onPressed: () => setState(() => idx = safeIdx + 1),
                    child: Text(_isEn ? 'Next →' : 'Selanjutnya →'),
                  ),
              ]),
            ]),
          ),
        ]);
      },
    );
  }
}