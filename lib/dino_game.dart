import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'i18n.dart' show langNotifier;

typedef AnswerMap = Map<String, dynamic>;
typedef AnswerList = List<AnswerMap>;

class _Obs {
  double x;
  final double w, h;
  bool passed;
  _Obs(this.x, this.w, this.h) : passed = false;
}

class DinoGameView extends StatefulWidget {
  final List<Question> questions;
  final void Function(AnswerList answers) onFinish;
  final int userStreak;
  const DinoGameView({
    super.key,
    required this.questions,
    required this.onFinish,
    this.userStreak = 0,
  });
  @override
  State<DinoGameView> createState() => _DinoGameViewState();
}

class _DinoGameViewState extends State<DinoGameView>
    with SingleTickerProviderStateMixin {
  static const double W = 900, H = 260, ground = 200;
  static const double dinoX = 70, dinoW = 38, dinoH = 42;
  late final Ticker _ticker;
  final FocusNode _focus = FocusNode();
  final Random _rnd = Random();
  Duration _last = Duration.zero;
  double dy = ground, vy = 0, speed = 5, spawn = 60, inv = 0, time = 0;
  int score = 0;
  bool onGround = true,
      started = false,
      paused = false,
      finished = false,
      gameOver = false,
      askNext = false;
  final List<_Obs> obs = [];
  int passedObstacles = 0, qIndex = 0, lives = 3;
  final AnswerList answers = [];
  Question? quiz;
  String? feedback;

  bool get _isEn => langNotifier.value == 'en';

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _start() {
    setState(() {
      started = true;
      paused = false;
      gameOver = false;
      lives = 3;
      score = 0;
    });
    _focus.requestFocus();
  }

  void _restartGame() {
    setState(() {
      dy = ground;
      vy = 0;
      speed = 5;
      lives = 3;
      passedObstacles = 0;
      qIndex = 0;
      score = 0;
      answers.clear();
      obs.clear();
      gameOver = false;
      paused = false;
      started = true;
      feedback = null;
    });
    _focus.requestFocus();
  }

  void _jump() {
    if (!started || paused || finished || gameOver || !onGround) return;
    setState(() {
      vy = -13.5;
      onGround = false;
    });
  }

  void _tick(Duration d) {
    if (_last == Duration.zero) {
      _last = d;
      return;
    }
    var dt = (d - _last).inMicroseconds / 16666.0;
    _last = d;
    if (dt > 3) dt = 3;
    if (dt < 0) dt = 0;
    if (!started || paused || finished || gameOver) return;
    setState(() {
      time += dt;
      score += (dt * 2).toInt();
      final wasAir = !onGround;
      vy += 0.75 * dt;
      dy += vy * dt;
      if (dy >= ground) {
        dy = ground;
        vy = 0;
        onGround = true;
      }
      if (wasAir && onGround && askNext && qIndex < widget.questions.length) {
        askNext = false;
        paused = true;
        quiz = widget.questions[qIndex];
        return;
      }
      spawn -= dt;
      if (spawn <= 0) {
        obs.add(_Obs(
          W + 10,
          18 + _rnd.nextDouble() * 10,
          34 + _rnd.nextDouble() * 26,
        ));
        spawn = 70 + _rnd.nextDouble() * 70;
      }
      for (final o in obs) {
        o.x -= speed * dt;
        if (!o.passed && o.x + o.w < dinoX) {
          o.passed = true;
          passedObstacles++;
          if (passedObstacles % 3 == 0 && qIndex < widget.questions.length) {
            askNext = true;
          }
        }
      }
      obs.removeWhere((o) => o.x + o.w < -20);
      if (inv > 0) inv -= dt;
      for (final o in obs) {
        final hit = dinoX + dinoW - 6 > o.x &&
            dinoX + 6 < o.x + o.w &&
            dy > ground - o.h + 6;
        if (hit && inv <= 0) {
          inv = 50;
          lives--;
          if (lives <= 0) {
            gameOver = true;
          }
        }
      }
    });
  }

  void _answer(int i) {
    final q = quiz;
    if (q == null) return;
    answers.add({'q': q.id, 'a': i});
    setState(() {
      feedback = _isEn
          ? 'Answer saved (${answers.length}/${widget.questions.length})'
          : 'Jawaban tersimpan (${answers.length}/${widget.questions.length})';
      quiz = null;
      qIndex++;
      paused = false;
      obs.clear();
      if (qIndex >= widget.questions.length) {
        finished = true;
      }
    });
    if (finished) {
      widget.onFinish(AnswerList.from(answers));
    } else {
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final total = widget.questions.length;
        final currentQNum = min(qIndex + 1, total);
        final cactusProgress = passedObstacles % 3;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isEn
                      ? 'Question $currentQNum of $total'
                      : 'Soal $currentQNum dari $total',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                Row(
                  children: [
                    Text(
                      _isEn ? 'Lives: ' : 'Nyawa: ',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    for (int i = 0; i < 3; i++)
                      Icon(
                        i < lives ? Icons.favorite : Icons.favorite_border,
                        color: Colors.red,
                        size: 20,
                      ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      _isEn ? 'Score: $score  |  ' : 'Skor: $score  |  ',
                      style: const TextStyle(
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      _isEn
                          ? 'Cacti: $cactusProgress/3'
                          : 'Kaktus: $cactusProgress/3',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Focus(
                focusNode: _focus,
                autofocus: true,
                onKeyEvent: (node, event) {
                  if (event is KeyDownEvent &&
                      (event.logicalKey == LogicalKeyboardKey.space ||
                          event.logicalKey == LogicalKeyboardKey.arrowUp)) {
                    _jump();
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) {
                    _focus.requestFocus();
                    _jump();
                  },
                  child: AspectRatio(
                    aspectRatio: W / H,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(painter: _GamePainter(this)),
                        if (!started) _readyOverlay(),
                        if (gameOver) _gameOverOverlay(),
                        if (quiz != null) _quizOverlay(quiz!),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 28,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.space_bar_rounded, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      _isEn
                          ? 'Press Space / Up Arrow / Tap to jump'
                          : 'Tekan Spasi / Panah Atas / Tap untuk melompat',
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.help_outline_rounded, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text(
                      _isEn
                          ? 'A question appears after jumping over every 3 cacti'
                          : 'Soal Guru muncul tiap melompati 3 kaktus',
                    ),
                  ],
                ),
              ],
            ),
            if (feedback != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  feedback!,
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _readyOverlay() => Container(
        color: const Color(0x8C0D2F73),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isEn ? 'Ready to start?' : 'Siap untuk mulai?',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                _isEn
                    ? 'Jump over 3 cacti to unlock each question from your Teacher.'
                    : 'Lompati 3 kaktus untuk memunculkan setiap soal dari Guru.',
                style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _start,
                child: Text(_isEn ? 'Start!' : 'Mulai!'),
              ),
            ],
          ),
        ),
      );

  Widget _gameOverOverlay() => Container(
        color: const Color(0x8CB00020),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Game Over!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isEn
                    ? 'You ran out of lives after hitting a cactus.\nFinal Score: $score | Cacti Passed: $passedObstacles'
                    : 'Nyawa kamu habis karena menabrak kaktus.\nSkor Akhir: $score | Kaktus Dilewati: $passedObstacles',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: _restartGame,
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: Text(
                  _isEn ? 'Try Again' : 'Coba Lagi',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _quizOverlay(Question q) => Container(
        color: const Color(0x8C0D2F73),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(10),
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 560),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isEn
                      ? 'Question ${qIndex + 1} of ${widget.questions.length}'
                      : 'Soal ${qIndex + 1} dari ${widget.questions.length}',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  q.prompt,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                ),
                for (int i = 0; i < q.options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.all(12),
                      ),
                      onPressed: () => _answer(i),
                      child: Text(
                        '${String.fromCharCode(65 + i)}.  ${q.options[i]}',
                        textAlign: TextAlign.left,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

class _GamePainter extends CustomPainter {
  final _DinoGameViewState g;
  _GamePainter(this.g);
  void _rr(Canvas c, Paint p, double x, double y, double w, double h, double r) {
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      p,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    const w = _DinoGameViewState.W;
    const h = _DinoGameViewState.H;
    const ground = _DinoGameViewState.ground;
    canvas.scale(size.width / w, size.height / h);
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFCFE8FF), Color(0xFFEAF5FF), Color(0xFFF8E3B8)],
        stops: [0, 0.7, 1],
      ).createShader(const Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(const Rect.fromLTWH(0, 0, w, h), sky);
    canvas.drawCircle(
      const Offset(780, 50),
      22,
      Paint()..color = const Color(0xFFFFD25A),
    );
    final cloud = Paint()..color = const Color(0xE6FFFFFF);
    for (final base in const [200.0, 560.0, 800.0]) {
      final cx = ((base - g.time * 0.6) % (w + 120)) - 60;
      final cy = base == 560.0 ? 80.0 : (base == 200.0 ? 50.0 : 40.0);
      canvas.drawCircle(Offset(cx, cy), 16, cloud);
      canvas.drawCircle(Offset(cx + 18, cy + 4), 14, cloud);
      canvas.drawCircle(Offset(cx - 18, cy + 5), 12, cloud);
    }
    canvas.drawRect(
      const Rect.fromLTWH(0, ground + 2, w, h - ground),
      Paint()..color = const Color(0xFFF2CF92),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, ground + 1, w, 2),
      Paint()..color = const Color(0xFFD8B06A),
    );
    final cactus = Paint()..color = const Color(0xFF2F9E6B);
    for (final o in g.obs) {
      final y = ground - o.h + 2;
      _rr(canvas, cactus, o.x, y, o.w, o.h, 6);
      _rr(canvas, cactus, o.x - 9, y + 12, 9, 6, 3);
      _rr(canvas, cactus, o.x - 9, y + 6, 6, 12, 3);
      _rr(canvas, cactus, o.x + o.w, y + 18, 9, 6, 3);
      _rr(canvas, cactus, o.x + o.w + 3, y + 10, 6, 14, 3);
    }
    final blink = g.inv > 0 && (g.time ~/ 4) % 2 == 0;
    if (!blink) {
      final p = Paint()..color = const Color(0xFF1B4FB8);
      const x = _DinoGameViewState.dinoX;
      final y = g.dy - _DinoGameViewState.dinoH + 2;
      final step = g.onGround && (g.time ~/ 6) % 2 == 0;
      _rr(canvas, p, x + 8, y + 14, 26, 24, 6);
      _rr(canvas, p, x + 18, y, 22, 18, 6);
      _rr(canvas, p, x, y + 20, 14, 8, 4);
      _rr(canvas, p, x + 12, y + 36, 7, 6, 2);
      _rr(canvas, p, x + 24, y + (step ? 33 : 36), 7, step ? 9 : 6, 2);
      _rr(canvas, p, x + 30, y + 22, 9, 5, 2);
      canvas.drawCircle(Offset(x + 34, y + 7), 3, Paint()..color = Colors.white);
      canvas.drawCircle(
        Offset(x + 35, y + 7),
        1.5,
        Paint()..color = const Color(0xFF0D2F73),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GamePainter oldDelegate) => true;
}