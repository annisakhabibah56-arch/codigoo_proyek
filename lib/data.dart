// Data models for Codigoo. All content lives in Supabase (see supabase/seed.sql).
String _s(dynamic v) => v == null ? '' : v.toString();
DateTime? _dt(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
int _i(dynamic v, [int d = 0]) => v == null ? d : (v as num).toInt();
String fmtDate(DateTime? d) => d == null
    ? ''
    : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
const _mon = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String prettyDate(DateTime? d) => d == null ? '-' : '${d.day} ${_mon[d.month - 1]} ${d.year}';

extension IterX<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}

class Profile {
  final String id, role;
  String fullName, username, email, phone, gender, address, school, major, gradeLevel,
      className, studentId, nip, subjects, expertise, education, classesTaught, bio;
  DateTime? birthDate, lastActive;
  int experienceYears, streak, longest;

  Profile({
    required this.id,
    required this.role,
    this.fullName = '',
    this.username = '',
    this.email = '',
    this.phone = '',
    this.gender = '',
    this.address = '',
    this.school = '',
    this.major = 'Software Engineering (RPL)',
    this.gradeLevel = '',
    this.className = '',
    this.studentId = '',
    this.nip = '',
    this.subjects = '',
    this.expertise = '',
    this.education = '',
    this.classesTaught = '',
    this.bio = '',
    this.birthDate,
    this.lastActive,
    this.experienceYears = 0,
    this.streak = 0,
    this.longest = 0,
  });

  bool get isTeacher => role == 'teacher';
  String get firstName => fullName.trim().isEmpty ? 'there' : fullName.trim().split(' ').first;

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
        id: _s(m['id']),
        role: _s(m['role']),
        fullName: _s(m['full_name']),
        username: _s(m['username']),
        email: _s(m['email']),
        phone: _s(m['phone']),
        gender: _s(m['gender']),
        address: _s(m['address']),
        school: _s(m['school']),
        major: _s(m['major']),
        gradeLevel: _s(m['grade_level']),
        className: _s(m['class_name']),
        studentId: _s(m['student_id']),
        nip: _s(m['nip']),
        subjects: _s(m['subjects']),
        expertise: _s(m['expertise']),
        education: _s(m['education']),
        classesTaught: _s(m['classes_taught']),
        bio: _s(m['bio']),
        birthDate: _dt(m['birth_date']),
        lastActive: _dt(m['last_active']),
        experienceYears: _i(m['experience_years']),
        streak: _i(m['streak_count'] ?? m['streak']),
        longest: _i(m['longest_streak'] ?? m['longest']),
      );

  factory Profile.fromJson(Map<String, dynamic> m) => Profile.fromMap(m);

  Map<String, String> get form => {
        'full_name': fullName,
        'username': username,
        'phone': phone,
        'gender': gender,
        'birth_date': fmtDate(birthDate),
        'address': address,
        'school': school,
        'grade_level': gradeLevel,
        'class_name': className,
        'student_id': studentId,
        'bio': bio,
        'nip': nip,
        'subjects': subjects,
        'expertise': expertise,
        'education': education,
        'experience_years': experienceYears == 0 ? '' : '$experienceYears',
        'classes_taught': classesTaught,
      };

  void applyForm(Map<String, String> f) {
    fullName = f['full_name'] ?? fullName;
    username = f['username'] ?? username;
    phone = f['phone'] ?? phone;
    gender = f['gender'] ?? gender;
    birthDate = DateTime.tryParse(f['birth_date'] ?? '');
    address = f['address'] ?? address;
    school = f['school'] ?? school;
    gradeLevel = f['grade_level'] ?? gradeLevel;
    className = f['class_name'] ?? className;
    studentId = f['student_id'] ?? studentId;
    bio = f['bio'] ?? bio;
    nip = f['nip'] ?? nip;
    subjects = f['subjects'] ?? subjects;
    expertise = f['expertise'] ?? expertise;
    education = f['education'] ?? education;
    experienceYears = int.tryParse(f['experience_years'] ?? '') ?? 0;
    classesTaught = f['classes_taught'] ?? classesTaught;
  }

  Map<String, dynamic> toUpdate() {
    final f = form;
    return {
      ...f,
      'birth_date': birthDate == null ? null : fmtDate(birthDate),
      'experience_years': experienceYears,
    };
  }
}

class Module {
  final String id, code, title, topics, content, videoUrl, pdfUrl;
  final int position;

  bool get fileIsPdf => pdfUrl.isEmpty || pdfUrl.split('?').first.toLowerCase().endsWith('.pdf');

  Module({
    this.id = '',
    this.position = 0,
    required this.code,
    required this.title,
    this.topics = '',
    this.content = '',
    this.videoUrl = '',
    this.pdfUrl = '',
  });

  factory Module.fromMap(Map<String, dynamic> m) => Module(
        id: _s(m['id']),
        position: _i(m['position']),
        code: _s(m['code']),
        title: _s(m['title']),
        topics: _s(m['topics']),
        content: _s(m['content']),
        videoUrl: _s(m['video_url']),
        pdfUrl: _s(m['pdf_url']),
      );

  factory Module.fromJson(Map<String, dynamic> m) => Module.fromMap(m);

  Map<String, dynamic> toMap() => {
        'position': position,
        'code': code,
        'title': title,
        'topics': topics,
        'content': content,
        'video_url': videoUrl.isEmpty ? null : videoUrl,
        'pdf_url': pdfUrl.isEmpty ? null : pdfUrl,
      };
}

List<Module> getDefaultModules() {
  return [
    Module(
      id: 'm1',
      code: 'MOD-01',
      title: 'Logika Pemrograman & Algoritma',
      position: 1,
      topics: 'Algoritma, Flowchart, Pseudocode, Tipe Data, Variable',
      content: '''
1. Pengantar Logika Pemrograman
Logika pemrograman adalah fondasi utama dalam menyusun urutan instruksi yang logis dan terstruktur agar komputer dapat menyelesaikan masalah secara efisien.

2. Representasi Algoritma
- Flowchart: Menggunakan simbol standar ISO seperti Terminator (Mulai/Selesai), Process (Eksekusi), Decision (Percabangan/Kondisi), dan Input/Output.
- Pseudocode: Bahasa deskriptif yang menyerupai bahasa pemrograman asli tetapi mudah dibaca oleh manusia.

3. Variabel, Tipe Data, dan Manajemen Memori RAM
- Variabel: Alokasi lokasi penyimpanan sementara di memori RAM yang memiliki nama penanda (identifier).
- Tipe Data Dasar: Integer, Double/Float, String, Boolean.
- Operator: Operator Aritmatika (+, -, *, /), Relasional (==, !=, >, <), dan Logika (AND / &&, OR / ||, NOT / !).
''',
      videoUrl: 'https://youtu.be/60K7zxIjHQo?si=Hd4q3Te42XjmGzyT',
    ),
    Module(
      id: 'm2',
      code: 'MOD-02',
      title: 'Pemrograman Berbasis Objek (OOP)',
      position: 2,
      topics: 'Class, Object, Encapsulation, Inheritance, Polymorphism',
      content: '''
1. Konsep Dasar OOP
OOP (Object-Oriented Programming) memodelkan perangkat lunak berdasarkan objek dunia nyata yang memiliki Atribut (Data) dan Method (Perilaku).

2. 4 Pilar Utama OOP
- Encapsulation: Menyembunyikan data internal menggunakan akses modifier (private/public) dan menyediakan getter/setter yang aman.
- Inheritance: Pewarisan sifat dan method dari Parent Class ke Child Class untuk menghindari duplikasi kode.
- Polymorphism: Kemampuan method untuk memiliki bentuk atau perilaku berbeda tergantung objek panggilannya.
- Abstraction: Menyediakan interface sederhana tanpa menampilkan detail implementasi yang rumit.
''',
      videoUrl: 'https://youtu.be/1PjHsUnOkes?si=vVCww69PMg2X7mSC',
    ),
    Module(
      id: 'm3',
      code: 'MOD-03',
      title: 'Basis Data Relasional & SQL',
      position: 3,
      topics: 'RDBMS, Primary Key, Foreign Key, DDL, DML, JOIN',
      content: '''
1. Basis Data Relasional
Sistem penyimpanan data terstruktur yang menghubungkan antar tabel menggunakan relasi Primary Key (PK) dan Foreign Key (FK).

2. Perintah Dasar SQL
- DDL (Data Definition Language): CREATE TABLE, ALTER TABLE, DROP TABLE.
- DML (Data Manipulation Language): SELECT, INSERT INTO, UPDATE, DELETE.
- Query Relasi: INNER JOIN, LEFT JOIN, dan RIGHT JOIN untuk mengambil data dari beberapa tabel relasional.
''',
      videoUrl: 'https://youtu.be/V02WnfI1PnM?si=HPKwMAXV9x-g7TgA',
    ),
    Module(
      id: 'm4',
      code: 'MOD-04',
      title: 'Pemrograman Web Front-End',
      position: 4,
      topics: 'HTML5, CSS3, JavaScript DOM, Responsive Layout',
      content: '''
1. HTML5 & CSS3
- HTML5: Menyusun struktur dokumen web menggunakan elemen semantik (<header>, <main>, <footer>).
- CSS3: Mengatur tampilan visual, layout Flexbox/Grid, serta Media Queries untuk tampilan responsif di layar HP maupun Desktop.

2. JavaScript DOM Manipulation
Interaktivitas web diatur melalui Manipulasi Event Listener pada Document Object Model (DOM).
''',
      videoUrl: 'https://youtu.be/RUTV_5m4VeI?si=-VHSP1JR0BofOTmC',
    ),
    Module(
      id: 'm5',
      code: 'MOD-05',
      title: 'Pengembangan Web Back-End & API',
      position: 5,
      topics: 'RESTful API, HTTP Methods, JSON, Authentication JWT',
      content: '''
1. Arsitektur Back-End & REST API
Back-End bertanggung jawab atas pemrosesan data server, manajemen database, serta menyediakan RESTful API.

2. HTTP Methods & JSON Data
- GET (Membaca), POST (Membuat), PUT/PATCH (Memperbarui), DELETE (Menghapus).
- Format pertukaran data menggunakan JSON (JavaScript Object Notation) dengan keamanan autentikasi JWT token.
''',
      videoUrl: 'https://youtu.be/vQJJ_K1JbEA?si=dB_Lj0KViN_-vRrR',
    ),
  ];
}

class TestInfo {
  final String id, kind, title, description;
  final List<Question> questions;

  TestInfo(this.id, this.kind, this.title, this.description, [this.questions = const []]);

  factory TestInfo.fromMap(Map<String, dynamic> m) =>
      TestInfo(_s(m['id']), _s(m['kind']), _s(m['title']), _s(m['description']));

  factory TestInfo.fromJson(Map<String, dynamic> m) => TestInfo.fromMap(m);
}

class Question {
  final String id, testId, prompt, explanation, level;
  final String? moduleId;
  final List<String> options;
  final int correct, position;

  int get answerIndex => correct;

  Question({
    this.id = '',
    required this.testId,
    this.moduleId,
    this.position = 0,
    required this.prompt,
    required this.options,
    required this.correct,
    this.explanation = '',
    this.level = 'LOTS',
  });

  factory Question.fromMap(Map<String, dynamic> m) => Question(
        id: _s(m['id']),
        testId: _s(m['test_id'] ?? m['testId']),
        moduleId: m['module_id']?.toString() ?? m['moduleId']?.toString(),
        position: _i(m['position']),
        prompt: _s(m['prompt'] ?? m['question']),
        options: List<String>.from((m['options'] as List? ?? []).map((e) => e.toString())),
        correct: _i(m['correct_index'] ?? m['correct']),
        explanation: _s(m['explanation']),
        level: _s(m['level'] ?? 'HOTS'),
      );

  factory Question.fromJson(Map<String, dynamic> m) => Question.fromMap(m);

  Map<String, dynamic> toMap() => {
        'test_id': testId,
        'module_id': moduleId,
        'position': position,
        'prompt': prompt,
        'options': options,
        'correct_index': correct,
        'explanation': explanation,
        'level': level,
      };
}

class Attempt {
  final String id, userId, testId, kind;
  final int score, correct, total;
  final bool isRemedial;
  final DateTime? createdAt;
  final List<dynamic> answers;

  Attempt({
    required this.id,
    this.userId = '',
    required this.testId,
    required this.kind,
    required this.score,
    required this.correct,
    required this.total,
    this.isRemedial = false,
    this.createdAt,
    this.answers = const [],
  });

  factory Attempt.fromMap(Map<String, dynamic> m) => Attempt(
        id: _s(m['id']),
        userId: _s(m['user_id']),
        testId: _s(m['test_id']),
        kind: _s(m['kind']),
        score: _i(m['score']),
        correct: _i(m['correct'] ?? m['correct_count']),
        total: _i(m['total'] ?? m['total_questions']),
        isRemedial: m['is_remedial'] == true,
        createdAt: _dt(m['created_at']),
        answers: (m['answers'] as List?) ?? const [],
      );

  factory Attempt.fromJson(Map<String, dynamic> m) => Attempt.fromMap(m);
}

class Ticket {
  final String id, testId;
  final bool used;

  Ticket(this.id, this.testId, {this.used = false});

  factory Ticket.fromMap(Map<String, dynamic> m) => Ticket(
        _s(m['id']),
        _s(m['test_id']),
        used: m['used'] == true,
      );

  factory Ticket.fromJson(Map<String, dynamic> m) => Ticket.fromMap(m);
}

class Candidate {
  final String testId, title;
  final int score;
  Candidate(this.testId, this.title, this.score);
}

class Project {
  final String id, title, description;
  final DateTime? dueDate;
  final int maxScore;

  Project({this.id = '', required this.title, this.description = '', this.dueDate, this.maxScore = 100});

  factory Project.fromMap(Map<String, dynamic> m) => Project(
        id: _s(m['id']),
        title: _s(m['title']),
        description: _s(m['description']),
        dueDate: _dt(m['due_date']),
        maxScore: _i(m['max_score'], 100),
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'due_date': dueDate == null ? null : fmtDate(dueDate),
        'max_score': maxScore,
      };
}

class Submission {
  final String id, projectId, userId, content, feedback, studentName, className;
  final DateTime? submittedAt;
  final int? score;

  Submission({
    required this.id,
    required this.projectId,
    required this.userId,
    required this.content,
    this.feedback = '',
    this.studentName = '',
    this.className = '',
    this.submittedAt,
    this.score,
  });

  factory Submission.fromMap(Map<String, dynamic> m) {
    final p = m['profiles'];
    return Submission(
      id: _s(m['id']),
      projectId: _s(m['project_id']),
      userId: _s(m['user_id']),
      content: _s(m['content']),
      feedback: _s(m['feedback']),
      submittedAt: _dt(m['submitted_at']),
      score: m['score'] == null ? null : _i(m['score']),
      studentName: p is Map ? _s(p['full_name']) : '',
      className: p is Map ? _s(p['class_name']) : '',
    );
  }
}

class StudentStats {
  final Profile profile;
  final int modulesDone, totalModules, bp, stars;
  final int? pre;
  final double? postAvg;
  final Map<String, double> moduleAccuracy;
  final Map<String, int> postBest;

  StudentStats(
    this.profile,
    this.modulesDone,
    this.totalModules,
    this.pre,
    this.postAvg,
    this.bp,
    this.stars,
    this.moduleAccuracy,
    this.postBest,
  );

  Profile get p => profile;
  int get doneN => modulesDone;

  double get progress => totalModules == 0 ? 0 : modulesDone / totalModules;

  String get status {
    if (modulesDone == 0 && pre == null && postAvg == null) return 'Not started';
    if (progress < 0.4 || (postAvg != null && postAvg! < 60)) return 'Needs guidance';
    return 'On track';
  }
}