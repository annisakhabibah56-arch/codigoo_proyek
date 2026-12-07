import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data.dart';
import 'i18n.dart';

List<Map<String, dynamic>> _rows(dynamic r) =>
    (r as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();

/// All Supabase calls live here.
class Repo {
  static SupabaseClient get sb => Supabase.instance.client;
  static String get uid => sb.auth.currentUser!.id;

  // ---- auth ----
  static Future<void> signIn(String email, String pw) =>
      sb.auth.signInWithPassword(email: email.trim(), password: pw);

  static Future<AuthResponse> signUp(String email, String pw, Map<String, dynamic> data) =>
      sb.auth.signUp(email: email.trim(), password: pw, data: data);

  static Future<bool> checkTeacherCode(String code) async {
    final r = await sb.rpc('check_teacher_code', params: {'p_code': code});
    return r == true;
  }

  static Future<void> signOut() => sb.auth.signOut();

  // ---- profile / streak ----
  static Future<Profile?> myProfile() async {
    final u = sb.auth.currentUser;
    if (u == null) return null;
    final m = await sb.from('profiles').select().eq('id', u.id).maybeSingle();
    return m == null ? null : Profile.fromMap(Map<String, dynamic>.from(m));
  }

  static Future<void> saveProfile(Profile p) async {
    await sb.from('profiles').update(p.toUpdate()).eq('id', p.id);
  }

  static Future<Map<String, dynamic>> touchStreak() async {
    final r = await sb.rpc('touch_streak');
    return Map<String, dynamic>.from(r as Map);
  }

  static Future<Set<String>> streakDays() async {
    final r = await sb.from('streak_days').select('day').eq('user_id', uid).order('day', ascending: false).limit(30);
    return _rows(r).map((e) => e['day'].toString()).toSet();
  }

  // ---- materials ----
  static Future<List<Module>> modules() async {
    final r = await sb.from('materials').select().order('position');
    return _rows(r).map(Module.fromMap).toList();
  }

  static Future<void> saveModule(Module m) async {
    if (m.id.isEmpty) {
      await sb.from('materials').insert(m.toMap());
    } else {
      await sb.from('materials').update(m.toMap()).eq('id', m.id);
    }
  }

  static Future<void> deleteModule(String id) async {
    await sb.from('materials').delete().eq('id', id);
  }

  static String _mime(String name) {
    final e = name.split('.').last.toLowerCase();
    const types = {
      'pdf': 'application/pdf',
      'doc': 'application/msword',
      'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'ppt': 'application/vnd.ms-powerpoint',
      'pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      'xls': 'application/vnd.ms-excel',
      'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'txt': 'text/plain',
      'zip': 'application/zip',
      'png': 'image/png',
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'mp4': 'video/mp4',
    };
    return types[e] ?? 'application/octet-stream';
  }

  /// Uploads any learning file (PDF, Word, PowerPoint, Excel, image, zip, video...) to the public bucket.
  static Future<String> uploadFile(Uint8List bytes, String name) async {
    final safe = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path = '${DateTime.now().millisecondsSinceEpoch}_$safe';
    await sb.storage.from('materials').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: _mime(name), upsert: true),
        );
    return sb.storage.from('materials').getPublicUrl(path);
  }

  static Future<Set<String>> completed() async {
    final r = await sb.from('material_progress').select('material_id').eq('user_id', uid);
    return _rows(r).map((e) => e['material_id'].toString()).toSet();
  }

  static Future<int> completeModule(String id) async {
    final r = await sb.rpc('complete_material', params: {'p_id': id});
    return (r as num).toInt();
  }

  static Future<int> bpBalance() async {
    final r = await sb.rpc('bp_balance');
    return (r as num).toInt();
  }

  // ---- tests ----
  static Future<List<TestInfo>> tests() async {
    final r = await sb.from('tests').select().order('created_at');
    return _rows(r).map(TestInfo.fromMap).toList();
  }

  static Future<void> saveTest(String? id, String kind, String title, String desc) async {
    final data = {'kind': kind, 'title': title, 'description': desc};
    if (id == null) {
      await sb.from('tests').insert(data);
    } else {
      await sb.from('tests').update(data).eq('id', id);
    }
  }

  static Future<void> deleteTest(String id) async {
    await sb.from('tests').delete().eq('id', id);
  }

  static Future<List<Question>> questions(String testId) async {
    final r = await sb.from('questions').select().eq('test_id', testId).order('position');
    return _rows(r).map(Question.fromMap).toList();
  }

  static Future<void> saveQuestion(Question q) async {
    if (q.id.isEmpty) {
      await sb.from('questions').insert(q.toMap());
    } else {
      await sb.from('questions').update(q.toMap()).eq('id', q.id);
    }
  }

  static Future<void> deleteQuestion(String id) async {
    await sb.from('questions').delete().eq('id', id);
  }

  static Future<List<Attempt>> myAttempts() async {
    final r = await sb.from('attempts').select().eq('user_id', uid).order('created_at');
    return _rows(r).map(Attempt.fromMap).toList();
  }

  static Future<Map<String, dynamic>> submitAttempt(String testId, List<Map<String, dynamic>> answers,
      {bool remedial = false}) async {
    final r = await sb.rpc('submit_attempt',
        params: {'p_test': testId, 'p_answers': answers, 'p_remedial': remedial});
    return Map<String, dynamic>.from(r as Map);
  }

  // ---- remedial ----
  static Future<Candidate?> remedialCandidate() async {
    final r = await sb.rpc('remedial_candidate');
    if (r == null) return null;
    final m = Map<String, dynamic>.from(r as Map);
    return Candidate(m['test_id'].toString(), m['title'].toString(), (m['score'] as num).toInt());
  }

  static Future<Map<String, dynamic>> redeemRemedial() async {
    final r = await sb.rpc('redeem_remedial');
    return Map<String, dynamic>.from(r as Map);
  }

  static Future<Ticket?> activeTicket() async {
    final r = await sb
        .from('remedial_tickets')
        .select()
        .eq('user_id', uid)
        .eq('status', 'active')
        .limit(1);
    final l = _rows(r);
    return l.isEmpty ? null : Ticket(l.first['id'].toString(), l.first['test_id'].toString());
  }

  // ---- projects ----
  static Future<List<Project>> projects() async {
    final r = await sb.from('projects').select().order('created_at', ascending: false);
    return _rows(r).map(Project.fromMap).toList();
  }

  static Future<void> saveProject(String? id, Project p) async {
    if (id == null) {
      await sb.from('projects').insert(p.toMap());
    } else {
      await sb.from('projects').update(p.toMap()).eq('id', id);
    }
  }

  static Future<void> deleteProject(String id) async {
    await sb.from('projects').delete().eq('id', id);
  }

  static Future<List<Submission>> mySubmissions() async {
    final r = await sb.from('submissions').select().eq('user_id', uid);
    return _rows(r).map(Submission.fromMap).toList();
  }

  static Future<void> submitProject(String projectId, String content) async {
    await sb.from('submissions').upsert(
      {
        'project_id': projectId,
        'user_id': uid,
        'content': content,
        'submitted_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'project_id,user_id',
    );
  }

  static Future<List<Submission>> submissionsFor(String projectId) async {
    final r = await sb
        .from('submissions')
        .select('*, profiles(full_name, class_name)')
        .eq('project_id', projectId)
        .order('submitted_at');
    return _rows(r).map(Submission.fromMap).toList();
  }

  static Future<void> gradeSubmission(String id, int score, String feedback) async {
    await sb.from('submissions').update({'score': score, 'feedback': feedback}).eq('id', id);
  }

  // ---- teacher monitoring ----
  static Future<List<Profile>> students() async {
    final r = await sb.from('profiles').select().eq('role', 'student').order('full_name');
    return _rows(r).map(Profile.fromMap).toList();
  }

  static Future<List<Attempt>> allAttempts() async {
    final r = await sb.from('attempts').select().limit(5000);
    return _rows(r).map(Attempt.fromMap).toList();
  }

  static Future<List<Map<String, dynamic>>> allProgress() async =>
      _rows(await sb.from('material_progress').select('user_id, material_id').limit(5000));

  static Future<List<Map<String, dynamic>>> allBp() async =>
      _rows(await sb.from('bp_log').select('user_id, amount').limit(5000));

  // ---- AI ----
  static Future<String> askAi(List<Map<String, String>> messages) async {
    try {
      final res = await sb.functions.invoke('ai-chat', body: {'messages': messages, 'lang': langNotifier.value});
      final d = res.data;
      if (d is Map && d['reply'] != null) return d['reply'].toString();
      if (d is Map && d['error'] != null) throw d['error'].toString();
      throw 'Empty response';
    } on FunctionException catch (e) {
      final det = e.details;
      throw (det is Map && det['error'] != null) ? det['error'].toString() : 'AI service error (${e.status}).';
    }
  }
}
