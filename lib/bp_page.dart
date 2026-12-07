import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'app_state.dart';
import 'theme.dart';
import 'widgets.dart';

String _cleanModName(String raw) {
  final cleaned = raw
      .replaceFirst(RegExp(r'^(MOD|Modul|Module)\s*[-_#]?\s*\d+\s*[:—–-]\s*', caseSensitive: false), '')
      .trim();
  if (langNotifier.value != 'en') return cleaned;
  final lower = cleaned.toLowerCase();
  if (lower.contains('logika') || lower.contains('algoritma')) {
    return 'Programming Logic & Algorithms';
  }
  if (lower.contains('objek') || lower.contains('oop')) {
    return 'Object-Oriented Programming (OOP)';
  }
  if (lower.contains('basis data') || lower.contains('relational') || lower.contains('relasional') || lower.contains('sql')) {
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

class BpPage extends StatefulWidget {
  final Go go;
  const BpPage({super.key, required this.go});
  @override
  State<BpPage> createState() => _BpPageState();
}

class _BpPageState extends State<BpPage> {
  static const int _jarCapacity = 200;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, lang, __) {
        final isEn = lang == 'en';
        final bp = app.jar; // Maksimal 200 BP
        final jarProgress = (bp / _jarCapacity).clamp(0.0, 1.0);
        final modules = app.modules.isEmpty
            ? [
                (id: 'm1', title: isEn ? 'Programming Logic & Algorithms' : 'Logika Pemrograman & Algoritma'),
                (id: 'm2', title: isEn ? 'Object-Oriented Programming (OOP)' : 'Pemrograman Berbasis Objek (OOP)'),
                (id: 'm3', title: isEn ? 'Relational Databases & SQL' : 'Basis Data Relasional & SQL'),
                (id: 'm4', title: isEn ? 'Front-End Web Programming' : 'Pemrograman Web Front-End'),
                (id: 'm5', title: isEn ? 'Back-End Web Development & API' : 'Pengembangan Web Back-End & API'),
              ]
            : app.modules.map((m) => (id: m.id, title: _cleanModName(m.title))).toList();
        final targetPostId = app.postTests.isNotEmpty ? app.postTests.first.id : 'post_1';
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            tr('BP Jar'),
            subtitle: isEn
                ? 'Collect up to $_jarCapacity BP from 3 Consecutive Streak (+10 BP), Pre Test (+25 BP), Post Test (+40 BP), and Modules (+15 BP/module).'
                : 'Kumpulkan maksimal $_jarCapacity BP dari 3 Streak Berturut-turut (+10 BP), Pre Test (+25 BP), Post Test (+40 BP), dan Modul (+15 BP/modul).',
          ),
          RGrid(
            cols: 2,
            children: [
              // Kiri: Visual Toples BP (Max 200 BP)
              CCard(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  SizedBox(
                    width: 170,
                    height: 230,
                    child: CustomPaint(
                      painter: _JarPainter(jarProgress),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('$bp / $_jarCapacity BP', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: kBlue)),
                  const SizedBox(height: 6),
                  Tag(
                    bp >= _jarCapacity
                        ? (isEn ? 'JAR FULL — READY TO REDEEM!' : 'TOPLES PENUH — SIAP TUKAR!')
                        : (bp >= 100
                            ? (isEn ? 'READY FOR REMEDIAL TICKET' : 'SIAP TUKAR TIKET REMEDIAL')
                            : (isEn ? 'COLLECT BP' : 'KUMPULKAN BP')),
                    kind: bp >= 100 ? 'ok' : 'warn',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    app.hintTokens > 0
                        ? (isEn
                            ? '${app.hintTokens} Post Test Hints Available (1 Hint / Question)'
                            : '${app.hintTokens} Hint Post Test Tersedia (1 Hint / Soal)')
                        : (isEn
                            ? 'Redeem 150 BP for Remedial Ticket + 5 Hints (1 per Question)'
                            : 'Tukar 150 BP untuk Tiket Remedial + 5 Hint (1 per Soal)'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted(context), fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ]),
              ),
              // Kanan: Cara Mendapat BP & Penukaran Hadiah
              Column(children: [
                CCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('How to earn BP', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(children: [
                        Icon(
                          app.streakBonusClaimed ? Icons.check_circle_rounded : Icons.local_fire_department_rounded,
                          color: app.streakBonusClaimed ? kGreen : kOrange,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEn
                                ? '3 Consecutive Streak (${app.userStreak}/3 Days)'
                                : '3 Streak Berturut-turut (${app.userStreak}/3 Hari)',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Tag(
                          app.streakBonusClaimed
                              ? (isEn ? 'Claimed (+10 BP)' : 'Diklaim (+10 BP)')
                              : (isEn ? '+10 BP (Not consecutive)' : '+10 BP (Belum berturut)'),
                          kind: app.streakBonusClaimed ? 'ok' : 'warn',
                        ),
                      ]),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(children: [
                        Icon(
                          app.preRewardClaimed ? Icons.check_circle_rounded : Icons.sports_esports_rounded,
                          color: app.preRewardClaimed ? kGreen : kBlue,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEn ? 'Pre Test (1x Reward Claim)' : 'Pre Test (1x Klaim Hadiah)',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Tag(
                          app.preRewardClaimed ? (isEn ? 'Claimed (+25 BP)' : 'Diklaim (+25 BP)') : '+25 BP',
                          kind: app.preRewardClaimed ? 'ok' : 'warn',
                        ),
                      ]),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(children: [
                        Icon(
                          app.postRewardClaimed ? Icons.check_circle_rounded : Icons.fact_check_rounded,
                          color: app.postRewardClaimed ? kGreen : const Color(0xFF14B8A6),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEn ? 'Post Test (1x Reward Claim)' : 'Post Test (1x Klaim Hadiah)',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Tag(
                          app.postRewardClaimed ? (isEn ? 'Claimed (+40 BP)' : 'Diklaim (+40 BP)') : '+40 BP',
                          kind: app.postRewardClaimed ? 'ok' : 'warn',
                        ),
                      ]),
                    ),
                    const Divider(height: 18),
                    for (final m in modules)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(children: [
                          Icon(
                            app.done.contains(m.id) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            color: app.done.contains(m.id) ? kGreen : muted(context),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              m.title,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Tag(app.done.contains(m.id) ? '+15 BP' : '0 BP', kind: app.done.contains(m.id) ? 'ok' : 'warn'),
                        ]),
                      ),
                  ]),
                ),
                const SizedBox(height: 14),
                CCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [
                      Icon(Icons.confirmation_number_rounded, color: kOrange),
                      SizedBox(width: 8),
                      Text('Redeem BP Rewards', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    ]),
                    const SizedBox(height: 6),
                    Text(
                      isEn
                          ? 'Redeem BP to retake Post Test (Remedial) or unlock 1 Hint per Post Test question (5 questions):'
                          : 'Tukarkan BP untuk mengulang Post Test (Remedial) atau membuka 1 Hint pada setiap soal Post Test (5 soal):',
                      style: TextStyle(color: muted(context), fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: bp >= 100
                            ? () {
                                if (app.redeemRemedialTicketFor(targetPostId)) {
                                  setState(() {});
                                  showToast(context, tr('Tiket Remedial berhasil ditukar!'));
                                  widget.go('posttest', 'remedial:$targetPostId');
                                } else {
                                  showToast(context, tr('Tiket Remedial sudah aktif untuk tes ini.'));
                                }
                              }
                            : null,
                        icon: const Icon(Icons.swap_horiz_rounded),
                        label: Text(bp >= 100
                            ? (isEn ? 'Redeem Remedial Ticket (100 BP)' : 'Tukar Tiket Remedial (100 BP)')
                            : (isEn ? 'Need 100 BP' : 'Butuh 100 BP')),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: bp >= 150
                            ? () {
                                if (app.redeemRemedialAndHintFor(targetPostId)) {
                                  setState(() {});
                                  showToast(context, tr('Tiket Remedial + 5 Hint (1 Hint per Soal) aktif!'));
                                  widget.go('posttest', 'remedial:$targetPostId');
                                } else {
                                  showToast(context, tr('Paket Remedial + Hint sudah aktif untuk tes ini.'));
                                }
                              }
                            : null,
                        icon: const Icon(Icons.auto_awesome_rounded),
                        label: Text(bp >= 150
                            ? (isEn ? 'Redeem Remedial + 5 Post Test Hints (150 BP)' : 'Tukar Remedial + 5 Hint Post Test (150 BP)')
                            : (isEn ? 'Need 150 BP' : 'Butuh 150 BP')),
                      ),
                    ),
                  ]),
                ),
              ]),
            ],
          ),
        ]);
      },
    );
  }
}

class _JarPainter extends CustomPainter {
  final double fill;
  _JarPainter(this.fill);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.14, w * 0.76, h * 0.82),
      const Radius.circular(28),
    );
    canvas.save();
    canvas.clipRRect(bodyRect);
    final fillHeight = (h * 0.82) * fill;
    if (fillHeight > 0) {
      final liquidPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF38BDF8), kBlue],
        ).createShader(Rect.fromLTWH(0, h - fillHeight, w, fillHeight));
      canvas.drawRect(
        Rect.fromLTWH(w * 0.12, h * 0.96 - fillHeight, w * 0.76, fillHeight),
        liquidPaint,
      );
    }
    canvas.restore();
    final borderPaint = Paint()
      ..color = kBlue.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawRRect(bodyRect, borderPaint);
    final lidRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.04, w * 0.56, h * 0.11),
      const Radius.circular(10),
    );
    canvas.drawRRect(lidRect, Paint()..color = const Color(0xFF0F2B6B));
    final tickPaint = Paint()
      ..color = kBlue.withValues(alpha: 0.5)
      ..strokeWidth = 1.5;
    for (int level = 50; level <= 200; level += 50) {
      final y = h * 0.96 - ((level / 200) * (h * 0.82));
      canvas.drawLine(Offset(w * 0.72, y), Offset(w * 0.88, y), tickPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: '$level',
          style: TextStyle(color: kBlue.withValues(alpha: 0.85), fontSize: 10, fontWeight: FontWeight.w800),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(w * 0.91, y - 6));
    }
  }

  @override
  bool shouldRepaint(covariant _JarPainter old) => old.fill != fill;
}