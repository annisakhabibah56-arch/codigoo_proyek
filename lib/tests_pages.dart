// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:convert';
import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'app_state.dart';
import 'data.dart';
import 'dino_game.dart';
import 'repo.dart';
import 'theme.dart';
import 'widgets.dart';

typedef AnswerList = List;
bool get _isEn => langNotifier.value == 'en';

// Sinkronisasi bank soal Pre Test & Post Test dari localStorage (hasil tambah/edit/hapus guru)
void _syncStudentQuestionBanks() {
  try {
    final rawPre = html.window.localStorage['codigoo_shared_pre_bank_v1'];
    if (rawPre != null && rawPre.isNotEmpty) {
      final decoded = jsonDecode(rawPre) as List;
      app.defaultPreBank
        ..clear()
        ..addAll([
          for (final item in decoded)
            Question(
              id: (item['id'] ?? '').toString(),
              testId: (item['testId'] ?? 'pre').toString(),
              moduleId: (item['moduleId'] ?? '').toString(),
              position: (item['position'] as num?)?.toInt() ?? 0,
              prompt: (item['prompt'] ?? '').toString(),
              options: List<String>.from((item['options'] as List?) ?? const []),
              correct: (item['correct'] as num?)?.toInt() ?? 0,
              explanation: (item['explanation'] ?? '').toString(),
              level: (item['level'] ?? 'HOTS').toString(),
            )
        ]);
    }
    final rawPost = html.window.localStorage['codigoo_shared_post_bank_v1'];
    if (rawPost != null && rawPost.isNotEmpty) {
      final decoded = jsonDecode(rawPost) as List;
      app.defaultPostBank
        ..clear()
        ..addAll([
          for (final item in decoded)
            Question(
              id: (item['id'] ?? '').toString(),
              testId: (item['testId'] ?? 'post_1').toString(),
              moduleId: (item['moduleId'] ?? '').toString(),
              position: (item['position'] as num?)?.toInt() ?? 0,
              prompt: (item['prompt'] ?? '').toString(),
              options: List<String>.from((item['options'] as List?) ?? const []),
              correct: (item['correct'] as num?)?.toInt() ?? 0,
              explanation: (item['explanation'] ?? '').toString(),
              level: (item['level'] ?? 'HOTS').toString(),
            )
        ]);
    }
  } catch (_) {}
}

// Terjemahan otomatis soal Pre Test & Post Test bawaan untuk Siswa
const Map<String, Map<String, dynamic>> _enStudentQuestionTranslations = {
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

Question _localizeStudentQuestion(Question q, String testId) {
  if (!_isEn || q.id.startsWith('custom_')) {
    return Question(
      id: q.id,
      testId: testId,
      moduleId: q.moduleId,
      position: q.position,
      prompt: q.prompt,
      options: q.options,
      correct: q.correct,
      explanation: q.explanation,
      level: q.level,
    );
  }

  final trData = _enStudentQuestionTranslations[q.id];
  if (trData != null) {
    return Question(
      id: q.id,
      testId: testId,
      moduleId: q.moduleId,
      position: q.position,
      prompt: trData['prompt'] as String,
      options: List<String>.from(trData['options'] as List),
      correct: q.correct,
      explanation: trData['explanation'] as String,
      level: q.level,
    );
  }

  final low = q.prompt.toLowerCase();
  String? matchedKey;
  if (low.contains('tahapan pertama dalam siklus pengembangan') || low.contains('sdlc')) {
    matchedKey = 'pre_q1';
  } else if (low.contains('metodologi waterfall')) {
    matchedKey = 'pre_q2';
  } else if (low.contains('keuntungan utama dari framework flutter')) {
    matchedKey = 'pre_q3';
  } else if (low.contains('widget flutter untuk menyusun elemen secara vertikal')) {
    matchedKey = 'pre_q4';
  } else if (low.contains('flutter clean')) {
    matchedKey = 'pre_q5';
  } else if (low.contains('e-commerce mengalami kegagalan')) {
    matchedKey = 'post_q1';
  } else if (low.contains('atribut saldo pelanggan')) {
    matchedKey = 'post_q2';
  } else if (low.contains('query database perpustakaan')) {
    matchedKey = 'post_q3';
  } else if (low.contains('tombol "beli"')) {
    matchedKey = 'post_q4';
  } else if (low.contains('aplikasi finansial memerlukan komunikasi')) {
    matchedKey = 'post_q5';
  }

  if (matchedKey != null && _enStudentQuestionTranslations.containsKey(matchedKey)) {
    final d = _enStudentQuestionTranslations[matchedKey]!;
    return Question(
      id: q.id,
      testId: testId,
      moduleId: q.moduleId,
      position: q.position,
      prompt: d['prompt'] as String,
      options: List<String>.from(d['options'] as List),
      correct: q.correct,
      explanation: d['explanation'] as String,
      level: q.level,
    );
  }

  return Question(
    id: q.id,
    testId: testId,
    moduleId: q.moduleId,
    position: q.position,
    prompt: q.prompt,
    options: q.options,
    correct: q.correct,
    explanation: q.explanation,
    level: q.level,
  );
}

List<Question> _getDefaultPreQuestions(String testId) {
  _syncStudentQuestionBanks();
  return [
    for (final q in app.defaultPreBank) _localizeStudentQuestion(q, testId),
  ];
}

// Mengambil seluruh soal Pre Test secara berurutan (tidak diacak/dipotong 5)
List<Question> pickPre(List<Question> bank, String testId) {
  _syncStudentQuestionBanks();
  if (app.defaultPreBank.isNotEmpty) {
    return [for (final q in app.defaultPreBank) _localizeStudentQuestion(q, testId)];
  }
  if (bank.isEmpty) return _getDefaultPreQuestions(testId);
  return [for (final q in bank) _localizeStudentQuestion(q, testId)];
}

List<Question> _getDefaultPostHotsQuestions(String testId) {
  _syncStudentQuestionBanks();
  return [
    for (final q in app.defaultPostBank) _localizeStudentQuestion(q, testId),
  ];
}

// Mengambil seluruh soal Post Test secara berurutan (tidak diacak/dipotong 5)
List<Question> pickPost(List<Question> bank, String testId) {
  _syncStudentQuestionBanks();
  if (app.defaultPostBank.isNotEmpty) {
    return [for (final q in app.defaultPostBank) _localizeStudentQuestion(q, testId)];
  }
  if (bank.isEmpty) return _getDefaultPostHotsQuestions(testId);
  return [for (final q in bank) _localizeStudentQuestion(q, testId)];
}

class IntroCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, text, button;
  final List<String> rules;
  final VoidCallback onStart;
  final bool busy;

  const IntroCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
    required this.rules,
    required this.button,
    required this.onStart,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return CCard(
      padding: const EdgeInsets.all(28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(18)),
          child: Icon(icon, size: 34, color: color),
        ),
        const SizedBox(height: 16),
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(text, style: TextStyle(color: muted(context), height: 1.6, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        for (final r in rules)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.check_circle_rounded, size: 18, color: color),
              const SizedBox(width: 10),
              Expanded(child: Text(r, style: const TextStyle(height: 1.4))),
            ]),
          ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: busy ? null : onStart,
          icon: busy
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.play_arrow_rounded),
          label: Text(button),
        ),
      ]),
    );
  }
}

class ResultView extends StatelessWidget {
  final String title;
  final int score, correct, total;
  final List<Question> questions;
  final Map<String, int> given;
  final String? extra;
  final Widget? actions;

  const ResultView({
    super.key,
    required this.title,
    required this.score,
    required this.correct,
    required this.total,
    required this.questions,
    required this.given,
    this.extra,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final color = score == 100 ? kGreen : (score >= 60 ? kBlue : kOrange);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CCard(
        child: Row(children: [
          SizedBox(
            width: 90,
            height: 90,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                    value: score / 100,
                    strokeWidth: 9,
                    backgroundColor: lineC(context),
                    valueColor: AlwaysStoppedAnimation(color)),
              ),
              Text('$score', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color)),
            ]),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(
                _isEn ? '$correct out of $total correct' : '$correct dari $total benar',
                style: TextStyle(color: muted(context), fontWeight: FontWeight.w700),
              ),
              if (extra != null) ...[
                const SizedBox(height: 8),
                Text(extra!, style: TextStyle(color: color, fontWeight: FontWeight.w800)),
              ],
              if (actions != null) ...[const SizedBox(height: 12), actions!],
            ]),
          ),
        ]),
      ),
      if (questions.isNotEmpty) ...[
        const SizedBox(height: 18),
        Text(
          _isEn ? 'Answer Review' : 'Review Jawaban',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < questions.length; i++) _review(context, i, questions[i]),
      ],
    ]);
  }

  Widget _review(BuildContext context, int i, Question rawQ) {
    final q = _localizeStudentQuestion(rawQ, rawQ.testId);
    final a = given[q.id];
    final ok = a == q.correct;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(ok ? Icons.check_circle_rounded : Icons.cancel_rounded, color: ok ? kGreen : kRed, size: 20),
            const SizedBox(width: 8),
            Text(
              _isEn ? 'Question ${i + 1}' : 'Soal ${i + 1}',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ]),
          const SizedBox(height: 6),
          Text(q.prompt, style: const TextStyle(height: 1.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (a != null && a >= 0 && a < q.options.length && !ok)
            Text(
              _isEn ? 'Your answer: ${q.options[a]}' : 'Jawabanmu: ${q.options[a]}',
              style: const TextStyle(color: kRed, fontWeight: FontWeight.w700),
            ),
          if (q.correct >= 0 && q.correct < q.options.length)
            Text(
              _isEn ? 'Correct answer: ${q.options[q.correct]}' : 'Jawaban benar: ${q.options[q.correct]}',
              style: const TextStyle(color: kGreen, fontWeight: FontWeight.w700),
            ),
          if (q.explanation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(q.explanation, style: TextStyle(color: muted(context), fontSize: 13, height: 1.5)),
          ],
        ]),
      ),
    );
  }
}

class QuizRunner extends StatefulWidget {
  final List<Question> questions;
  final Future<void> Function(AnswerList answers) onSubmit;
  final bool enableHints;

  const QuizRunner({
    super.key,
    required this.questions,
    required this.onSubmit,
    this.enableHints = false,
  });

  @override
  State<QuizRunner> createState() => _QuizRunnerState();
}

class _QuizRunnerState extends State<QuizRunner> {
  int i = 0;
  late final List<int?> sel = List.filled(widget.questions.length, null);
  bool busy = false;

  Future<void> _submit() async {
    setState(() => busy = true);
    await widget.onSubmit([
      for (int k = 0; k < widget.questions.length; k++) {'q': widget.questions[k].id, 'a': sel[k]},
    ]);
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final q = _localizeStudentQuestion(widget.questions[i], widget.questions[i].testId);
    final last = i == widget.questions.length - 1;
    final isHintRevealed = app.revealedHints.contains(q.id);
    final canUseHint = widget.enableHints && !isHintRevealed && app.hintTokens > 0;

    return CCard(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(
            _isEn
                ? 'Question ${i + 1} of ${widget.questions.length}'
                : 'Soal ${i + 1} dari ${widget.questions.length}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const Spacer(),
          if (widget.enableHints) ...[
            if (isHintRevealed)
              Tag(_isEn ? 'Hint Revealed' : 'Hint Terbuka', kind: 'ok')
            else if (app.hintTokens > 0)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: kOrange,
                  side: const BorderSide(color: kOrange),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                onPressed: canUseHint
                    ? () {
                        setState(() {
                          app.revealHintForQuestion(q.id);
                        });
                      }
                    : null,
                icon: const Icon(Icons.lightbulb_rounded, size: 16, color: kOrange),
                label: Text(
                  _isEn
                      ? 'Use Hint (${app.hintTokens} left)'
                      : 'Gunakan Hint (${app.hintTokens} tersisa)',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            const SizedBox(width: 8),
          ],
          Tag(q.level.isEmpty ? 'HOTS' : q.level, kind: 'warn'),
        ]),
        const SizedBox(height: 8),
        ProgressBar((i + 1) / widget.questions.length),
        if (widget.enableHints && isHintRevealed) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kOrange.withValues(alpha: 0.5)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.lightbulb_rounded, color: kOrange, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  app.hintForPostQuestion(q, i),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, height: 1.45),
                ),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 18),
        Text(q.prompt, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.5)),
        const SizedBox(height: 14),
        for (int k = 0; k < q.options.length; k++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => sel[i] = k),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: sel[i] == k ? kBlue.withValues(alpha: 0.12) : null,
                  border: Border.all(color: sel[i] == k ? kBlue : lineC(context), width: sel[i] == k ? 2 : 1),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: sel[i] == k ? kBlue : softC(context),
                    child: Text(String.fromCharCode(65 + k),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: sel[i] == k ? Colors.white : muted(context))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(q.options[k], style: const TextStyle(height: 1.4))),
                ]),
              ),
            ),
          ),
        const SizedBox(height: 6),
        Row(children: [
          if (i > 0)
            OutlinedButton(
              onPressed: () => setState(() => i--),
              child: Text(_isEn ? 'Back' : 'Kembali'),
            ),
          const Spacer(),
          if (!last)
            ElevatedButton(
              onPressed: sel[i] == null ? null : () => setState(() => i++),
              child: Text(_isEn ? 'Next' : 'Lanjut'),
            )
          else
            ElevatedButton(
              onPressed: (busy || sel.contains(null)) ? null : _submit,
              child: busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(_isEn ? 'Submit Answers' : 'Kirim Jawaban'),
            ),
        ]),
      ]),
    );
  }
}

// ───────────── Pre Test Page (1 Pre Test Global, Anti-Spam BP) ─────────────
class PreTestPage extends StatefulWidget {
  final Go go;
  const PreTestPage({super.key, required this.go});
  @override
  State<PreTestPage> createState() => _PreTestPageState();
}

enum _Phase { intro, play, saving, result }

class _PreTestPageState extends State<PreTestPage> {
  _Phase phase = _Phase.intro;
  bool loading = false;
  bool justEarnedBp = false;
  String? err;
  List<Question> qs = [];
  Map<String, dynamic>? result;
  Map<String, int> given = {};

  Future<void> _start(TestInfo t) async {
    setState(() {
      loading = true;
      err = null;
    });
    _syncStudentQuestionBanks();
    try {
      if (app.defaultPreBank.isNotEmpty) {
        qs = _getDefaultPreQuestions(t.id);
      } else {
        final bank = await Repo.questions(t.id);
        qs = pickPre(bank, t.id);
      }
      setState(() => phase = _Phase.play);
    } catch (e) {
      qs = _getDefaultPreQuestions(t.id);
      setState(() => phase = _Phase.play);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _finish(TestInfo t, AnswerList answers) async {
    setState(() => phase = _Phase.saving);
    final typedAnswers = [
      for (final item in answers) Map<String, dynamic>.from(item as Map),
    ];
    given = {
      for (final a in typedAnswers)
        if (a['q'] != null && a['a'] != null) a['q'] as String: a['a'] as int,
    };
    int correctCount = 0;
    for (int idx = 0; idx < qs.length; idx++) {
      final q = qs[idx];
      final sel = given[q.id] ?? -1;
      final ok = sel == q.correct;
      if (ok) correctCount++;
    }
    final calcScore = ((correctCount / (qs.isEmpty ? 1 : qs.length)) * 100).round();
    final canClaimReward = !app.preRewardClaimed;
    try {
      await Repo.submitAttempt(t.id, typedAnswers);
    } catch (_) {}
    result = {
      'score': calcScore,
      'correct': correctCount,
      'total': qs.length,
      'bp_awarded': canClaimReward ? 25 : 0,
    };

    justEarnedBp = canClaimReward;
    app.recordAttempt(Attempt(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      testId: t.id,
      kind: 'pre',
      score: calcScore,
      correct: correctCount,
      total: qs.length,
      answers: typedAnswers,
    ));
    if (mounted) {
      setState(() => phase = _Phase.result);
      if (justEarnedBp) {
        showToast(context, _isEn ? '+25 BP added to your BP Jar!' : '+25 BP ditambahkan ke BP Jar!');
      } else {
        showToast(
          context,
          _isEn
              ? 'Practice finished (+25 BP reward was already claimed).'
              : 'Latihan selesai (Hadiah +25 BP sudah pernah diklaim).',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncStudentQuestionBanks();
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final t = app.preTest ?? TestInfo('pre_test_default', 'pre', 'Pre Test RPL', '');
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            tr('Pre Test'),
            subtitle: tr('Discover what you already know before you start learning.'),
          ),
          _content(t),
        ]);
      },
    );
  }

  Widget _content(TestInfo t) {
    final isDone = app.preScore != null;
    final totalQ = app.defaultPreBank.isNotEmpty ? app.defaultPreBank.length : 5;
    switch (phase) {
      case _Phase.play:
        final localizedQs = [for (final q in qs) _localizeStudentQuestion(q, t.id)];
        return DinoGameView(
          key: ValueKey('dino_${localizedQs.length}_${localizedQs.map((e) => e.id).join("_")}'),
          questions: localizedQs,
          onFinish: (a) => _finish(t, a),
          userStreak: app.userStreak,
        );
      case _Phase.saving:
        return Loading(text: _isEn ? 'Calculating score...' : 'Menghitung skor...');
      case _Phase.result:
        final r = result ?? {'score': app.preScore ?? 80, 'correct': 4, 'total': qs.length, 'bp_awarded': 25};
        return ResultView(
          title: _isEn ? 'Pre Test Completed!' : 'Pre Test Selesai!',
          score: r['score'] as int,
          correct: r['correct'] as int,
          total: r['total'] as int,
          questions: qs,
          given: given,
          extra: justEarnedBp
              ? (_isEn
                  ? '+25 BP added to your BP Jar! Continue reading materials to collect more BP.'
                  : '+25 BP ditambahkan ke BP Jar! Lanjutkan membaca materi untuk mengumpulkan BP berikutnya.')
              : (_isEn
                  ? 'Practice mode finished. The +25 BP reward is only granted once on your first attempt.'
                  : 'Mode latihan selesai. Hadiah +25 BP hanya berlaku 1x pada percobaan pertama.'),
          actions: Wrap(spacing: 10, children: [
            ElevatedButton(
              onPressed: () => widget.go('materials'),
              child: Text(_isEn ? 'Open Learning Materials' : 'Buka Materi Pembelajaran'),
            ),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  phase = _Phase.intro;
                  result = null;
                });
              },
              child: Text(_isEn ? 'Practice Again' : 'Latihan Lagi'),
            ),
          ]),
        );
      case _Phase.intro:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (isDone)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: CCard(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  const Icon(Icons.verified_rounded, color: kGreen, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEn ? 'Your Latest Score' : 'Skor Terakhir Kamu',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                        ),
                        Text(
                          _isEn
                              ? 'Score: ${app.preScore}/100 • +25 BP Reward Claimed'
                              : 'Skor: ${app.preScore}/100 • Hadiah +25 BP Sudah Diklaim',
                          style: TextStyle(color: muted(context), fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: kGreen),
                    onPressed: () => _start(t),
                    icon: const Icon(Icons.replay_rounded, size: 18),
                    label: Text(_isEn ? 'Practice Again' : 'Latihan Lagi'),
                  ),
                ]),
              ),
            ),
          if (err != null)
            Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(err!, style: const TextStyle(color: kRed, fontWeight: FontWeight.w700))),
          IntroCard(
            icon: Icons.sports_esports_rounded,
            color: kGreen,
            title: isDone
                ? (_isEn ? 'Pre Test Practice (Dino Game)' : 'Latihan Pre Test (Game Dino)')
                : (_isEn ? 'Ready to Take the Pre Test?' : 'Siap Mengerjakan Pre Test?'),
            text: _isEn
                ? 'Assess and practice your initial understanding of Software Engineering materials anytime with unlimited attempts.'
                : 'Ukur dan latih pemahaman awalmu tentang materi RPL kapan saja tanpa batas pengerjaan.',
            rules: _isEn
                ? [
                    'Includes 1 Pre Test package with $totalQ HOTS questions.',
                    'The Dino Game will open and you must jump over 3 cacti (3x Combo) to unlock each question.',
                    'You have 3 Lives. Hitting a cactus deducts 1 life.',
                    'A +25 BP reward is granted once on your first attempt (subsequent runs are practice mode).',
                  ]
                : [
                    'Terdapat 1 paket Pre Test berisi $totalQ Soal HOTS.',
                    'Game Dino akan terbuka dan kamu harus melompati 3 kaktus (Combo 3x) untuk membuka setiap soal.',
                    'Kamu memiliki 3 Nyawa. Menabrak kaktus akan mengurangi 1 nyawa.',
                    'Hadiah +25 BP diberikan 1 kali pada percobaan pertama (pengulangan berikutnya bersifat latihan).',
                  ],
            button: isDone
                ? (_isEn ? 'Start Dino Practice' : 'Mulai Latihan Dino')
                : (_isEn ? 'Start Test' : 'Mulai Mengerjakan'),
            busy: loading,
            onStart: () => _start(t),
          ),
        ]);
    }
  }
}

// ───────────── Post Test Page (Soal Dinamis dari Guru + 1 Hint per Soal) ─────────────
class PostTestPage extends StatefulWidget {
  final String? arg;
  final Go go;
  const PostTestPage({super.key, this.arg, required this.go});
  @override
  State<PostTestPage> createState() => _PostTestPageState();
}

class _PostTestPageState extends State<PostTestPage> {
  TestInfo? test;
  bool remedial = false, started = false, loading = false;
  List<Question> qs = [];
  String? err;
  Map<String, dynamic>? result;
  Map<String, int> given = {};

  @override
  void initState() {
    super.initState();
    _syncStudentQuestionBanks();
    final a = widget.arg;
    if (a != null && a.startsWith('remedial:')) {
      remedial = true;
      test = app.testById(a.substring(9));
    }
  }

  Future<void> _begin() async {
    setState(() {
      loading = true;
      err = null;
    });
    _syncStudentQuestionBanks();
    try {
      if (app.defaultPostBank.isNotEmpty) {
        qs = _getDefaultPostHotsQuestions(test!.id);
      } else {
        final bank = await Repo.questions(test!.id);
        qs = pickPost(bank, test!.id);
      }
      setState(() => started = true);
    } catch (e) {
      qs = _getDefaultPostHotsQuestions(test!.id);
      setState(() => started = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _submit(AnswerList answers) async {
    final typedAnswers = [
      for (final item in answers) Map<String, dynamic>.from(item as Map),
    ];
    given = {
      for (final a in typedAnswers)
        if (a['q'] != null && a['a'] != null) a['q'] as String: a['a'] as int,
    };
    int correctCount = 0;
    for (int idx = 0; idx < qs.length; idx++) {
      final q = qs[idx];
      final sel = given[q.id] ?? -1;
      final ok = sel == q.correct;
      if (ok) correctCount++;
    }
    final calcScore = ((correctCount / (qs.isEmpty ? 1 : qs.length)) * 100).round();
    try {
      await Repo.submitAttempt(test!.id, typedAnswers, remedial: remedial);
    } catch (_) {}
    result = {
      'score': calcScore,
      'correct': correctCount,
      'total': qs.length,
      'bp_awarded': 40,
    };
    app.recordAttempt(Attempt(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      testId: test!.id,
      kind: 'post',
      score: calcScore,
      correct: correctCount,
      total: qs.length,
      isRemedial: remedial,
      answers: typedAnswers,
    ));
    if (mounted) {
      setState(() {});
      showToast(context, _isEn ? '+40 BP added to your BP Jar!' : '+40 BP ditambahkan ke BP Jar!');
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncStudentQuestionBanks();
    final totalQ = app.defaultPostBank.isNotEmpty ? app.defaultPostBank.length : 5;
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            _isEn
                ? (remedial ? 'Remedial Post Test' : 'Post Test')
                : (remedial ? 'Remedial Post Test' : 'Post Test'),
            subtitle: _isEn
                ? 'Test your mastery of the materials through $totalQ HOTS analysis questions.'
                : 'Uji tingkat pemahaman materi melalui $totalQ soal analisis HOTS.',
            trailing: test != null && result == null && !started
                ? TextButton(
                    onPressed: () => setState(() => test = null),
                    child: Text(_isEn ? '← All Tests' : '← Semua Test'),
                  )
                : null,
          ),
          _body(totalQ),
        ]);
      },
    );
  }

  Widget _body(int totalQ) {
    if (result != null) {
      final score = result!['score'] as int;
      return ResultView(
        title: _isEn
            ? (remedial ? 'Remedial Completed' : 'Post Test Completed')
            : (remedial ? 'Remedial Selesai' : 'Post Test Selesai'),
        score: score,
        correct: result!['correct'] as int,
        total: result!['total'] as int,
        questions: qs,
        given: given,
        extra: _isEn
            ? '+40 BP added! Keep improving your understanding.'
            : '+40 BP ditambahkan! Terus tingkatkan pemahamanmu.',
        actions: Wrap(spacing: 10, children: [
          ElevatedButton(
            onPressed: () {
              setState(() {
                result = null;
                started = false;
                test = null;
              });
            },
            child: Text(_isEn ? 'Back to Post Test' : 'Kembali ke Post Test'),
          ),
          OutlinedButton(
            onPressed: () => widget.go('bp'),
            child: Text(_isEn ? 'Open BP Jar' : 'Buka BP Jar'),
          ),
        ]),
      );
    }
    if (test == null) return _list(totalQ);
    if (started) {
      return QuizRunner(
        key: ValueKey('post_quiz_${qs.length}_${qs.map((e) => e.id).join("_")}'),
        questions: qs,
        onSubmit: _submit,
        enableHints: app.hintTokens > 0 || app.revealedHints.isNotEmpty,
      );
    }
    final t = test!;
    final score = app.bestScore(t.id);
    final isRemedialActive = app.activeRemedialTestId == t.id;
    if (score != null && !isRemedialActive) {
      return CCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.lock_clock_rounded, color: score >= 75 ? kGreen : kOrange, size: 40),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    _isEn ? 'Final Software Engineering Post Test' : t.title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    _isEn ? 'Your Highest Score: $score/100' : 'Skor Tertinggi kamu: $score/100',
                    style: TextStyle(color: muted(context), fontWeight: FontWeight.w700),
                  ),
                ]),
              ),
              Tag(
                score >= 75 ? (_isEn ? 'PASSED' : 'LULUS') : (_isEn ? 'COMPLETED' : 'SELESAI'),
                kind: score >= 75 ? 'ok' : 'warn',
              ),
            ]),
            const SizedBox(height: 14),
            Text(
              score < 100
                  ? (_isEn
                      ? 'Post Test completed. You can redeem 100 BP for a Remedial Ticket or 150 BP for a Remedial Ticket + 5 Hints (1 hint per question) in the BP Jar menu.'
                      : 'Post Test telah dikerjakan. Kamu bisa menukar 100 BP untuk Tiket Remedial atau 150 BP untuk Tiket Remedial + 5 Hint (1 hint per soal) di menu BP Jar.')
                  : (_isEn
                      ? 'Congratulations! You achieved a perfect score of 100.'
                      : 'Selamat! Kamu memperoleh nilai sempurna 100.'),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () => widget.go('bp'),
              child: Text(_isEn ? 'Go to BP Jar (Redeem Remedial)' : 'Ke BP Jar (Tukar Remedial)'),
            ),
          ],
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      IntroCard(
        icon: isRemedialActive ? Icons.replay_circle_filled_rounded : Icons.fact_check_rounded,
        color: isRemedialActive ? kOrange : kBlue,
        title: isRemedialActive
            ? (_isEn ? 'Remedial Attempt Ready' : 'Kesempatan Remedial Siap')
            : (_isEn ? 'Ready for Final Software Engineering Post Test?' : 'Siap untuk ${t.title}?'),
        text: _isEn
            ? 'Complete $totalQ HOTS case study questions carefully to achieve your best score.'
            : 'Kerjakan $totalQ soal studi kasus HOTS dengan teliti untuk mendapatkan skor maksimal.',
        rules: _isEn
            ? [
                '$totalQ Programming & SDLC HOTS Analysis Questions.',
                'Percentage-based scoring (0 - 100).',
                if (app.hintTokens > 0)
                  'You have ${app.hintTokens} active Hints (max 1 hint per question).',
                'Answer review and explanations are provided immediately after the test.',
                '+40 BP upon completing the Post Test.',
              ]
            : [
                '$totalQ Soal Analisis HOTS Pemrograman & SDLC.',
                'Penilaian skor berbasis persentase (0 - 100).',
                if (app.hintTokens > 0)
                  'Kamu memiliki ${app.hintTokens} Hint aktif (maksimal 1 hint untuk setiap soal).',
                'Review jawaban dan penjelasan langsung diberikan di akhir tes.',
                '+40 BP setelah menyelesaikan Post Test.',
              ],
        button: isRemedialActive
            ? (_isEn ? 'Start Remedial' : 'Mulai Mengerjakan Remedial')
            : (_isEn ? 'Start Post Test' : 'Mulai Kerjakan'),
        busy: loading,
        onStart: _begin,
      ),
    ]);
  }

  Widget _list(int totalQ) {
    final posts = app.postTests.isEmpty
        ? [
            TestInfo(
              'post_1',
              'post',
              _isEn ? 'Final Software Engineering Post Test' : 'Post Test Akhir RPL',
              _isEn ? '$totalQ Programming & SDLC HOTS Questions' : '$totalQ Soal HOTS Pemrograman & SDLC',
            )
          ]
        : app.postTests;
    return Column(children: [
      for (final t in posts)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CCard(
            onTap: () => setState(() => test = t),
            child: Row(children: [
              const CircleAvatar(backgroundColor: kBlue, child: Icon(Icons.fact_check_rounded, color: Colors.white)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    _isEn ? 'Final Software Engineering Post Test' : t.title,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    _isEn
                        ? '$totalQ Programming & SDLC HOTS Questions'
                        : (t.description.isEmpty ? '$totalQ Soal HOTS' : t.description),
                    style: TextStyle(color: muted(context), fontSize: 12),
                  ),
                ]),
              ),
              Tag(_isEn ? 'Open Test' : 'Buka Test', kind: 'warn'),
            ]),
          ),
        ),
    ]);
  }
}