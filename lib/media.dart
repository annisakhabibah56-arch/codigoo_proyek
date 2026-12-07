import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

// ───────────── Rich text (headings, bullets, **bold**, code fences) ─────────────
List<InlineSpan> _spans(String s, TextStyle base) {
  final parts = s.split('**');
  return [
    for (int i = 0; i < parts.length; i++)
      TextSpan(
          text: parts[i],
          style: i.isOdd ? base.copyWith(fontWeight: FontWeight.w800) : base),
  ];
}

class RichContent extends StatelessWidget {
  final String text;
  const RichContent(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final out = <Widget>[];
    final code = <String>[];
    var inCode = false;
    final base = TextStyle(
        height: 1.65,
        fontSize: 15,
        color: Theme.of(context).colorScheme.onSurface);
    for (final raw in text.split('\n')) {
      if (raw.trim().startsWith('```')) {
        if (inCode) {
          out.add(CodeBlock(code.join('\n')));
          code.clear();
        }
        inCode = !inCode;
        continue;
      }
      if (inCode) {
        code.add(raw);
        continue;
      }
      final l = raw.trimRight();
      if (l.isEmpty) continue;
      if (l.startsWith('#')) {
        out.add(Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: Text(l.replaceFirst(RegExp(r'^#+\s*'), ''),
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w900, color: kBlue)),
        ));
      } else if (l.startsWith('- ')) {
        out.add(Padding(
          padding: const EdgeInsets.only(left: 6, top: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
                padding: EdgeInsets.only(top: 8, right: 10),
                child: Icon(Icons.circle, size: 6, color: kOrange)),
            Expanded(
                child:
                    Text.rich(TextSpan(children: _spans(l.substring(2), base)))),
          ]),
        ));
      } else {
        out.add(Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text.rich(TextSpan(children: _spans(l, base))),
        ));
      }
    }
    if (inCode && code.isNotEmpty) out.add(CodeBlock(code.join('\n')));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: out);
  }
}

// ───────────── YouTube ─────────────
String? youtubeId(String url) {
  final u = Uri.tryParse(url.trim());
  if (u == null) return null;
  if (u.host.contains('youtu.be') && u.pathSegments.isNotEmpty) {
    return u.pathSegments.first;
  }
  if (u.queryParameters['v'] != null) return u.queryParameters['v'];
  final i = u.pathSegments.indexWhere((s) => s == 'embed' || s == 'shorts');
  if (i > -1 && u.pathSegments.length > i + 1) return u.pathSegments[i + 1];
  return null;
}

class VideoBox extends StatefulWidget {
  final String url;
  const VideoBox(this.url, {super.key});
  @override
  State<VideoBox> createState() => _VideoBoxState();
}

class _VideoBoxState extends State<VideoBox> {
  YoutubePlayerController? _c;

  bool get _supported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void initState() {
    super.initState();
    final id = youtubeId(widget.url);
    if (id != null && _supported) {
      _c = YoutubePlayerController.fromVideoId(
        videoId: id,
        autoPlay: false,
        params: const YoutubePlayerParams(showFullscreenButton: true),
      );
    }
  }

  @override
  void dispose() {
    _c?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (_c != null)
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: YoutubePlayer(controller: _c!, aspectRatio: 16 / 9),
        )
      else
        Container(
          height: 160,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: softC(context), borderRadius: BorderRadius.circular(14)),
          child: Text('Video preview is not available on this platform.',
              style: TextStyle(color: muted(context))),
        ),
      const SizedBox(height: 8),
      TextButton.icon(
        onPressed: () => launchUrl(Uri.parse(widget.url),
            mode: LaunchMode.externalApplication),
        icon: const Icon(Icons.open_in_new_rounded, size: 18),
        label: const Text('Open on YouTube'),
      ),
    ]);
  }
}

// ───────────── PDF Generator (Langsung Buat PDF dari Teks Modul) ─────────────
String _ascii(String s) => s
    .replaceAll('**', '')
    .replaceAll('—', '-')
    .replaceAll('–', '-')
    .replaceAll('’', "'")
    .replaceAll('“', '"')
    .replaceAll('”', '"')
    .replaceAll('→', '->')
    .replaceAll('≥', '>=')
    .replaceAll('≤', '<=')
    .replaceAll('•', '-')
    .replaceAll('…', '...');

/// Mengkonversi seluruh isi teks modul pembelajaran menjadi dokumen PDF resmi 
/// yang dapat diunduh/disimpan pengguna secara langsung.
Future<void> downloadModulePdf(Module m) async {
  final w = <pw.Widget>[
    pw.Text(_ascii(m.code),
        style: const pw.TextStyle(fontSize: 12, color: PdfColors.blue700)),
    pw.SizedBox(height: 4),
    pw.Text(_ascii(m.title),
        style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
    pw.SizedBox(height: 6),
    pw.Text('Topik: ${_ascii(m.topics)}',
        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
    pw.SizedBox(height: 10),
    pw.Divider(),
    pw.SizedBox(height: 10),
  ];

  final code = <String>[];
  var inCode = false;
  for (final raw in m.content.split('\n')) {
    if (raw.trim().startsWith('```')) {
      if (inCode) {
        w.add(pw.Container(
          width: double.infinity,
          margin: const pw.EdgeInsets.symmetric(vertical: 6),
          padding: const pw.EdgeInsets.all(8),
          color: PdfColors.grey200,
          child: pw.Text(_ascii(code.join('\n')),
              style: pw.TextStyle(font: pw.Font.courier(), fontSize: 9)),
        ));
        code.clear();
      }
      inCode = !inCode;
      continue;
    }
    if (inCode) {
      code.add(raw);
      continue;
    }
    final l = raw.trimRight();
    if (l.isEmpty) continue;
    if (l.startsWith('#')) {
      w.add(pw.Header(
          level: 1, text: _ascii(l.replaceFirst(RegExp(r'^#+\s*'), ''))));
    } else if (l.startsWith('- ')) {
      w.add(pw.Bullet(
          text: _ascii(l.substring(2)),
          style: const pw.TextStyle(fontSize: 11)));
    } else {
      w.add(pw.Paragraph(
          text: _ascii(l),
          style: const pw.TextStyle(fontSize: 11, lineSpacing: 3)));
    }
  }

  final doc = pw.Document();
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(36),
    build: (_) => w,
  ));

  final fileName = m.code.toLowerCase().replaceAll(' ', '_');
  await Printing.sharePdf(
      bytes: await doc.save(), filename: 'codigoo_$fileName.pdf');
}