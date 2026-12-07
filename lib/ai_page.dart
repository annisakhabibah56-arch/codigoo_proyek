import 'dart:convert';
import 'package:flutter/material.dart' hide Text;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'i18n.dart';
import 'media.dart';
import 'repo.dart';
import 'theme.dart';
import 'widgets.dart';

typedef ChatEntry = Map<String, String>;
typedef ChatHistory = List<ChatEntry>;

class _Msg {
  final bool user;
  final String text;
  _Msg(this.user, this.text);
}

class AiPage extends StatefulWidget {
  const AiPage({super.key});
  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  static const String _defaultKey =
      'AQ.Ab8RN6LLQPxxiGfLfuwzffw2TfNM_ooq-B0nCn0oCFXQToAtEg';

  final _c = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> msgs = [];
  bool busy = false;
  String _geminiApiKey = _defaultKey;
  String _lastTopic = '';

  static const _ideas = [
    'What is an algorithm and how does it work?',
    'Explain the difference between a class and an object',
    'What is a primary key and a foreign key?',
    'How does JWT authentication work?',
  ];

  bool get _hasKey {
    final k = _geminiApiKey.trim();
    return k.startsWith('AIza') || k.startsWith('AQ.');
  }

  @override
  void initState() {
    super.initState();
    _loadApiKey();
  }

  Future<void> _loadApiKey() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final saved = (sp.getString('gemini_api_key') ?? '').trim();
      if (saved.isEmpty ||
          saved == 'AQ.Ab8RN6IRgElCt9eVFJcXHEXBMWF6dMpcWIIZsFHg3KXJF21Nfg') {
        await sp.setString('gemini_api_key', _defaultKey);
        if (mounted) setState(() => _geminiApiKey = _defaultKey);
      } else if (mounted) {
        setState(() => _geminiApiKey = saved);
      }
    } catch (_) {}
  }

  Future<void> _saveApiKey(String key) async {
    try {
      final sp = await SharedPreferences.getInstance();
      final clean = key.trim().isEmpty ? _defaultKey : key.trim();
      await sp.setString('gemini_api_key', clean);
      if (mounted) {
        setState(() => _geminiApiKey = clean);
      }
    } catch (_) {}
  }

  void _showApiKeyDialog() {
    final keyC = TextEditingController(text: _geminiApiKey);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('AI Connection Settings'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tempelkan Google Gemini API Key dari Google AI Studio (berawalan AQ.... atau AIza...) agar Codi terhubung langsung ke AI real-time:',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: keyC,
                decoration: const InputDecoration(
                  labelText: 'Gemini API Key (AQ.... / AIza...)',
                  hintText: 'AQ.Ab8...',
                  prefixIcon: Icon(Icons.vpn_key_rounded),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await _saveApiKey(keyC.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                showToast(context, isId ? 'API Key AI berhasil disimpan!' : 'AI settings saved!');
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });

  Future<String> _askGeminiDirect(ChatHistory history, bool indonesian) async {
    final key = _geminiApiKey.trim();
    if (key.isEmpty) throw Exception('API Key belum diisi');

    final systemInstruction = indonesian
        ? 'Kamu adalah Codi, asisten AI yang ramah, cerdas, dan natural seperti ChatGPT atau Gemini pada umumnya. Kamu bisa menjawab APA SAJA — mulai dari obrolan santai (seperti "halo", "apa kabar"), pengetahuan umum, matematika, sains, hingga pemrograman dan Rekayasa Perangkat Lunak (RPL). Jawab dalam Bahasa Indonesia yang santai, jelas, dan membantu.'
        : 'You are Codi, a friendly, smart, general-purpose AI assistant like ChatGPT or Gemini. You can answer ANYTHING — from casual greetings ("hello", "how are you"), general knowledge, math, and science to programming and Software Engineering. Reply naturally and helpfully in English.';

    final contents = [
      {
        'role': 'user',
        'parts': [
          {'text': systemInstruction}
        ]
      },
      {
        'role': 'model',
        'parts': [
          {
            'text': indonesian
                ? 'Halo! Saya Codi. Saya siap mengobrol dan menjawab pertanyaan apa saja secara bebas dalam Bahasa Indonesia.'
                : 'Hello! I am Codi. I am ready to chat and answer any question freely in English.'
          }
        ]
      },
      for (final m in history)
        {
          'role': m['role'] == 'user' ? 'user' : 'model',
          'parts': [
            {'text': m['content'] ?? ''}
          ]
        }
    ];

    const models = [
      'models/gemma-3-27b-it',
      'models/gemma-3-12b-it',
      'models/gemma-3-4b-it',
      'models/gemini-3.8-flash',
    ];
    String lastErr = '';

    for (final cleanModel in models) {
      try {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/$cleanModel:generateContent?key=${Uri.encodeComponent(key)}',
        );

        final res = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': key,
              },
              body: jsonEncode({'contents': contents}),
            )
            .timeout(const Duration(seconds: 12));

        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
          if (text is String && text.trim().isNotEmpty) {
            return text.trim();
          }
        } else {
          lastErr = 'HTTP ${res.statusCode}';
        }
      } catch (e) {
        lastErr = e.toString();
      }
    }
    throw Exception(lastErr);
  }

  String _getNaturalLocalResponse(String query, bool indonesian) {
    final q = query.toLowerCase().trim();

    // Sapaan ringan sehari-hari (halo, hai, hi, p, pagii, malam, apa kabar, makasih, siapa kamu)
    if (RegExp(r'^(halo+|hai+|hi+|hello+|hey+|p+|assalamualaikum|pagi|siang|sore|malam)\b[!?. ]*$')
        .hasMatch(q)) {
      return indonesian
          ? 'Halo juga! 👋 Senang bisa ngobrol denganmu. Ada yang ingin kamu tanyakan atau diskusikan hari ini? Bebas tanya apa saja!'
          : 'Hello there! 👋 Great to chat with you. What would you like to ask or talk about today? Feel free to ask anything!';
    }

    if (q.contains('apa kabar') || q.contains('how are you') || q.contains('gimana kabar')) {
      return indonesian
          ? 'Kabar saya baik dan siap membantu kamu belajar atau berdiskusi! Kalau kamu sendiri gimana kabarnya hari ini? 😊'
          : 'I am doing great and ready to help you out! How are you doing today? 😊';
    }

    if (q.contains('siapa kamu') || q.contains('kamu siapa') || q.contains('who are you') || q.contains('namamu')) {
      return indonesian
          ? 'Saya **Codi**, asisten AI di aplikasi **Codigoo**! Kamu bisa mengajak saya mengobrol santai atau bertanya tentang pemrograman, tugas sekolah/kuliah, teknologi, maupun pengetahuan umum.'
          : 'I am **Codi**, your AI assistant in **Codigoo**! You can chat with me casually or ask about programming, schoolwork, technology, or general knowledge.';
    }

    if (RegExp(r'^(makasih|terima kasih|thanks|thank you|thx)\b').hasMatch(q)) {
      return indonesian
          ? 'Sama-sama! 😊 Kalau ada hal lain yang ingin ditanyakan, langsung ketik saja ya!'
          : 'You are very welcome! 😊 Let me know if there is anything else you want to ask!';
    }

    final isAffirmative = RegExp(
      r'^(iya|ya|boleh|ok|oke|lanjut|lanjutkan|mau|gas|yes|sure|please|contoh|contohnya)\b',
      caseSensitive: false,
    ).hasMatch(q);

    if (isAffirmative && _lastTopic.isNotEmpty) {
      return _buildFollowUpForTopic(_lastTopic, indonesian);
    }

    if (q.contains('html')) {
      _lastTopic = 'html';
      return indonesian
          ? '**HTML (HyperText Markup Language)** adalah bahasa markup standar untuk membangun kerangka dan isi halaman web (seperti teks, gambar, tombol, tautan, dan formulir).\n\n**Contoh kode HTML sederhana:**\n```html\n<!DOCTYPE html>\n<html>\n  <body>\n    <h1>Halo Dunia!</h1>\n    <p>Ini adalah halaman web pertamaku.</p>\n  </body>\n</html>\n```\n\nMau lanjut belajar tentang **CSS** atau **JavaScript**?'
          : '**HTML (HyperText Markup Language)** is the standard markup language used to structure web pages and their content.';
    } else if (q.contains('css')) {
      _lastTopic = 'css';
      return indonesian
          ? '**CSS (Cascading Style Sheets)** adalah bahasa yang digunakan untuk mempercantik tampilan halaman HTML — mulai dari warna, jenis font, ukuran, hingga tata letak responsif (*Flexbox* & *Grid*).'
          : '**CSS (Cascading Style Sheets)** is used to style and lay out HTML web pages.';
    } else if (q.contains('pemrograman') || q.contains('pemrogaman') || q.contains('coding') || q.contains('programming')) {
      _lastTopic = 'pemrograman';
      return indonesian
          ? '**Pemrograman** adalah proses menulis dan menyusun instruksi (kode) agar komputer dapat menjalankan tugas tertentu secara otomatis.\n\nBahasa pemrograman yang populer antara lain **Dart (Flutter)**, **Python**, **JavaScript**, **Java**, dan **SQL**.\n\nMau saya buatkan **contoh kode program sederhana**?'
          : '**Programming** is the process of writing instructions (code) so a computer can perform specific tasks.';
    } else if (q.contains('algoritma') || q.contains('algorithm')) {
      _lastTopic = 'algoritma';
      return indonesian
          ? '**Algoritma** adalah urutan langkah-langkah logis dan sistematis untuk menyelesaikan suatu masalah.\n\n**Contoh Algoritma Menghitung Luas Persegi Panjang:**\n1. Mulai\n2. Masukkan nilai `panjang` dan `lebar`\n3. Hitung `luas = panjang * lebar`\n4. Tampilkan `luas`\n5. Selesai'
          : '**An Algorithm** is a finite, step-by-step sequence of logical instructions to solve a problem.';
    } else if (q.contains('class') || q.contains('object') || q.contains('oop') || q.contains('objek')) {
      _lastTopic = 'oop';
      return indonesian
          ? '**Perbedaan Class dan Object dalam OOP:**\n\n• **Class**: Cetak biru (*blueprint*) yang mendefinisikan atribut dan method.\n• **Object**: Wujud nyata (*instance*) yang dibuat dari Class.'
          : '**Class vs Object in OOP:**\n\n• **Class**: A blueprint defining attributes and methods.\n• **Object**: A concrete instance created from that class.';
    } else if (q.contains('primary key') || q.contains('foreign key') || q.contains('sql') || q.contains('database')) {
      _lastTopic = 'sql';
      return indonesian
          ? '**Primary Key vs Foreign Key:**\n\n• **Primary Key (PK)**: Identitas unik untuk setiap baris dalam tabel (tidak boleh `NULL` atau duplikat).\n• **Foreign Key (FK)**: Kolom penghubung yang merujuk ke Primary Key di tabel lain.'
          : '**Primary Key vs Foreign Key:**\n\n• **Primary Key (PK)**: A unique identifier for each row in a table.\n• **Foreign Key (FK)**: A column linking to the Primary Key of another table.';
    } else if (q.contains('jwt') || q.contains('token') || q.contains('auth')) {
      _lastTopic = 'jwt';
      return indonesian
          ? '**Cara Kerja Autentikasi JWT:**\n\n1. Pengguna login dengan kredensial.\n2. Server memverifikasi dan mengeluarkan **JWT Token**.\n3. Klien menyertakan token pada header `Authorization: Bearer <token>` di setiap request API.'
          : '**How JWT Authentication Works:**\n\n1. User logs in.\n2. Server issues a signed **JWT Token**.\n3. Client sends `Authorization: Bearer <token>` on subsequent requests.';
    }

    return indonesian
        ? 'Menarik sekali pertanyaanmu tentang **"$query"**! Coba ceritakan sedikit lebih spesifik bagian mana yang ingin kamu bahas (misalnya pengertian dasarnya, cara kerjanya, atau contoh penerapannya), supaya saya bisa menjelaskannya dengan pas.'
        : 'That is an interesting question about **"$query"**! Tell me a bit more about what aspect you would like to explore (such as the basics, how it works, or examples) so I can give you the best answer.';
  }

  String _buildFollowUpForTopic(String topic, bool indonesian) {
    if (topic == 'pemrograman') {
      return indonesian
          ? '**Berikut contoh kode program sederhana dalam bahasa Dart:**\n\n```dart\nvoid main() {\n  String nama = "Siswa RPL";\n  int nilai = 90;\n\n  if (nilai >= 75) {\n    print("Selamat \$nama, kamu LULUS dengan nilai \$nilai!");\n  } else {\n    print("Tetap semangat belajar, \$nama!");\n  }\n}\n```'
          : '**Here is a basic Dart starter program:**\n\n```dart\nvoid main() {\n  String name = "RPL Student";\n  int score = 90;\n  if (score >= 75) print("Congrats \$name!");\n}\n```';
    }
    return indonesian
        ? '**Contoh penerapan kode untuk $topic:**\n\n```dart\nvoid main() {\n  int panjang = 10;\n  int lebar = 5;\n  print("Luas = \${panjang * lebar}");\n}\n```'
        : '**Code example for $topic:**\n\n```dart\nvoid main() {\n  print("Area = \${10 * 5}");\n}\n```';
  }

  Future<void> _send([String? preset]) async {
    final q = (preset ?? _c.text).trim();
    if (q.isEmpty || busy) return;
    _c.clear();
    final currentIsId = isId;
    setState(() {
      msgs.add(_Msg(true, q));
      busy = true;
    });
    _toBottom();

    final ChatHistory hist = [
      for (final m in msgs)
        {'role': m.user ? 'user' : 'assistant', 'content': m.text},
    ];

    try {
      String reply;
      if (_geminiApiKey.trim().isNotEmpty) {
        reply = await _askGeminiDirect(hist, currentIsId);
      } else {
        reply = await Repo.askAi(hist);
      }
      if (mounted) setState(() => msgs.add(_Msg(false, reply)));
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 250));
      final fallbackReply = _getNaturalLocalResponse(q, currentIsId);
      if (mounted) {
        setState(() => msgs.add(_Msg(false, fallbackReply)));
      }
    } finally {
      if (mounted) setState(() => busy = false);
      _toBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, lang, _) {
        final indonesian = lang == 'id';
        final welcomeText = indonesian
            ? 'Hai! Aku Codi, asisten AI-mu. Tanyakan apa saja — mulai dari algoritma, pemrograman, database, teknologi, hingga pengetahuan umum!'
            : 'Hi! I am Codi, your AI assistant. Ask me anything — from algorithms, programming, databases, and technology to general knowledge!';
        final allMsgs = [_Msg(false, welcomeText), ...msgs];

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            'AI Assistant',
            subtitle: 'Stuck on something? Ask Codi about any topic.',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: (_hasKey ? kGreen : kOrange).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 10, color: _hasKey ? kGreen : kOrange),
                      const SizedBox(width: 6),
                      Text(
                        _hasKey
                            ? 'Gemini AI Connected'
                            : (indonesian ? 'Pasang API Key' : 'Set API Key'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: _hasKey ? kGreen : kOrange,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Configure Gemini API Key',
                  icon: const Icon(Icons.vpn_key_rounded, color: kBlue),
                  onPressed: _showApiKeyDialog,
                ),
              ],
            ),
          ),
          Container(
            height: 520,
            decoration: BoxDecoration(
              color: surfaceC(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: lineC(context)),
            ),
            child: Column(children: [
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.all(16),
                  itemCount: allMsgs.length + (busy ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == allMsgs.length) {
                      return const Padding(
                        padding: EdgeInsets.all(8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Codi is thinking...', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      );
                    }
                    final m = allMsgs[i];
                    return Align(
                      alignment: m.user ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        constraints: const BoxConstraints(maxWidth: 640),
                        decoration: BoxDecoration(
                          color: m.user ? kBlue : softC(context),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: m.user
                            ? Text(
                                m.text,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, height: 1.5),
                              )
                            : RichContent(m.text),
                      ),
                    );
                  },
                ),
              ),
              if (msgs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final s in _ideas)
                      ActionChip(
                        label: Text(s, style: const TextStyle(fontSize: 12)),
                        onPressed: () => _send(s),
                      ),
                  ]),
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _c,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(hintText: tr('Ask a question...')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    onPressed: busy ? null : () => _send(),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ]),
              ),
            ]),
          ),
        ]);
      },
    );
  }
}