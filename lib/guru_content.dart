import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'app_state.dart';
import 'data.dart';
import 'repo.dart';
import 'media.dart';
import 'theme.dart';
import 'widgets.dart';

bool get _isEn => langNotifier.value == 'en';

const Map<String, Map<String, dynamic>> _enContentQuestionTranslations = {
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
  'post_q1': {
    'prompt': '1. An e-commerce app crashes during peak transaction traffic. What is the best computational decomposition step?',
    'options': ['Separate search from checkout services & optimize RAM memory', 'Immediately buy new servers without changing code', 'Remove the product search feature', 'Rewrite the entire app in another language'],
    'explanation': 'Decomposition isolates system load into independent, manageable modules.',
  },
  'post_q2': {
    'prompt': '2. In OOP, if a customer balance attribute can be modified freely from outside the class without validation, which pillar is violated?',
    'options': ['Encapsulation', 'Inheritance', 'Polymorphism', 'Abstraction'],
    'explanation': 'Encapsulation protects sensitive state using private modifiers and controlled getters/setters.',
  },
  'post_q3': {
    'prompt': '3. A library database query runs slowly because there are no relationships between tables. What is the most effective SQL solution?',
    'options': ['Add Primary Keys, Foreign Keys, and use INNER JOIN queries', 'Merge all columns into one giant table', 'Delete the borrowing table', 'Run the DROP TABLE command'],
    'explanation': 'Primary Keys and Foreign Keys enforce relational integrity and optimize JOIN queries.',
  },
  'post_q4': {
    'prompt': '4. The "Buy" button does not respond and the layout breaks on smartphone screens. What is the best Front-End fix?',
    'options': ['Fix the JS DOM Event Listener and add CSS3 Media Queries', 'Replace HTML5 with a static PDF', 'Delete the CSS3 and JS files', 'Change the button background color'],
    'explanation': 'JS event listeners handle user interactions while CSS3 Media Queries ensure responsive layouts.',
  },
  'post_q5': {
    'prompt': '5. A financial app requires secure, stateless client-server communication. What is the best API architecture?',
    'options': ['RESTful API with proper HTTP methods & JWT Header authentication', 'Use a local database without an API', 'Use HTTP DELETE for user login', 'Send passwords via URL query parameters'],
    'explanation': 'Stateless REST APIs verify identity per request using signed JWT Authorization headers.',
  },
};

Question _localizeContentQuestion(Question q) {
  if (!_isEn) return q;
  final trData = _enContentQuestionTranslations[q.id];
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

// Helper URL YouTube Modul
String _getModuleYoutubeUrl(Module m) {
  if (m.videoUrl.trim().isNotEmpty) return m.videoUrl;
  final code = m.code.toLowerCase().replaceAll(' ', '').replaceAll('-', '');
  if (m.position == 1 || code.contains('mod01') || code.contains('modul01')) {
    return 'https://youtu.be/60K7zxIjHQo?si=Hd4q3Te42XjmGzyT';
  }
  if (m.position == 2 || code.contains('mod02') || code.contains('modul02')) {
    return 'https://youtu.be/1PjHsUnOkes?si=vVCww69PMg2X7mSC';
  }
  if (m.position == 3 || code.contains('mod03') || code.contains('modul03')) {
    return 'https://youtu.be/V02WnfI1PnM?si=HPKwMAXV9x-g7TgA';
  }
  if (m.position == 4 || code.contains('mod04') || code.contains('modul04')) {
    return 'https://youtu.be/RUTV_5m4VeI?si=-VHSP1JR0BofOTmC';
  }
  if (m.position == 5 || code.contains('mod05') || code.contains('modul05')) {
    return 'https://youtu.be/vQJJ_K1JbEA?si=dB_Lj0KViN_-vRrR';
  }
  return 'https://youtu.be/60K7zxIjHQo?si=Hd4q3Te42XjmGzyT';
}

// ═════════════ Teacher: Materials ═════════════
class TeacherMaterialsPage extends StatelessWidget {
  const TeacherMaterialsPage({super.key});

  Future<void> _edit(BuildContext context, Module? m) async {
    final code = TextEditingController(text: m?.code ?? 'MOD-${(app.modules.length + 1).toString().padLeft(2, '0')}');
    final title = TextEditingController(text: m?.title ?? '');
    final topics = TextEditingController(text: m?.topics ?? '');
    final content = TextEditingController(text: m?.content ?? '');
    final video = TextEditingController(text: m != null ? _getModuleYoutubeUrl(m) : '');
    String pdf = m?.pdfUrl ?? '';
    String pdfName = pdf.isEmpty ? '' : 'File attached';
    bool busy = false;

    await showDialog<void>(
      context: context,
      builder: (dctx) => StatefulBuilder(
        builder: (dctx, set) => AlertDialog(
          title: Text(m == null ? 'Add Material' : 'Edit Material'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: code, decoration: InputDecoration(labelText: tr('Code (e.g. Module 06)'))),
                const SizedBox(height: 10),
                TextField(controller: title, decoration: InputDecoration(labelText: tr('Title'))),
                const SizedBox(height: 10),
                TextField(controller: topics, minLines: 2, maxLines: 4, decoration: InputDecoration(labelText: tr('Topics'))),
                const SizedBox(height: 10),
                TextField(
                  controller: content,
                  minLines: 8,
                  maxLines: 16,
                  decoration: InputDecoration(
                    labelText: tr('Content'),
                    helperText: tr('Use "# Heading", "- bullet", **bold** and ``` for code blocks.'),
                    helperMaxLines: 2,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(controller: video, decoration: InputDecoration(labelText: tr('YouTube link'))),
                const SizedBox(height: 12),
                Row(children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final r = await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'xls', 'xlsx', 'txt', 'zip', 'png', 'jpg', 'jpeg', 'mp4'],
                          withData: true);
                      if (r == null || r.files.single.bytes == null) return;
                      set(() => busy = true);
                      try {
                        pdf = await Repo.uploadFile(r.files.single.bytes!, r.files.single.name);
                        pdfName = r.files.single.name;
                      } catch (e) {
                        if (dctx.mounted) showToast(dctx, cleanError(e));
                      }
                      set(() => busy = false);
                    },
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text('Upload file'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(pdfName.isEmpty ? 'No file attached (a PDF is generated automatically)' : pdfName, style: const TextStyle(fontSize: 12))),
                  if (pdf.isNotEmpty) IconButton(onPressed: () => set(() { pdf = ''; pdfName = ''; }), icon: const Icon(Icons.close_rounded)),
                ]),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (title.text.trim().isEmpty) {
                        showToast(dctx, 'Title is required.');
                        return;
                      }
                      try {
                        await Repo.saveModule(Module(
                          id: m?.id ?? '',
                          position: m?.position ?? (app.modules.isEmpty ? 1 : app.modules.last.position + 1),
                          code: code.text.trim(),
                          title: title.text.trim(),
                          topics: topics.text.trim(),
                          content: content.text,
                          videoUrl: video.text.trim(),
                          pdfUrl: pdf,
                        ));
                        await app.refresh();
                        if (dctx.mounted) Navigator.pop(dctx);
                      } catch (e) {
                        if (dctx.mounted) showToast(dctx, cleanError(e));
                      }
                    },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _preview(BuildContext context, Module m) async {
    await showDialog<void>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text('${m.code} — ${m.title}'),
        content: SizedBox(
          width: 640,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Topik Pembelajaran', style: Theme.of(dctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(m.topics),
                const SizedBox(height: 16),
                Text('Isi Materi', style: Theme.of(dctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                RichContent(m.content),
                const SizedBox(height: 18),
                Text('Video Pembelajaran', style: Theme.of(dctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                VideoBox(_getModuleYoutubeUrl(m)),
                const SizedBox(height: 12),
                Row(children: [
                  const Icon(Icons.picture_as_pdf_rounded, color: kRed),
                  const SizedBox(width: 8),
                  Expanded(child: Text(m.pdfUrl.isEmpty ? 'PDF dapat dibuat otomatis dari materi.' : 'File materi tersedia untuk diunduh.')),
                  TextButton.icon(
                    onPressed: () => downloadModulePdf(m),
                    icon: const Icon(Icons.download_rounded),
                    label: const Text('Unduh PDF'),
                  ),
                ]),
              ],
            ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(dctx), child: const Text('Tutup'))],
      ),
    );
  }

  Future<void> _delete(BuildContext context, Module m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Delete material?'),
        content: Text('"${m.title}" will be removed for all students.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kRed), onPressed: () => Navigator.pop(d, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      try {
        await Repo.deleteModule(m.id);
        await app.refresh();
      } catch (e) {
        if (context.mounted) showToast(context, cleanError(e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final modules = getDefaultModules();
    modules.sort((a, b) => a.position.compareTo(b.position));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageTitle(
        'Materi Pembelajaran',
        subtitle: 'Kelola 5 modul RPL, lihat isi materi, unduh PDF, dan putar video pembelajaran yang juga tersedia di dashboard murid.',
        trailing: ElevatedButton.icon(onPressed: () => _edit(context, null), icon: const Icon(Icons.add_rounded), label: const Text('Tambah materi')),
      ),
      for (final m in modules)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CCard(
            child: Row(children: [
              CircleAvatar(backgroundColor: kBlue, child: Text('${m.position}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${m.code} — ${m.title}', style: const TextStyle(fontWeight: FontWeight.w900)),
                  Text(m.topics, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: muted(context), fontSize: 12)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, children: const [
                    Tag('Ada video', kind: 'ok'),
                    Tag('File terunggah', kind: 'ok'),
                  ]),
                ]),
              ),
              IconButton(tooltip: 'Lihat materi', onPressed: () => _preview(context, m), icon: const Icon(Icons.visibility_rounded, color: kGreen)),
              IconButton(tooltip: 'Edit', onPressed: () => _edit(context, m), icon: const Icon(Icons.edit_rounded, color: kBlue)),
              IconButton(tooltip: 'Delete', onPressed: () => _delete(context, m), icon: const Icon(Icons.delete_rounded, color: kRed)),
            ]),
          ),
        ),
    ]);
  }
}

// ═════════════ Teacher: Pre / Post tests ═════════════
class TeacherTestsPage extends StatefulWidget {
  const TeacherTestsPage({super.key});
  @override
  State<TeacherTestsPage> createState() => _TeacherTestsPageState();
}

class _TeacherTestsPageState extends State<TeacherTestsPage> {
  TestInfo? open;
  List<Question> qs = [];
  bool loading = false;

  // Bank Soal Pre Test Murid
  final Map<String, List<Question>> _testQuestions = {
    'pre': [
      Question(
        id: 'pre_q1',
        testId: 'pre',
        prompt: '1. Apa tahapan pertama dalam siklus pengembangan perangkat lunak (SDLC)?',
        options: ['Requirements Analysis', 'System Design', 'Testing', 'Deployment'],
        correct: 0,
        explanation: 'Tahapan SDLC diawali dengan analisis kebutuhan sistem.',
        level: 'HOTS',
      ),
      Question(
        id: 'pre_q2',
        testId: 'pre',
        prompt: '2. Sifat utama dari metodologi Waterfall adalah...',
        options: ['Linier & Sekuensial', 'Iteratif & Fleksibel', 'Tanpa Dokumentasi', 'Acak'],
        correct: 0,
        explanation: 'Waterfall bersifat sekuensial dari atas ke bawah.',
        level: 'HOTS',
      ),
      Question(
        id: 'pre_q3',
        testId: 'pre',
        prompt: '3. Di bawah ini yang merupakan keuntungan utama dari Framework Flutter adalah...',
        options: ['Cross-platform dengan single codebase', 'Hanya bisa running di Android', 'Perlu coding ulang tiap OS', 'Menggunakan bahasa C++ saja'],
        correct: 0,
        explanation: 'Flutter mendukung multiplatform dalam satu basis kode.',
        level: 'HOTS',
      ),
      Question(
        id: 'pre_q4',
        testId: 'pre',
        prompt: '4. Widget Flutter untuk menyusun elemen secara vertikal ke bawah adalah...',
        options: ['Column', 'Row', 'Stack', 'Container'],
        correct: 0,
        explanation: 'Column menyusun elemen secara vertikal.',
        level: 'HOTS',
      ),
      Question(
        id: 'pre_q5',
        testId: 'pre',
        prompt: '5. Fungsi utama dari perintah `flutter clean` adalah...',
        options: ['Menghapus folder build dan cache proyek', 'Menghapus kode Dart', 'Menginstal library baru', 'Menjalankan emulator'],
        correct: 0,
        explanation: '`flutter clean` membersihkan sisa kompilasi cache build.',
        level: 'HOTS',
      ),
    ],
    'post_1': [
      Question(
        id: 'post_q1',
        testId: 'post_1',
        prompt: '1. Sebuah aplikasi e-commerce mengalami kegagalan sistem saat puncak transaksi. Langkah dekomposisi komputasional terbaik adalah...',
        options: ['Memisahkan fungsi pencarian dari transaksi & mengoptimalkan memori RAM', 'Langsung membeli server baru tanpa ubah kode', 'Menghapus fitur pencarian produk', 'Mengganti bahasa pemrograman secara total'],
        correct: 0,
        explanation: 'Dekomposisi memisahkan beban sistem menjadi modul terisolasi.',
        level: 'HOTS',
      ),
      Question(
        id: 'post_q2',
        testId: 'post_1',
        prompt: '2. Dalam OOP, jika atribut saldo pelanggan dapat diubah bebas dari luar kelas tanpa validasi, pilar yang dilanggar adalah...',
        options: ['Encapsulation', 'Inheritance', 'Polymorphism', 'Abstraction'],
        correct: 0,
        explanation: 'Encapsulation menyembunyikan data sensitif menggunakan private modifier.',
        level: 'HOTS',
      ),
      Question(
        id: 'post_q3',
        testId: 'post_1',
        prompt: '3. Query database perpustakaan terasa lambat karena tidak ada relasi antar tabel. Solusi SQL paling efektif adalah...',
        options: ['Memasang Primary Key, Foreign Key, dan query INNER JOIN', 'Menggabungkan semua kolom ke 1 tabel tunggal', 'Menghapus tabel peminjaman', 'Menjalankan perintah DROP TABLE'],
        correct: 0,
        explanation: 'Primary Key dan Foreign Key menjaga integritas relasi RDBMS.',
        level: 'HOTS',
      ),
      Question(
        id: 'post_q4',
        testId: 'post_1',
        prompt: '4. Tombol "Beli" tidak merespons dan tampilan berantakan di layar smartphone. Solusi Front-End terbaik adalah...',
        options: ['Memperbaiki Event Listener JS DOM dan memasang Media Queries CSS3', 'Mengganti HTML5 dengan PDF', 'Menghapus file CSS3 & JS', 'Mengubah warna background tombol'],
        correct: 0,
        explanation: 'Event handling JS dan CSS3 Media Queries menangani interaksi serta responsivitas.',
        level: 'HOTS',
      ),
      Question(
        id: 'post_q5',
        testId: 'post_1',
        prompt: '5. Aplikasi finansial memerlukan komunikasi aman antar client-server secara stateless. Arsitektur API terbaik adalah...',
        options: ['RESTful API dengan metode HTTP GET & autentikasi JWT Header', 'Membuat database lokal tanpa API', 'Menggunakan metode HTTP DELETE untuk login', 'Mengirim kata sandi via URL parameter'],
        correct: 0,
        explanation: 'REST API stateless menggunakan token JWT untuk verifikasi hak akses.',
        level: 'HOTS',
      ),
    ],
  };

  Future<void> _load() async {
    setState(() => loading = true);
    if (!_testQuestions.containsKey(open!.id)) {
      _testQuestions[open!.id] = [];
    }
    qs = List.from(_testQuestions[open!.id]!);
    if (mounted) setState(() => loading = false);
  }

  Future<void> _editTest(TestInfo? t) async {
    final title = TextEditingController(text: t?.title ?? '');
    final desc = TextEditingController(text: t?.description ?? '');
    String kind = t?.kind ?? 'post';
    await showDialog<void>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text(t == null ? (_isEn ? 'Create Test' : 'Buat Test') : (_isEn ? 'Edit Test' : 'Edit Test')),
          content: SizedBox(
            width: 420,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: title, decoration: InputDecoration(labelText: tr('Title'))),
              const SizedBox(height: 10),
              TextField(controller: desc, decoration: InputDecoration(labelText: tr('Description'))),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: kind,
                decoration: InputDecoration(labelText: tr('Type')),
                items: const [
                  DropdownMenuItem(value: 'pre', child: Text('Pre Test (Dino Quiz game)')),
                  DropdownMenuItem(value: 'post', child: Text('Post Test (HOTS, no game)')),
                ],
                onChanged: t == null ? (v) => set(() => kind = v ?? 'post') : null,
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: Text(_isEn ? 'Cancel' : 'Batal')),
            ElevatedButton(
              onPressed: () {
                if (title.text.trim().isEmpty) return;
                Navigator.pop(d);
                showToast(context, _isEn ? 'Test saved successfully.' : 'Test berhasil disimpan.');
              },
              child: Text(_isEn ? 'Save' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _editQuestion(Question? q) async {
    final localizedQ = q == null ? null : _localizeContentQuestion(q);
    final prompt = TextEditingController(text: localizedQ?.prompt ?? '');
    final opts = [for (int i = 0; i < 4; i++) TextEditingController(text: (localizedQ != null && i < localizedQ.options.length) ? localizedQ.options[i] : '')];
    final expl = TextEditingController(text: localizedQ?.explanation ?? '');
    int correct = localizedQ?.correct ?? 0;
    String level = localizedQ?.level.isNotEmpty == true ? localizedQ!.level : 'HOTS';

    await showDialog<void>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text(q == null ? (_isEn ? 'Add New Question' : 'Tambah Soal Baru') : (_isEn ? 'Edit Question' : 'Edit Soal')),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: prompt, minLines: 2, maxLines: 6, decoration: InputDecoration(labelText: _isEn ? 'Question / Prompt' : 'Pertanyaan / Prompt')),
                const SizedBox(height: 10),
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(children: [
                      Radio<int>(value: i, groupValue: correct, onChanged: (v) => set(() => correct = v ?? 0)),
                      Expanded(child: TextField(controller: opts[i], decoration: InputDecoration(labelText: _isEn ? 'Option ${String.fromCharCode(65 + i)}' : 'Opsi ${String.fromCharCode(65 + i)}'))),
                    ]),
                  ),
                const SizedBox(height: 8),
                TextField(controller: expl, minLines: 1, maxLines: 3, decoration: InputDecoration(labelText: _isEn ? 'Explanation' : 'Penjelasan / Pembahasan')),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: Text(_isEn ? 'Cancel' : 'Batal')),
            ElevatedButton(
              onPressed: () {
                if (prompt.text.trim().isEmpty || opts.any((o) => o.text.trim().isEmpty)) {
                  showToast(d, _isEn ? 'Please fill in the question and all 4 options.' : 'Isi pertanyaan dan ke-4 opsi jawaban.');
                  return;
                }
                final editedId = q != null && _enContentQuestionTranslations.containsKey(q.id)
                    ? 'custom_${DateTime.now().millisecondsSinceEpoch}'
                    : (q?.id ?? DateTime.now().millisecondsSinceEpoch.toString());
                final newQ = Question(
                  id: editedId,
                  testId: open!.id,
                  position: q?.position ?? qs.length + 1,
                  prompt: prompt.text.trim(),
                  options: [for (final o in opts) o.text.trim()],
                  correct: correct,
                  explanation: expl.text.trim(),
                  level: level,
                );

                setState(() {
                  final list = _testQuestions[open!.id]!;
                  if (q != null) list.removeWhere((x) => x.id == q.id);
                  list.add(newQ);
                  qs = List.from(list);
                });

                Navigator.pop(d);
                showToast(context, _isEn ? 'Question saved!' : 'Soal berhasil disimpan!');
              },
              child: Text(_isEn ? 'Save' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        if (open != null) return _detail();

        final testList = [
          TestInfo(
            'pre',
            'pre',
            _isEn ? 'Pre Test (Dino Quiz)' : 'Pre Test (Dino Quiz)',
            _isEn ? 'Assess initial student understanding before studying materials.' : 'Uji kemampuan awal siswa sebelum masuk materi.',
          ),
          TestInfo(
            'post_1',
            'post',
            _isEn ? 'Post Tests (HOTS)' : 'Post Tests (HOTS)',
            _isEn ? 'Evaluate student comprehension after reading materials.' : 'Evaluasi hasil pemahaman siswa setelah membaca materi.',
          ),
        ];

        Widget group(String kind, String label) {
          final l = testList.where((t) => t.kind == kind).toList();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 10, bottom: 8), child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
            for (final t in l)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CCard(
                  onTap: () {
                    setState(() => open = t);
                    _load();
                  },
                  child: Row(children: [
                    CircleAvatar(backgroundColor: kind == 'pre' ? kGreen : kBlue, child: Icon(kind == 'pre' ? Icons.sports_esports_rounded : Icons.fact_check_rounded, color: Colors.white)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                        if (t.description.isNotEmpty) Text(t.description, style: TextStyle(color: muted(context), fontSize: 12)),
                      ]),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ]),
                ),
              ),
          ]);
        }

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            _isEn ? 'Pre / Post Tests' : 'Pre / Post Tests',
            subtitle: _isEn ? 'Manage the entire Pre Test and Post Test question bank.' : 'Kelola seluruh bank soal Pre Test dan Post Test murid.',
            trailing: ElevatedButton.icon(onPressed: () => _editTest(null), icon: const Icon(Icons.add_rounded), label: Text(_isEn ? 'Create test' : 'Buat test')),
          ),
          group('pre', _isEn ? 'Pre Test (Dino Quiz)' : 'Pre Test (Dino Quiz)'),
          group('post', _isEn ? 'Post Tests (HOTS)' : 'Post Tests (HOTS)'),
        ]);
      },
    );
  }

  Widget _detail() {
    final t = open!;
    final localizedQs = [for (final q in qs) _localizeContentQuestion(q)];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageTitle(
        t.title,
        subtitle: _isEn
            ? '${t.kind == 'pre' ? 'Pre Test' : 'Post Test'} • ${localizedQs.length} questions in student question bank'
            : '${t.kind == 'pre' ? 'Pre Test' : 'Post Test'} • ${localizedQs.length} soal dalam bank soal murid',
        trailing: Wrap(spacing: 8, children: [
          TextButton(onPressed: () => setState(() => open = null), child: Text(_isEn ? '← Back to Test List' : '← Kembali ke Daftar Test')),
          ElevatedButton.icon(onPressed: () => _editQuestion(null), icon: const Icon(Icons.add_rounded), label: Text(_isEn ? 'Add Question' : 'Tambah Soal')),
        ]),
      ),
      if (loading) const Loading(),
      for (int i = 0; i < localizedQs.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: CCard(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(_isEn ? 'Question ${i + 1}' : 'Soal ${i + 1}', style: const TextStyle(fontWeight: FontWeight.w900, color: kBlue)),
                const SizedBox(width: 8),
                Tag(localizedQs[i].level.isEmpty ? 'HOTS' : localizedQs[i].level, kind: 'ok'),
                const Spacer(),
                IconButton(onPressed: () => _editQuestion(qs[i]), icon: const Icon(Icons.edit_rounded, color: kBlue, size: 20)),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _testQuestions[open!.id]!.removeWhere((q) => q.id == qs[i].id);
                      qs.removeAt(i);
                    });
                    showToast(context, _isEn ? 'Question deleted.' : 'Soal berhasil dihapus.');
                  },
                  icon: const Icon(Icons.delete_rounded, color: kRed, size: 20),
                ),
              ]),
              const SizedBox(height: 6),
              Text(localizedQs[i].prompt, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.5)),
              const SizedBox(height: 6),
              for (int k = 0; k < localizedQs[i].options.length; k++)
                Text('${String.fromCharCode(65 + k)}. ${localizedQs[i].options[k]}',
                    style: TextStyle(color: k == localizedQs[i].correct ? kGreen : muted(context), fontWeight: k == localizedQs[i].correct ? FontWeight.w900 : FontWeight.w500, fontSize: 13)),
            ]),
          ),
        ),
    ]);
  }
}

// ═════════════ Teacher: Projects (assignments) ═════════════
class TeacherProjectsPage extends StatefulWidget {
  const TeacherProjectsPage({super.key});
  @override
  State<TeacherProjectsPage> createState() => _TeacherProjectsPageState();
}

class _TeacherProjectsPageState extends State<TeacherProjectsPage> {
  Project? open;
  List<Submission> subs = [];
  bool loading = false;

  Future<void> _loadSubs() async {
    setState(() => loading = true);
    try {
      subs = await Repo.submissionsFor(open!.id);
    } catch (e) {
      if (mounted) showToast(context, cleanError(e));
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _edit(Project? p) async {
    final title = TextEditingController(text: p?.title ?? '');
    final desc = TextEditingController(text: p?.description ?? '');
    final max = TextEditingController(text: '${p?.maxScore ?? 100}');
    DateTime? due = p?.dueDate;
    await showDialog<void>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text(p == null ? 'Add Project' : 'Edit Project'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: title, decoration: InputDecoration(labelText: tr('Project title'))),
                const SizedBox(height: 10),
                TextField(controller: desc, minLines: 4, maxLines: 8, decoration: InputDecoration(labelText: tr('Instructions'))),
                const SizedBox(height: 10),
                TextField(controller: max, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: tr('Max score'))),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Text(due == null ? 'No deadline' : 'Deadline: ${prettyDate(due)}', style: const TextStyle(fontWeight: FontWeight.w700))),
                  OutlinedButton(
                    onPressed: () async {
                      final x = await showDatePicker(
                          context: d, initialDate: due ?? DateTime.now().add(const Duration(days: 7)), firstDate: DateTime(2020), lastDate: DateTime(2100));
                      if (x != null) set(() => due = x);
                    },
                    child: const Text('Pick date'),
                  ),
                ]),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (title.text.trim().isEmpty) {
                  showToast(d, 'Title is required.');
                  return;
                }
                try {
                  await Repo.saveProject(
                      p?.id,
                      Project(title: title.text.trim(), description: desc.text.trim(), dueDate: due, maxScore: int.tryParse(max.text) ?? 100));
                  await app.refresh();
                  if (d.mounted) Navigator.pop(d);
                } catch (e) {
                  if (d.mounted) showToast(d, cleanError(e));
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _grade(Submission s) async {
    final sc = TextEditingController(text: s.score?.toString() ?? '');
    final fb = TextEditingController(text: s.feedback);
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Grade: ${s.studentName}'),
        content: SizedBox(
          width: 440,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: softC(context), borderRadius: BorderRadius.circular(10)),
              child: SelectableText(s.content),
            ),
            const SizedBox(height: 12),
            TextField(controller: sc, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: tr('Score (max ${open!.maxScore})'))),
            const SizedBox(height: 10),
            TextField(controller: fb, minLines: 2, maxLines: 4, decoration: InputDecoration(labelText: tr('Feedback'))),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final v = int.tryParse(sc.text);
              if (v == null || v < 0 || v > open!.maxScore) {
                showToast(d, 'Enter a score between 0 and ${open!.maxScore}.');
                return;
              }
              try {
                await Repo.gradeSubmission(s.id, v, fb.text.trim());
                if (d.mounted) Navigator.pop(d);
              } catch (e) {
                if (d.mounted) showToast(d, cleanError(e));
              }
            },
            child: const Text('Save grade'),
          ),
        ],
      ),
    );
    await _loadSubs();
  }

  @override
  Widget build(BuildContext context) {
    if (open != null) return _detail();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageTitle(
        'Projects',
        subtitle: 'Create project assignments and review student submissions.',
        trailing: ElevatedButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add_rounded), label: const Text('Add project')),
      ),
      if (app.projects.isEmpty) const EmptyState('No projects yet. Add your first one!', icon: Icons.assignment_rounded),
      for (final p in app.projects)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CCard(
            onTap: () {
              setState(() => open = p);
              _loadSubs();
            },
            child: Row(children: [
              const CircleAvatar(backgroundColor: kOrange, child: Icon(Icons.assignment_rounded, color: Colors.white)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                  Text(p.dueDate == null ? 'No deadline' : 'Due ${prettyDate(p.dueDate)}', style: TextStyle(color: muted(context), fontSize: 12)),
                ]),
              ),
              IconButton(tooltip: 'Edit', onPressed: () => _edit(p), icon: const Icon(Icons.edit_rounded, color: kBlue)),
              IconButton(
                tooltip: 'Delete',
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (d) => AlertDialog(
                      title: const Text('Delete project?'),
                      content: const Text('All submissions for this project will be deleted too.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
                        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kRed), onPressed: () => Navigator.pop(d, true), child: const Text('Delete')),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await Repo.deleteProject(p.id);
                    await app.refresh();
                    if (mounted) setState(() {});
                  }
                },
                icon: const Icon(Icons.delete_rounded, color: kRed),
              ),
            ]),
          ),
        ),
    ]);
  }

  Widget _detail() {
    final p = open!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageTitle(p.title,
          subtitle: '${subs.length} of ${app.students.length} students submitted • Max score ${p.maxScore}',
          trailing: TextButton(onPressed: () => setState(() => open = null), child: const Text('← Projects'))),
      if (p.description.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(p.description, style: TextStyle(color: muted(context), height: 1.5))),
      if (loading) const Loading(),
      if (!loading && subs.isEmpty) const EmptyState('No submissions yet.'),
      for (final s in subs)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: CCard(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.studentName.isEmpty ? 'Student' : s.studentName, style: const TextStyle(fontWeight: FontWeight.w900)),
                  Text('${s.className.isEmpty ? '' : '${s.className} • '}Submitted ${prettyDate(s.submittedAt?.toLocal())}', style: TextStyle(color: muted(context), fontSize: 12)),
                  const SizedBox(height: 6),
                  SelectableText(s.content, maxLines: 3),
                ]),
              ),
              const SizedBox(width: 12),
              s.score == null ? const Tag('Not graded', kind: 'warn') : Tag('${s.score}/${p.maxScore}'),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: () => _grade(s), child: Text(s.score == null ? 'Grade' : 'Edit')),
            ]),
          ),
        ),
    ]);
  }
}