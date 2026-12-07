import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as m show Text;
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<String> langNotifier = ValueNotifier<String>('en');
bool get isId => langNotifier.value == 'id';

Future<void> initLang() async {
  try {
    final sp = await SharedPreferences.getInstance();
    final v = sp.getString('lang');
    if (v == 'en' || v == 'id') langNotifier.value = v!;
  } catch (_) {}
}

Future<void> setLang(String v) async {
  langNotifier.value = v;
  try {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('lang', v);
  } catch (_) {}
}

String tr(String s) {
  if (isId) {
    final d = _toId[s];
    if (d != null) return d;
    for (final p in _patternsToId) {
      final mt = p.re.firstMatch(s);
      if (mt != null) return p.build(mt);
    }
    return s;
  } else {
    final d = _toEn[s];
    if (d != null) return d;
    for (final p in _patternsToEn) {
      final mt = p.re.firstMatch(s);
      if (mt != null) return p.build(mt);
    }
    return s;
  }
}

class Text extends StatelessWidget {
  const Text(this.data, {super.key, this.style, this.textAlign, this.maxLines, this.overflow});
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
        valueListenable: langNotifier,
        builder: (_, __, ___) =>
            m.Text(tr(data), style: style, textAlign: textAlign, maxLines: maxLines, overflow: overflow),
      );
}

class LangSwitch extends StatelessWidget {
  const LangSwitch({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (_, v, __) => PopupMenuButton<String>(
        tooltip: v == 'id' ? 'Bahasa' : 'Language',
        onSelected: setLang,
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'en', child: m.Text('🇬🇧  English')),
          PopupMenuItem(value: 'id', child: m.Text('🇮🇩  Bahasa Indonesia')),
        ],
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.translate_rounded, size: 16),
            const SizedBox(width: 4),
            m.Text(v.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}

class _Pat {
  final RegExp re;
  final String Function(RegExpMatch) build;
  _Pat(String pattern, this.build) : re = RegExp('^$pattern\$', dotAll: true);
}

final List<_Pat> _patternsToId = [
  _Pat(r'Hello, (.+)!', (m) => 'Halo, ${m[1]}!'),
  _Pat(r'Hello, (.+)! 👋', (m) => 'Halo, ${m[1]}! 👋'),
  _Pat(r'Welcome, (.+)!', (m) => 'Selamat datang, ${m[1]}!'),
  _Pat(r'Log In as (.+)', (m) => 'Masuk sebagai ${tr(m[1]!)}'),
  _Pat(r'Log in as (.+)', (m) => 'Masuk sebagai ${tr(m[1]!)}'),
  _Pat(r'Register as (.+)', (m) => 'Daftar sebagai ${tr(m[1]!)}'),
  _Pat(r'(\d+)/(\d+) modules completed', (m) => '${m[1]}/${m[2]} modul selesai'),
  _Pat(r'(\d+) days?', (m) => '${m[1]} hari'),
  _Pat(r'(\d+) stars?', (m) => '${m[1]} bintang'),
  _Pat(r'Question (\d+) of (\d+)', (m) => 'Soal ${m[1]} dari ${m[2]}'),
  _Pat(r'Question (\d+)', (m) => 'Soal ${m[1]}'),
  _Pat(r'Your answer: (.+)', (m) => 'Jawabanmu: ${m[1]}'),
  _Pat(r'Correct answer: (.+)', (m) => 'Jawaban benar: ${m[1]}'),
  _Pat(r'Your score: (\d+)/100\s+\((\d+)/(\d+) correct\)', (m) => 'Nilaimu: ${m[1]}/100  (${m[2]}/${m[3]} benar)'),
  _Pat(r'Score (\d+)', (m) => 'Nilai ${m[1]}'),
  _Pat(r'Ready for (.+)\?', (m) => 'Siap mengerjakan ${m[1]}?'),
  _Pat(r'(\d+) Hint Tokens Available', (m) => '${m[1]} Token Hint Tersedia'),
  _Pat(r'Topics: (.+)', (m) => 'Topik: ${m[1]}'),
];

final List<_Pat> _patternsToEn = [
  _Pat(r'Selamat datang, (.+)! Pusat kendali penuh sistem Codigoo RPL\.',
      (m) => 'Welcome, ${m[1]}! Full control center for Codigoo RPL system.'),
  _Pat(r'Selamat datang, (.+)!', (m) => 'Welcome, ${m[1]}!'),
  _Pat(r'Halo, (.+)! 👋', (m) => 'Hello, ${m[1]}! 👋'),
  _Pat(r'Halo, (.+)!', (m) => 'Hello, ${m[1]}!'),
  _Pat(r'Masuk sebagai (.+)', (m) => 'Log In as ${tr(m[1]!)}'),
  _Pat(r'Daftar sebagai (.+)', (m) => 'Register as ${tr(m[1]!)}'),
  _Pat(r'(\d+)/(\d+) modul selesai', (m) => '${m[1]}/${m[2]} modules completed'),
  _Pat(r'(\d+) hari', (m) => '${m[1]} days'),
  _Pat(r'(\d+) bintang', (m) => '${m[1]} stars'),
  _Pat(r'Soal (\d+) dari (\d+)', (m) => 'Question ${m[1]} of ${m[2]}'),
  _Pat(r'Soal (\d+)', (m) => 'Question ${m[1]}'),
  _Pat(r'Jawabanmu: (.+)', (m) => 'Your answer: ${m[1]}'),
  _Pat(r'Jawaban benar: (.+)', (m) => 'Correct answer: ${m[1]}'),
  _Pat(r'Topik: (.+)', (m) => 'Topics: ${m[1]}'),
  _Pat(r'Siap untuk (.+)\?', (m) => 'Ready for ${m[1]}?'),
  _Pat(r'Skor: (\d+)/100 • Hadiah \+35 BP Sudah Diklaim', (m) => 'Score: ${m[1]}/100 • +35 BP Reward Claimed'),
  _Pat(r'Skor: (\d+)/100', (m) => 'Score: ${m[1]}/100'),
  _Pat(r'Skor Tertinggi kamu: (\d+)/100', (m) => 'Your Latest Score: ${m[1]}/100'),
  _Pat(r'(\d+) dari (\d+) benar', (m) => '${m[1]} of ${m[2]} correct'),
  _Pat(r'Gunakan Hint \((\d+) tersisa\)', (m) => 'Use Hint (${m[1]} left)'),
  _Pat(r'Kamu memiliki (\d+) Hint aktif \(maksimal 1 hint untuk setiap soal\)\.',
      (m) => 'You have ${m[1]} active Hints (max 1 hint per question).'),
  _Pat(r'(\d+) Hint Post Test Tersedia \(1 Hint / Soal\)', (m) => '${m[1]} Post Test Hints Available (1 Hint / Question)'),
  _Pat(r'Login Streak \((\d+)x Login\)', (m) => 'Login Streak (${m[1]}x Login)'),
];

const Map<String, String> _toId = {
  // Login & Register Page
  'Learn to Code, Shape Your Future': 'Belajar Coding, Bangun Masa Depanmu',
  'Learn to Code.\nBuild Your Future.': 'Belajar Coding.\nBangun Masa Depanmu.',
  'An interactive learning platform for Software Engineering (RPL) students and teachers.':
      'Platform pembelajaran interaktif untuk siswa dan guru Rekayasa Perangkat Lunak (RPL).',
  'Dino Quiz': 'Kuis Dino',
  'Modules & Videos': 'Modul & Video',
  'Daily Streak': 'Streak Harian',
  'Welcome back!': 'Selamat datang kembali!',
  'Log in to continue learning.': 'Masuk untuk melanjutkan belajar.',
  'Create an account': 'Buat akun baru',
  'Register to start learning.': 'Daftar untuk mulai belajar.',
  'Student': 'Siswa',
  'Teacher': 'Guru',
  'Admin': 'Admin',
  'Full Name': 'Nama Lengkap',
  'Class': 'Kelas',
  'School': 'Sekolah',
  'Subject': 'Mata Pelajaran',
  'Email': 'Email',
  'Password': 'Kata Sandi',
  "Don't have an account? Register": 'Belum punya akun? Daftar',
  'Already have an account? Log In': 'Sudah punya akun? Masuk',
  'Already have an account? Log in': 'Sudah punya akun? Masuk',

  // Navigation & Auth
  'Home': 'Beranda',
  'Dashboard': 'Dasbor',
  'Pre Test': 'Pre Test',
  'Materials': 'Materi',
  'Post Test': 'Post Test',
  'BP Jar': 'Toples BP',
  'AI Assistant': 'Asisten AI',
  '3D Lab': 'Lab 3D',
  'Projects': 'Proyek',
  'Profile': 'Profil',
  'My Profile': 'Profil Saya',
  'Reports': 'Laporan',
  'Pre / Post Tests': 'Pre / Post Test',
  'User Management': 'Manajemen Pengguna',
  'System Logs': 'Log Sistem',
  'Log out': 'Keluar',
  'Dark mode': 'Mode Gelap',
  'Language': 'Bahasa',
  'Modules': 'Modul',
  'Post Test avg': 'Post Test',
  'Best streak': 'Streak Terbaik',
  'Login Streak': 'Streak Login',
  'Teacher • Software Engineering (RPL)': 'Guru • Rekayasa Perangkat Lunak (RPL)',
  'Student • Software Engineering (RPL)': 'Siswa • Rekayasa Perangkat Lunak (RPL)',
  'Your teacher profile for the Software Engineering (RPL) program.':
      'Profil guru Anda untuk program keahlian Rekayasa Perangkat Lunak (RPL).',
  'Your student profile for the Software Engineering (RPL) program.':
      'Profil siswa kamu untuk program keahlian Rekayasa Perangkat Lunak (RPL).',
  'Search modules or menus...': 'Cari modul atau menu...',
  'Keep Going!': 'Terus Semangat!',
  'Great Teachers,\nGreat Students!': 'Guru Hebat,\nSiswa Hebat!',
  'Teacher | RPL': 'Guru | RPL',
  'Student | RPL': 'Siswa | RPL',

  // Teacher Pages (EN -> ID)
  'Students': 'Siswa',
  'Students (Click Details)': 'Siswa (Klik Detail)',
  'Avg. progress': 'Rata-rata progres',
  'Avg. pre test': 'Rata-rata pre test',
  'Avg. post test': 'Rata-rata post test',
  'Student Reports': 'Laporan Siswa',
  'Progress': 'Progres',
  'Post avg': 'Rata post',
  'Search student...': 'Cari nama siswa...',
  'All classes': 'Semua kelas',
  'Refresh': 'Muat Ulang',
  'Add Module': 'Tambah Modul',
  'Add Question': 'Tambah Soal',
  'Has video': 'Ada video',
  'File uploaded': 'File terunggah',
  'Analyze student scores & progress': 'Analisis nilai & progres murid',
  'Manage & edit module materials': 'Kelola & edit materi modul',
  'Manage & edit question bank': 'Kelola & edit bank soal',

  // Home & Materials
  'Learning Progress': 'Progres Belajar',
  'Streak': 'Streak',
  'BP': 'BP',
  'Stars': 'Bintang',
  'Ready to learn something new today? Pick a menu on the left and let us go!':
      'Siap belajar hal baru hari ini? Pilih menu di sebelah kiri dan ayo mulai!',
  'Test initial understanding via interactive quiz': 'Uji pemahaman awal lewat kuis interaktif',
  'Test initial understanding via Dino Game': 'Uji pemahaman awal lewat Dino Game',
  'Study Software Engineering (RPL) modules': 'Pelajari materi modul RPL',
  'Final evaluation of module mastery': 'Evaluasi akhir pencapaian modul',
  'Learning Materials': 'Materi Pembelajaran',
  'Select a module to read materials, download PDFs, and watch videos.':
      'Pilih modul untuk membaca materi, mengunduh PDF, dan menonton video.',
  'Select a module to read materials, download handouts, and watch videos.':
      'Pilih modul untuk membaca materi, mengunduh modul, dan menonton video.',
  'Download PDF': 'Unduh PDF',
  'PDF module downloaded!': 'File PDF modul berhasil diunduh!',
  'Module file downloaded!': 'File modul berhasil diunduh!',
  'Completed': 'Selesai',
  'Mark as Completed': 'Tandai Selesai',
  'Completed (+15 BP)': 'Selesai (+15 BP)',
  'Mark as Completed (+15 BP)': 'Tandai Selesai (+15 BP)',
  'Video Lesson': 'Video Pembelajaran',
  'Watch on YouTube': 'Tonton di YouTube',
  '← Previous': '← Sebelumnya',
  'Next →': 'Berikutnya →',
  '+5 BP added to your jar!': '+5 BP masuk ke toplesmu!',
  '+15 BP added to your jar!': '+15 BP ditambahkan ke Toples BP!',
  'No modules yet.': 'Belum ada modul.',

  // Pre Test & Post Test
  'Discover what you already know before you start learning.': 'Cari tahu apa yang sudah kamu ketahui sebelum mulai belajar.',
  'Ready for your Pre Test?': 'Siap Mengerjakan Pre Test?',
  'Measure and practice your initial understanding of Software Engineering anytime with unlimited attempts.':
      'Ukur dan latih pemahaman awalmu tentang materi RPL kapan saja tanpa batas pengerjaan.',
  '5 HOTS questions covering all learning modules.': '5 Soal HOTS mencakup seluruh materi pembelajaran.',
  'The Dino game opens and a question pops up after every 2 cactus jumps.':
      'Game Dino akan terbuka dan soal muncul setiap 2 lompatan kaktus.',
  'Obstacles only make the dino stumble without ending the game.':
      'Rintangan hanya membuat dino tersandung tanpa mengakhiri game.',
  'Pre Test can be practiced freely as many times as you like.': 'Pre Test bebas dikerjakan berkali-kali untuk latihan.',
  '+35 BP added after completing the Pre Test.': '+35 BP setelah menyelesaikan Pre Test.',
  'Start Working': 'Mulai Mengerjakan',
  'Practice Again': 'Latihan Lagi',
  'Pre Test completed!': 'Pre Test selesai!',
  'Great start! Now explore the learning modules.': 'Awal yang bagus! Sekarang jelajahi modul pembelajaran.',
  'Go to Materials': 'Ke Materi',
  'Higher-order thinking questions to show how far you have grown.': 'Uji tingkat pemahaman materi melalui 5 soal analisis HOTS.',
  'Open Test': 'Buka Test',
  '← All tests': '← Semua tes',
  'Solve 5 HOTS case-study questions carefully to achieve your highest score.':
      'Kerjakan 5 soal studi kasus HOTS dengan teliti untuk mendapatkan skor maksimal.',
  '5 HOTS Programming & SDLC analytical questions.': '5 Soal Analisis HOTS Pemrograman & SDLC.',
  'Percentage-based scoring (0 - 100).': 'Penilaian skor berbasis persentase (0 - 100).',
  'Detailed answer review and explanations provided at the end.': 'Review jawaban dan penjelasan langsung diberikan di akhir tes.',
  '+40 BP added after completing the Post Test.': '+40 BP setelah menyelesaikan Post Test.',
  'Back to Post Tests': 'Kembali ke Post Test',
  'Open BP Jar': 'Buka Toples BP',
  'Review': 'Tinjau',
  'Back': 'Kembali',
  'Next': 'Berikutnya',
  'Submit answers': 'Kirim jawaban',

  // BP Jar
  'Complete modules (+5 BP), Pre Test (+35 BP), and Post Test (+40 BP). Earn +10% bonus with a 3-day streak!':
      'Selesaikan tiap modul (+5 BP), Pre Test (+35 BP), dan Post Test (+40 BP). Bonus +10% jika Streak 3 hari!',
  'How to earn BP': 'Cara Mendapatkan BP',
  'Redeem BP Rewards': 'Variasi Penukaran Poin BP',
  'Choose a reward package based on your current BP balance:': 'Pilih paket penukaran sesuai poin BP yang kamu miliki:',
  'Need 100 BP': 'Butuh 100 BP',
  'Need 150 BP': 'Butuh 150 BP',
  'Redeem Remedial Ticket (100 BP)': 'Tukar Tiket Remedial (100 BP)',
  'Redeem Remedial + Hint Token (150 BP)': 'Tukar Remedial + Token Hint (150 BP)',

  // AI Assistant
  'Stuck on something? Ask Codi about any topic.': 'Bingung soal sesuatu? Tanyakan apa saja ke Codi.',
  'Codi is thinking...': 'Codi sedang berpikir...',
  'Ask a question...': 'Tulis pertanyaan...',
  'Gemini AI Connected': 'Gemini AI Terhubung',
  'Smart AI Ready': 'Smart AI Siap',
  'AI Connection Settings': 'Pengaturan Koneksi AI',
  'Enter your Google Gemini API Key so Codi connects directly to real-time AI.':
      'Masukkan Google Gemini API Key kamu agar Codi terhubung langsung ke AI real-time.',
  'What is an algorithm and how does it work?': 'Apa itu algoritma dan bagaimana cara kerjanya?',
  'Explain the difference between a class and an object': 'Jelaskan perbedaan antara class dan object',
  'What is a primary key and a foreign key?': 'Apa itu primary key dan foreign key?',
  'How does JWT authentication work?': 'Bagaimana cara kerja autentikasi JWT?',

  // 3D Lab
  'RPL Interactive 3D Hardware & Network Lab': 'Lab Interaktif 3D Perangkat Keras & Jaringan RPL',
  'Interactive simulation of PC hardware, Server Racks, IoT Robotics, and Network Topology. Rotate, zoom, explode parts, and tap components.':
      'Simulasi interaktif perangkat keras PC, Rack Server, IoT Robotics, dan Topologi Jaringan. Putar, zoom, bongkar komponen (Exploded View), dan klik bagian objek.',
  'PC Hardware & Architecture': 'Hardware & Arsitektur PC',
  'Cloud & Server Infrastructure': 'Infrastruktur Cloud & Server',
  'IoT & Embedded Systems': 'IoT & Sistem Tertanam',
  'Networking & Cybersecurity': 'Jaringan & Keamanan Siber',
  'Click any component (Monitor, GPU, Motherboard, Keyboard) or toggle Exploded View to inspect inside.':
      'Klik komponen (Monitor, GPU, Motherboard, Keyboard) atau aktifkan Exploded View untuk melihat isi PC.',
  'Explore an industrial server rack: Top-of-Rack Switch, 4x Blade Server Nodes, and Redundant UPS.':
      'Eksplorasi rak server industri: Top-of-Rack Switch, 4x Blade Server Nodes, dan Unit Catu Daya UPS.',
  'Simulate IoT hardware: ESP32/ARM Microcontroller Board, Sensor Module, and 3-Axis Robotic Arm.':
      'Simulasi perangkat keras IoT: Papan Mikrokontroler ESP32/ARM, Modul Sensor, dan Lengan Robotik 3-Axis.',
  'Visualize live data packets flowing from Client Nodes through a Hardware Firewall to the Core Router.':
      'Visualisasi lalu lintas paket data dari Client Nodes melewati Hardware Firewall menuju Core Router.',
  'Explode Parts': 'Bongkar (Exploded)',
  'Assemble Parts': 'Satukan Komponen',
  'Tap any 3D component above (or select a component chip below) to view its technical specifications and function.':
      'Klik salah satu komponen objek 3D di atas (atau pilih chip komponen di bawah) untuk melihat spesifikasi & fungsi teknisnya.',
};

const Map<String, String> _toEn = {
  // Login & Register Page
  'Belajar Coding, Bangun Masa Depanmu': 'Learn to Code, Shape Your Future',
  'Belajar Coding.\nBangun Masa Depanmu.': 'Learn to Code.\nBuild Your Future.',
  'Platform pembelajaran interaktif untuk siswa dan guru Rekayasa Perangkat Lunak (RPL).':
      'An interactive learning platform for Software Engineering (RPL) students and teachers.',
  'Kuis Dino': 'Dino Quiz',
  'Modul & Video': 'Modules & Videos',
  'Streak Harian': 'Daily Streak',
  'Selamat datang kembali!': 'Welcome back!',
  'Masuk untuk melanjutkan belajar.': 'Log in to continue learning.',
  'Buat akun baru': 'Create an account',
  'Daftar untuk mulai belajar.': 'Register to start learning.',
  'Siswa': 'Student',
  'Guru': 'Teacher',
  'Kelas': 'Class',
  'Sekolah': 'School',
  'Mata Pelajaran': 'Subject',
  'Kata Sandi': 'Password',
  'Belum punya akun? Daftar': "Don't have an account? Register",
  'Sudah punya akun? Masuk': 'Already have an account? Log In',

  // Reverse Indonesian -> English
  'Beranda': 'Home',
  'Dasbor': 'Dashboard',
  'Materi': 'Materials',
  'Laporan': 'Reports',
  'Toples BP': 'BP Jar',
  'Asisten AI': 'AI Assistant',
  'Lab 3D': '3D Lab',
  'Proyek': 'Projects',
  'Profil': 'Profile',
  'Profil Saya': 'My Profile',
  'Keluar': 'Log out',
  'Mode Gelap': 'Dark mode',
  'Bahasa': 'Language',
  'Modul': 'Modules',
  'Bintang': 'Stars',
  'Streak Terbaik': 'Best streak',
  'Streak Login': 'Login Streak',
  'Guru • Rekayasa Perangkat Lunak (RPL)': 'Teacher • Software Engineering (RPL)',
  'Siswa • Rekayasa Perangkat Lunak (RPL)': 'Student • Software Engineering (RPL)',
  'Profil guru Anda untuk program keahlian Rekayasa Perangkat Lunak (RPL).':
      'Your teacher profile for the Software Engineering (RPL) program.',
  'Profil siswa kamu untuk program keahlian Rekayasa Perangkat Lunak (RPL).':
      'Your student profile for the Software Engineering (RPL) program.',
  'Materi Pembelajaran': 'Learning Materials',
  'Materi Pembelajaran (Mode Guru)': 'Learning Materials (Teacher Mode)',
  'Pilih modul untuk membaca materi, mengunduh PDF, dan menonton video.':
      'Select a module to read materials, download PDFs, and watch videos.',
  'Unduh PDF': 'Download PDF',
  'Selesai (+15 BP)': 'Completed (+15 BP)',
  'Tandai Selesai (+15 BP)': 'Mark as Completed (+15 BP)',
  'Video Pembelajaran': 'Video Lesson',
  'Tonton di YouTube': 'Watch on YouTube',
  '← Sebelumnya': '← Previous',
  'Berikutnya →': 'Next →',
  'Progres Belajar': 'Learning Progress',

  // Teacher Pages (ID -> EN)
  'Siswa (Klik Detail)': 'Students (Click Details)',
  'Rata-rata progres': 'Avg. progress',
  'Rata-rata pre test': 'Avg. pre test',
  'Rata-rata post test': 'Avg. post test',
  'Laporan Siswa': 'Student Reports',
  'Pantau laporan statistik dan hasil ujian seluruh siswa.':
      'Monitor statistical reports and exam results for all students.',
  'Pantau progres siswa dan kelola materi serta bank soal Pre/Post Test.':
      'Monitor student progress and manage learning materials and Pre/Post Test question banks.',
  'Pantau progress siswa dan kelola materi serta bank soal Pre/Post Test.':
      'Monitor student progress and manage learning materials and Pre/Post Test question banks.',
  'Analisis nilai & progres murid': 'Analyze student scores & progress',
  'Analisis nilai & progress murid': 'Analyze student scores & progress',
  'Kelola & edit materi modul': 'Manage & edit module materials',
  'Kelola & edit bank soal': 'Manage & edit question bank',
  'Kelola modul RPL, lihat isi materi, dan kelola video pembelajaran.':
      'Manage RPL modules, preview learning content, and manage video lessons.',
  'Tambah Modul': 'Add Module',
  'Ada video': 'Has video',
  'File terunggah': 'File uploaded',
  'Bank Soal Pre & Post Test': 'Pre & Post Test Question Bank',
  'Kelola, tambah, edit, dan hapus soal-soal ujian.': 'Manage, add, edit, and delete exam questions.',
  'Tambah Soal': 'Add Question',
  'Pre Test (Game Kuis Dino)': 'Pre Test (Dino Quiz Game)',
  'Cari nama siswa...': 'Search student...',
  'Semua kelas': 'All classes',
  'Muat Ulang': 'Refresh',

  // Pre Test & Post Test Indonesian -> English
  'Hint Terbuka': 'Hint Revealed',
  'Review Jawaban': 'Answer Review',
  'Kembali': 'Back',
  'Lanjut': 'Next',
  'Kirim Jawaban': 'Submit Answers',
  'Menghitung skor...': 'Calculating score...',
  'Pre Test Selesai!': 'Pre Test Completed!',
  '+35 BP ditambahkan ke BP Jar!': '+35 BP added to your BP Jar!',
  'Latihan selesai (Hadiah +35 BP sudah pernah diklaim).':
      'Practice completed (+35 BP reward has already been claimed).',
  '+35 BP ditambahkan ke BP Jar! Lanjutkan membaca materi untuk mengumpulkan BP berikutnya.':
      '+35 BP added to your BP Jar! Continue reading materials to collect more BP.',
  'Mode latihan selesai. Hadiah +35 BP hanya berlaku 1x pada percobaan pertama.':
      'Practice mode completed. The +35 BP reward applies only once on your first attempt.',
  '+35 BP ditambahkan ke BP Jar! Kamu bisa mencoba lagi kapan saja.':
      '+35 BP added to your BP Jar! You can try again anytime.',
  'Buka Materi Pembelajaran': 'Open Learning Materials',
  'Latihan Lagi': 'Practice Again',
  'Ulangi Pre Test': 'Retake Pre Test',
  'Skor Terakhir Kamu': 'Your Latest Score',
  'Coba Lagi': 'Try Again',
  'Coba Pre Test Lagi?': 'Try Pre Test Again?',
  'Latihan Pre Test (Game Dino)': 'Pre Test Practice (Dino Game)',
  'Mulai Latihan Dino': 'Start Dino Practice',
  'Siap Mengerjakan Pre Test?': 'Ready for your Pre Test?',
  'Ukur dan latih pemahaman awalmu tentang materi RPL kapan saja tanpa batas pengerjaan.':
      'Measure and practice your initial understanding of Software Engineering anytime with unlimited attempts.',
  'Terdapat 1 paket Pre Test berisi 5 Soal HOTS.': 'There is 1 Pre Test package containing 5 HOTS Questions.',
  '5 Soal HOTS mencakup materi pembelajaran.': '5 HOTS questions covering learning modules.',
  'Game Dino akan terbuka dan kamu harus melompati 3 kaktus (Combo 3x) untuk membuka setiap soal.':
      'The Dino game opens and you must jump over 3 cacti (Combo 3x) to unlock each question.',
  'Game Dino akan terbuka dan kamu harus melompati 3 kaktus untuk membuka setiap soal.':
      'The Dino game opens and you must jump over 3 cacti to unlock each question.',
  'Kamu memiliki 3 Nyawa. Menabrak kaktus akan mengurangi 1 nyawa.':
      'You have 3 Lives. Hitting a cactus deducts 1 life.',
  'Hadiah +35 BP diberikan 1 kali pada percobaan pertama (pengulangan berikutnya bersifat latihan).':
      '+35 BP reward is granted once on your first attempt (subsequent retries are for practice).',
  'Pre Test bebas dikerjakan berkali-kali untuk latihan.':
      'Pre Test can be practiced freely as many times as you like.',
  '+35 BP setelah menyelesaikan Pre Test.': '+35 BP added after completing the Pre Test.',
  'Mulai Ulang Pre Test': 'Restart Pre Test',
  'Mulai Mengerjakan': 'Start Working',
  'Uji tingkat pemahaman materi melalui 5 soal analisis HOTS.':
      'Test your mastery level through 5 HOTS analytical questions.',
  '← Semua Test': '← All Tests',
  'Remedial Selesai': 'Remedial Completed',
  'Post Test Selesai': 'Post Test Completed',
  '+30 BP ditambahkan ke BP Jar!': '+30 BP added to your BP Jar!',
  '+30 BP ditambahkan! Terus tingkatkan pemahamanmu.': '+30 BP added! Keep improving your mastery.',
  '+40 BP ditambahkan! Terus tingkatkan pemahamanmu.': '+40 BP added! Keep improving your mastery.',
  'Kembali ke Post Test': 'Back to Post Tests',
  'Buka BP Jar': 'Open BP Jar',
  'LULUS': 'PASSED',
  'SELESAI': 'COMPLETED',
  'Post Test telah dikerjakan. Kamu bisa menukar 100 BP untuk Tiket Remedial atau 150 BP untuk Tiket Remedial + 5 Hint (1 hint per soal) di menu BP Jar.':
      'Post Test has been completed. You can redeem 100 BP for a Remedial Ticket or 150 BP for a Remedial Ticket + 5 Hints (1 hint per question) in the BP Jar menu.',
  'Post Test telah dikerjakan. Jika nilai <100, kamu bisa menukar 100 BP di menu BP Jar untuk 1x kesempatan Remedial.':
      'Post Test has been completed. If your score is <100, you can redeem 100 BP in BP Jar for 1 Remedial attempt.',
  'Selamat! Kamu memperoleh nilai sempurna 100.': 'Congratulations! You achieved a perfect score of 100.',
  'Ke BP Jar (Tukar Remedial)': 'Go to BP Jar (Redeem Remedial)',
  'Kesempatan Remedial Siap': 'Remedial Opportunity Ready',
  'Kerjakan 5 soal studi kasus HOTS dengan teliti untuk mendapatkan skor maksimal.':
      'Solve 5 HOTS case-study questions carefully to achieve your highest score.',
  '5 Soal Analisis HOTS Pemrograman & SDLC.': '5 HOTS Programming & SDLC analytical questions.',
  'Penilaian skor berbasis persentase (0 - 100).': 'Percentage-based scoring (0 - 100).',
  'Review jawaban dan penjelasan langsung diberikan di akhir tes.':
      'Detailed answer review and explanations provided at the end.',
  '+30 BP setelah menyelesaikan Post Test.': '+30 BP added after completing the Post Test.',
  '+40 BP setelah menyelesaikan Post Test.': '+40 BP added after completing the Post Test.',
  'Mulai Mengerjakan Remedial': 'Start Remedial Test',
  'Mulai Kerjakan': 'Start Working',
  'Post Test Akhir RPL': 'Final RPL Post Test',
  '5 Soal HOTS Pemrograman & SDLC': '5 HOTS Programming & SDLC Questions',
  '5 Soal HOTS': '5 HOTS Questions',
  'Buka Test': 'Open Test',

  // BP Jar Indonesian -> English
  'Kumpulkan maksimal 150 BP dari Login Streak (+10 BP), Pre Test 1x (+35 BP), dan Modul (+15 BP/modul).':
      'Collect up to 150 BP from Login Streak (+10 BP), Pre Test 1x (+35 BP), and Modules (+15 BP/module).',
  'TOPLES PENUH — SIAP TUKAR!': 'JAR FULL — READY TO REDEEM!',
  'SIAP TUKAR TIKET REMEDIAL': 'READY TO REDEEM REMEDIAL TICKET',
  'KUMPULKAN BP': 'COLLECT BP',
  'Tukar 150 BP untuk Tiket Remedial + 5 Hint (1 per Soal)':
      'Redeem 150 BP for Remedial Ticket + 5 Hints (1 per Question)',
  'Pre Test (1x Klaim Hadiah)': 'Pre Test (1x Reward Claim)',
  'Diklaim (+35 BP)': 'Claimed (+35 BP)',
  'Tukarkan BP untuk mengulang Post Test (Remedial) atau membuka 1 Hint pada setiap soal Post Test (5 soal):':
      'Redeem BP to retake the Post Test (Remedial) or unlock 1 Hint per Post Test question (5 questions):',
  'Tiket Remedial berhasil ditukar!': 'Remedial Ticket redeemed successfully!',
  'Tiket Remedial sudah aktif untuk tes ini.': 'Remedial Ticket is already active for this test.',
  'Tukar Tiket Remedial (100 BP)': 'Redeem Remedial Ticket (100 BP)',
  'Butuh 100 BP': 'Need 100 BP',
  'Tiket Remedial + 5 Hint (1 Hint per Soal) aktif!': 'Remedial Ticket + 5 Hints (1 Hint per Question) activated!',
  'Paket Remedial + Hint sudah aktif untuk tes ini.': 'Remedial + Hint package is already active for this test.',
  'Tukar Remedial + 5 Hint Post Test (150 BP)': 'Redeem Remedial + 5 Post Test Hints (150 BP)',
  'Butuh 150 BP': 'Need 150 BP',

  // 3D Lab Indonesian -> English
  'Lab Interaktif 3D Perangkat Keras & Jaringan RPL': 'RPL Interactive 3D Hardware & Network Lab',
  'Simulasi interaktif perangkat keras PC, Rack Server, IoT Robotics, dan Topologi Jaringan. Putar, zoom, bongkar komponen (Exploded View), dan klik bagian objek.':
      'Interactive simulation of PC hardware, Server Racks, IoT Robotics, and Network Topology. Rotate, zoom, explode parts, and tap components.',
  'Hardware & Arsitektur PC': 'PC Hardware & Architecture',
  'Infrastruktur Cloud & Server': 'Cloud & Server Infrastructure',
  'IoT & Sistem Tertanam': 'IoT & Embedded Systems',
  'Jaringan & Keamanan Siber': 'Networking & Cybersecurity',
  'Klik komponen (Monitor, GPU, Motherboard, Keyboard) atau aktifkan Exploded View untuk melihat isi PC.':
      'Click any component (Monitor, GPU, Motherboard, Keyboard) or toggle Exploded View to inspect inside.',
  'Eksplorasi rak server industri: Top-of-Rack Switch, 4x Blade Server Nodes, dan Unit Catu Daya UPS.':
      'Explore an industrial server rack: Top-of-Rack Switch, 4x Blade Server Nodes, and Redundant UPS.',
  'Simulasi perangkat keras IoT: Papan Mikrokontroler ESP32/ARM, Modul Sensor, dan Lengan Robotik 3-Axis.':
      'Simulate IoT hardware: ESP32/ARM Microcontroller Board, Sensor Module, and 3-Axis Robotic Arm.',
  'Visualisasi lalu lintas paket data dari Client Nodes melewati Hardware Firewall menuju Core Router.':
      'Visualize live data packets flowing from Client Nodes through a Hardware Firewall to the Core Router.',
  'Satukan Komponen': 'Assemble Parts',
  'Bongkar (Exploded)': 'Explode Parts',
  'Klik salah satu komponen objek 3D di atas (or select a component chip below) untuk melihat spesifikasi & fungsi teknisnya.':
      'Tap any 3D component above (or select a component chip below) to view its technical specifications and function.',

  // Admin
  'Admin Dashboard': 'Admin Dashboard',
  'Total Siswa': 'Total Students',
  'Total Guru': 'Total Teachers',
  'Total Admin': 'Total Admins',
  'Modul Aktif': 'Active Modules',
  'Tambah User': 'Add User',
  'Nama Lengkap': 'Full Name',
  'Kelas / Divisi': 'Class / Division',
  'Role': 'Role',
  'Aksi': 'Action',
  'Batal': 'Cancel',
  'Simpan': 'Save',
};