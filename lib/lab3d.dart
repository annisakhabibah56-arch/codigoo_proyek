import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide Text;
import 'i18n.dart';
import 'theme.dart';
import 'widgets.dart';

// ═════════════ 3D Math & Geometry Engine ═════════════
class V3 {
  final double x, y, z;
  const V3(this.x, this.y, this.z);
  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double s) => V3(x * s, y * s, z * s);
  double dot(V3 o) => x * o.x + y * o.y + z * o.z;
  V3 cross(V3 o) => V3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get len => math.sqrt(x * x + y * y + z * z);
  V3 get unit {
    final l = len;
    return l == 0 ? this : V3(x / l, y / l, z / l);
  }
}

typedef Poly = List<V3>;

class Part {
  final String nameId, nameEn, infoId, infoEn;
  final Color color;
  final V3 explodeOffset;
  final List<Poly> faces;

  Part(
    this.nameId,
    this.infoId,
    this.color,
    this.faces, {
    this.explodeOffset = const V3(0, 0, 0),
    this.nameEn = '',
    this.infoEn = '',
  });

  String get name => isId || nameEn.isEmpty ? nameId : nameEn;
  String get info => isId || infoEn.isEmpty ? infoId : infoEn;
}

class Model3D {
  final String categoryId, categoryEn, titleId, titleEn, hintId, hintEn;
  final List<Part> parts;
  final List<List<V3>> dataPaths;

  Model3D(
    this.categoryId,
    this.titleId,
    this.hintId,
    this.parts, {
    this.dataPaths = const [],
    this.categoryEn = '',
    this.titleEn = '',
    this.hintEn = '',
  });

  String get category => isId || categoryEn.isEmpty ? categoryId : categoryEn;
  String get title => isId || titleEn.isEmpty ? titleId : titleEn;
  String get hint => isId || hintEn.isEmpty ? hintId : hintEn;
}

List<Poly> gBox(V3 c, V3 s) {
  final hx = s.x / 2, hy = s.y / 2, hz = s.z / 2;
  V3 p(double a, double b, double d) => V3(c.x + a * hx, c.y + b * hy, c.z + d * hz);
  return [
    [p(-1, -1, 1), p(1, -1, 1), p(1, 1, 1), p(-1, 1, 1)],
    [p(-1, -1, -1), p(-1, 1, -1), p(1, 1, -1), p(1, -1, -1)],
    [p(-1, 1, -1), p(-1, 1, 1), p(1, 1, 1), p(1, 1, -1)],
    [p(-1, -1, -1), p(1, -1, -1), p(1, -1, 1), p(-1, -1, 1)],
    [p(1, -1, -1), p(1, 1, -1), p(1, 1, 1), p(1, -1, 1)],
    [p(-1, -1, -1), p(-1, -1, 1), p(-1, 1, 1), p(-1, 1, -1)],
  ];
}

List<Poly> gSphere(V3 c, double r, [int lat = 8, int lon = 14]) {
  V3 pt(int i, int j) {
    final th = math.pi * i / lat, ph = 2 * math.pi * j / lon;
    return V3(
      c.x + r * math.sin(th) * math.cos(ph),
      c.y + r * math.cos(th),
      c.z + r * math.sin(th) * math.sin(ph),
    );
  }

  return [
    for (int i = 0; i < lat; i++)
      for (int j = 0; j < lon; j++) [pt(i, j), pt(i + 1, j), pt(i + 1, j + 1), pt(i, j + 1)],
  ];
}

List<V3> _basis(V3 dir) {
  final d = dir.unit;
  final up = d.y.abs() > 0.9 ? const V3(1, 0, 0) : const V3(0, 1, 0);
  final u = d.cross(up).unit;
  final w = d.cross(u).unit;
  return [u, w];
}

List<Poly> gTube(V3 a, V3 b, double r, [int seg = 12]) {
  final bs = _basis(b - a);
  V3 ring(V3 c, int i) {
    final t = 2 * math.pi * i / seg;
    return c + bs[0] * (r * math.cos(t)) + bs[1] * (r * math.sin(t));
  }

  return [
    for (int i = 0; i < seg; i++) [ring(a, i), ring(a, i + 1), ring(b, i + 1), ring(b, i)],
    [for (int i = 0; i < seg; i++) ring(a, i)],
    [for (int i = 0; i < seg; i++) ring(b, i)],
  ];
}

List<Poly> gCyl(V3 c, double r, double h, [int seg = 16]) =>
    gTube(c - const V3(0, 1, 0) * (h / 2), c + const V3(0, 1, 0) * (h / 2), r, seg);

// ═════════════ 4 Objek 3D Realistis RPL ═════════════
const _cChassis = Color(0xFF1E293B);
const _cSteel = Color(0xFF475569);
const _cCyan = Color(0xFF06B6D4);
const _cBlue = Color(0xFF3B82F6);
const _cGreen = Color(0xFF10B981);
const _cAmber = Color(0xFFF59E0B);
const _cRose = Color(0xFFF43F5E);
const _cPurple = Color(0xFF8B5CF6);
const _cBoard = Color(0xFF0284C7);

final List<Model3D> kModels = [
  // 1. RPL Developer Workstation Rig
  Model3D(
    'Hardware & Arsitektur PC',
    'Developer Workstation Rig',
    'Klik komponen (Monitor, GPU, Motherboard, Keyboard) atau aktifkan Exploded View untuk melihat isi PC.',
    [
      Part(
        'Monitor Ultrawide Lengkung & Penyangga',
        'Layar utama beresolusi tinggi dengan sudut pandang luas untuk menjalankan IDE, Emulator Mobile, dan Debugger secara bersamaan.',
        _cChassis,
        [
          ...gBox(const V3(-0.9, -1.7, -0.3), const V3(1.4, 0.12, 0.9)),
          ...gBox(const V3(-0.9, -0.8, -0.5), const V3(0.25, 1.8, 0.2)),
          ...gBox(const V3(-0.9, 0.3, -0.25), const V3(2.2, 1.45, 0.14)),
          ...gBox(const V3(-2.35, 0.3, -0.05), const V3(0.85, 1.45, 0.14)),
          ...gBox(const V3(0.55, 0.3, -0.05), const V3(0.85, 1.45, 0.14)),
        ],
        explodeOffset: const V3(-0.5, 0.4, -0.5),
        nameEn: 'Curved Ultrawide Monitor & Stand',
        infoEn: 'High-resolution wide display for running IDEs, mobile emulators, and debuggers side by side.',
      ),
      Part(
        'Tampilan Kode IDE Langsung',
        'Tampilan antarmuka kode sumber (Syntax Highlighting) yang sedang dikompilasi oleh compiler Dart/Flutter.',
        _cCyan,
        [
          ...gBox(const V3(-0.9, 0.3, -0.16), const V3(2.05, 1.28, 0.04)),
          ...gBox(const V3(-1.3, 0.65, -0.12), const V3(1.0, 0.1, 0.03)),
          ...gBox(const V3(-1.1, 0.35, -0.12), const V3(1.3, 0.1, 0.03)),
          ...gBox(const V3(-1.2, 0.05, -0.12), const V3(0.9, 0.1, 0.03)),
        ],
        explodeOffset: const V3(-0.5, 0.4, -0.2),
        nameEn: 'Live IDE Code Display',
        infoEn: 'Source code editor interface with syntax highlighting actively compiled by Dart/Flutter.',
      ),
      Part(
        'Casing PC Tower & Motherboard',
        'Sasis utama komputer workstation yang menampung Motherboard, slot RAM DDR5, dan jalur sirkuit daya.',
        _cSteel,
        [
          ...gBox(const V3(2.1, -1.7, 0.0), const V3(1.3, 0.15, 2.2)),
          ...gBox(const V3(2.1, 1.3, 0.0), const V3(1.3, 0.15, 2.2)),
          ...gBox(const V3(2.1, -0.2, -1.05), const V3(1.3, 2.9, 0.15)),
          ...gBox(const V3(2.68, -0.2, 0.0), const V3(0.12, 2.9, 2.1)),
          ...gBox(const V3(2.55, 0.1, -0.1), const V3(0.08, 2.1, 1.5)),
          ...gBox(const V3(2.42, 0.5, 0.35), const V3(0.18, 0.85, 0.08)),
          ...gBox(const V3(2.42, 0.5, 0.52), const V3(0.18, 0.85, 0.08)),
        ],
        explodeOffset: const V3(0.8, 0.0, 0.0),
        nameEn: 'PC Tower Case & Motherboard',
        infoEn: 'Main workstation chassis housing the Motherboard, DDR5 RAM slots, and power delivery buses.',
      ),
      Part(
        'GPU Dedicated & Kipas Pendingin RGB',
        'Kartu grafis akselerator rendering 3D/AI beserta 3 kipas pendingin RGB depan untuk menjaga suhu prosesor tetap stabil.',
        _cPurple,
        [
          ...gBox(const V3(2.15, -0.45, 0.1), const V3(0.75, 0.25, 1.55)),
          ...gTube(const V3(2.1, 0.75, 1.02), const V3(2.1, 0.75, 1.12), 0.38),
          ...gTube(const V3(2.1, -0.15, 1.02), const V3(2.1, -0.15, 1.12), 0.38),
          ...gTube(const V3(2.1, -1.05, 1.02), const V3(2.1, -1.05, 1.12), 0.38),
        ],
        explodeOffset: const V3(0.3, -0.2, 0.6),
        nameEn: 'Dedicated GPU & RGB Cooling Fans',
        infoEn: 'Graphics processing unit for 3D/AI acceleration paired with 3 front intake RGB cooling fans for thermal stability.',
      ),
      Part(
        'Keyboard Mekanikal & Mouse Nirkabel',
        'Perangkat input taktil dengan switch mekanikal untuk pengetikan kode cepat dan navigasi presisi.',
        _cAmber,
        [
          ...gBox(const V3(-0.9, -1.62, 0.95), const V3(2.1, 0.14, 0.75)),
          ...gBox(const V3(-0.9, -1.52, 0.95), const V3(1.9, 0.08, 0.58)),
          ...gBox(const V3(0.65, -1.62, 0.95), const V3(0.35, 0.16, 0.55)),
        ],
        explodeOffset: const V3(-0.3, -0.4, 0.7),
        nameEn: 'Mechanical Keyboard & Wireless Mouse',
        infoEn: 'Tactile mechanical switch keyboard and precision wireless mouse for fast software development.',
      ),
    ],
    dataPaths: [
      [const V3(-0.9, -1.5, 0.95), const V3(2.1, -1.5, 0.95), const V3(2.1, -0.45, 0.1)],
      [const V3(2.1, -0.45, 0.1), const V3(-0.9, 0.3, -0.16)],
    ],
    categoryEn: 'PC Hardware & Architecture',
    titleEn: 'Developer Workstation Rig',
    hintEn: 'Click any component (Monitor, GPU, Motherboard, Keyboard) or toggle Exploded View to inspect inside.',
  ),
  // 2. Enterprise Data Center Server Rack
  Model3D(
    'Infrastruktur Cloud & Server',
    'Rak Server Data Center Enterprise',
    'Eksplorasi rak server industri: Top-of-Rack Switch, 4x Blade Server Nodes, dan Unit Catu Daya UPS.',
    [
      Part(
        'Rangka Server 42U Tugas Berat',
        'Rangka baja berstandar industri untuk menopang beban perangkat keras jaringan dan server secara vertikal dengan sirkulasi udara optimal.',
        _cChassis,
        [
          ...gBox(const V3(-1.3, 0, -1.1), const V3(0.18, 4.2, 0.18)),
          ...gBox(const V3(1.3, 0, -1.1), const V3(0.18, 4.2, 0.18)),
          ...gBox(const V3(-1.3, 0, 1.1), const V3(0.18, 4.2, 0.18)),
          ...gBox(const V3(1.3, 0, 1.1), const V3(0.18, 4.2, 0.18)),
          ...gBox(const V3(0, 2.1, 0), const V3(2.8, 0.18, 2.4)),
          ...gBox(const V3(0, -2.1, 0), const V3(2.8, 0.18, 2.4)),
        ],
        explodeOffset: const V3(0, 0, -0.4),
        nameEn: 'Heavy-Duty 42U Server Frame',
        infoEn: 'Industrial-grade steel frame supporting vertical server hardware with optimized airflow.',
      ),
      Part(
        'Switch Inti Top-of-Rack (10Gbps)',
        'Switch jaringan berkecepatan tinggi yang menghubungkan seluruh blade server ke jaringan internet utama dan load balancer.',
        _cBlue,
        [
          ...gBox(const V3(0, 1.55, 0), const V3(2.4, 0.42, 1.9)),
          ...gBox(const V3(-0.5, 1.55, 0.98), const V3(1.1, 0.18, 0.06)),
          ...gBox(const V3(0.65, 1.55, 0.98), const V3(0.8, 0.18, 0.06)),
        ],
        explodeOffset: const V3(0, 0.5, 0.5),
        nameEn: 'Top-of-Rack Core Switch (10Gbps)',
        infoEn: 'High-speed network switch linking all blade servers to the backbone network and load balancer.',
      ),
      Part(
        'Klaster Blade Komputasi & Database',
        'Unit server pemroses utama (Web Server & Database SQL) yang dilengkapi array penyimpanan NVMe RAID.',
        _cGreen,
        [
          ...gBox(const V3(0, 0.75, 0), const V3(2.4, 0.55, 1.95)),
          ...gBox(const V3(0, 0.0, 0), const V3(2.4, 0.55, 1.95)),
          ...gBox(const V3(0, -0.75, 0), const V3(2.4, 0.55, 1.95)),
          ...gBox(const V3(-0.9, 0.75, 1.0), const V3(0.25, 0.12, 0.05)),
          ...gBox(const V3(-0.9, 0.0, 1.0), const V3(0.25, 0.12, 0.05)),
          ...gBox(const V3(-0.9, -0.75, 1.0), const V3(0.25, 0.12, 0.05)),
        ],
        explodeOffset: const V3(0, 0, 0.8),
        nameEn: 'Compute & Database Blade Cluster',
        infoEn: 'Primary Web & SQL Database processing nodes equipped with NVMe RAID storage arrays.',
      ),
      Part(
        'UPS Redundan & Distribusi Daya',
        'Sistem cadangan daya listrik tanpa henti (Uninterruptible Power Supply) untuk menjaga server tetap menyala saat listrik padam.',
        _cAmber,
        [
          ...gBox(const V3(0, -1.55, 0), const V3(2.4, 0.65, 2.0)),
          ...gBox(const V3(0.7, -1.55, 1.02), const V3(0.55, 0.32, 0.06)),
        ],
        explodeOffset: const V3(0, -0.5, 0.5),
        nameEn: 'Redundant UPS & Power Distribution',
        infoEn: 'Uninterruptible Power Supply unit keeping critical servers online during power outages.',
      ),
    ],
    dataPaths: [
      [const V3(0, 1.55, 1.05), const V3(0, 0.75, 1.05), const V3(0, 0.0, 1.05), const V3(0, -0.75, 1.05)],
    ],
    categoryEn: 'Cloud & Server Infrastructure',
    titleEn: 'Enterprise Data Center Server Rack',
    hintEn: 'Explore an industrial server rack: Top-of-Rack Switch, 4x Blade Server Nodes, and Redundant UPS.',
  ),
  // 3. IoT Microcontroller & Robotic Arm Unit
  Model3D(
    'IoT & Sistem Tertanam',
    'Mikrokontroler IoT & Lengan Robotik',
    'Simulasi perangkat keras IoT: Papan Mikrokontroler ESP32/ARM, Modul Sensor, dan Lengan Robotik 3-Axis.',
    [
      Part(
        'Papan Pengembangan IoT (PCB)',
        'Papan sirkuit utama mikrokontroler dual-core Wi-Fi/Bluetooth yang mengeksekusi kode C++/MicroPython untuk mengontrol aktuator.',
        _cBoard,
        [
          ...gBox(const V3(-1.1, -1.4, 0.2), const V3(2.2, 0.14, 1.6)),
          ...gBox(const V3(-1.1, -1.28, -0.45), const V3(1.8, 0.14, 0.14)),
          ...gBox(const V3(-1.1, -1.28, 0.85), const V3(1.8, 0.14, 0.14)),
        ],
        explodeOffset: const V3(-0.6, -0.3, 0.3),
        nameEn: 'IoT Development Board (PCB)',
        infoEn: 'Dual-core Wi-Fi/Bluetooth microcontroller PCB running C++/MicroPython to control actuators.',
      ),
      Part(
        'Prosesor ARM Cortex & Modul Wi-Fi',
        'Chip otak utama yang memproses sinyal input sensor dan mengirimkan telemetri data ke Cloud Server melalui protokol MQTT.',
        _cChassis,
        [
          ...gBox(const V3(-1.1, -1.25, 0.2), const V3(0.75, 0.16, 0.75)),
          ...gBox(const V3(-2.15, -1.28, 0.2), const V3(0.28, 0.16, 0.35)),
        ],
        explodeOffset: const V3(-0.6, 0.4, 0.3),
        nameEn: 'ARM Cortex Processor & Wi-Fi Module',
        infoEn: 'Main processing chip reading sensor signals and publishing MQTT telemetry to the cloud.',
      ),
      Part(
        'Basis Robotik & Motor Servo',
        'Motor servo torsi tinggi sebagai poros rotasi utama lengan robot yang dikendalikan sinyal PWM (Pulse Width Modulation).',
        _cAmber,
        [
          ...gCyl(const V3(1.2, -1.2, 0.0), 0.75, 0.55),
          ...gCyl(const V3(1.2, -0.75, 0.0), 0.45, 0.4),
        ],
        explodeOffset: const V3(0.4, -0.3, 0),
        nameEn: 'Robotic Base & Servo Motor',
        infoEn: 'High-torque servo motor base driven by PWM signals for rotational precision.',
      ),
      Part(
        'Lengan Artikulasi & Capit Presisi',
        'Lengan mekanik artikulasi dengan capit penjepit otomatis untuk simulasi otomasi industri berbasis pemrograman IoT.',
        _cRose,
        [
          ...gTube(const V3(1.2, -0.55, 0.0), const V3(0.5, 0.85, 0.0), 0.2),
          ...gSphere(const V3(0.5, 0.85, 0.0), 0.28),
          ...gTube(const V3(0.5, 0.85, 0.0), const V3(-0.6, 1.35, 0.0), 0.16),
          ...gBox(const V3(-0.85, 1.35, 0.0), const V3(0.3, 0.45, 0.45)),
          ...gBox(const V3(-1.25, 1.52, 0.0), const V3(0.5, 0.1, 0.14)),
          ...gBox(const V3(-1.25, 1.18, 0.0), const V3(0.5, 0.1, 0.14)),
        ],
        explodeOffset: const V3(0.6, 0.5, 0),
        nameEn: 'Articulated Arm & Precision Gripper',
        infoEn: 'Articulated mechanical arm with automated gripper for IoT industrial automation.',
      ),
    ],
    dataPaths: [
      [const V3(-1.1, -1.25, 0.2), const V3(1.2, -1.2, 0.0), const V3(0.5, 0.85, 0.0), const V3(-0.85, 1.35, 0.0)],
    ],
    categoryEn: 'IoT & Embedded Systems',
    titleEn: 'IoT Microcontroller & Robotic Arm',
    hintEn: 'Simulate IoT hardware: ESP32/ARM Microcontroller Board, Sensor Module, and 3-Axis Robotic Arm.',
  ),
  // 4. Enterprise Network Topology & Firewall Router
  Model3D(
    'Jaringan & Keamanan Siber',
    'Jaringan Enterprise & Inti Firewall',
    'Visualisasi lalu lintas paket data dari Client Nodes melewati Hardware Firewall menuju Core Router.',
    [
      Part(
        'Core Router Enterprise & 4x Antena',
        'Perangkat penghubung antar jaringan yang mengatur tabel routing IP, VLAN, dan distribusi bandwidth internet.',
        _cBlue,
        [
          ...gBox(const V3(0, 0.9, -0.8), const V3(2.2, 0.38, 1.3)),
          ...gTube(const V3(-0.85, 1.1, -1.3), const V3(-0.95, 2.3, -1.4), 0.07),
          ...gTube(const V3(-0.3, 1.1, -1.3), const V3(-0.3, 2.3, -1.4), 0.07),
          ...gTube(const V3(0.3, 1.1, -1.3), const V3(0.3, 2.3, -1.4), 0.07),
          ...gTube(const V3(0.85, 1.1, -1.3), const V3(0.95, 2.3, -1.4), 0.07),
        ],
        explodeOffset: const V3(0, 0.5, -0.5),
        nameEn: 'Core Enterprise Router & 4x Antennas',
        infoEn: 'Core network router managing IP routing tables, VLANs, and internet bandwidth allocation.',
      ),
      Part(
        'Hardware Firewall Generasi Baru',
        'Sistem inspeksi paket mendalam (Deep Packet Inspection) yang menyaring ancaman malware, SQL Injection, dan serangan DDoS.',
        _cRose,
        [
          ...gBox(const V3(0, -0.2, 0.2), const V3(1.8, 0.45, 1.0)),
          ...gBox(const V3(0, -0.2, 0.73), const V3(0.6, 0.28, 0.06)),
        ],
        explodeOffset: const V3(0, 0.1, 0.2),
        nameEn: 'Next-Gen Hardware Firewall',
        infoEn: 'Deep Packet Inspection appliance filtering malware, SQL Injection, and DDoS traffic.',
      ),
      Part(
        'Node Workstation Klien (3x Terminal)',
        'Komputer pengguna akhir (Developer, Admin, dan Tamu) yang terhubung ke jaringan lokal melalui enkripsi WPA3/TLS.',
        _cGreen,
        [
          ...gBox(const V3(-2.1, -1.3, 1.3), const V3(0.9, 0.65, 0.55)),
          ...gBox(const V3(0.0, -1.3, 1.6), const V3(0.9, 0.65, 0.55)),
          ...gBox(const V3(2.1, -1.3, 1.3), const V3(0.9, 0.65, 0.55)),
          ...gTube(const V3(-2.1, -1.3, 1.3), const V3(0, -0.2, 0.2), 0.05),
          ...gTube(const V3(0.0, -1.3, 1.6), const V3(0, -0.2, 0.2), 0.05),
          ...gTube(const V3(2.1, -1.3, 1.3), const V3(0, -0.2, 0.2), 0.05),
          ...gTube(const V3(0, -0.2, 0.2), const V3(0, 0.9, -0.8), 0.07),
        ],
        explodeOffset: const V3(0, -0.4, 0.6),
        nameEn: 'Client Workstation Nodes (3x Terminals)',
        infoEn: 'End-user terminals (Developer, Admin, Guest) connected securely over WPA3/TLS.',
      ),
    ],
    dataPaths: [
      [const V3(-2.1, -1.3, 1.3), const V3(0, -0.2, 0.2), const V3(0, 0.9, -0.8)],
      [const V3(0.0, -1.3, 1.6), const V3(0, -0.2, 0.2), const V3(0, 0.9, -0.8)],
      [const V3(2.1, -1.3, 1.3), const V3(0, -0.2, 0.2), const V3(0, 0.9, -0.8)],
    ],
    categoryEn: 'Networking & Cybersecurity',
    titleEn: 'Enterprise Network & Firewall Core',
    hintEn: 'Visualize live data packets flowing from Client Nodes through a Hardware Firewall to the Core Router.',
  ),
];

// ═════════════ 3D Canvas Renderer ═════════════
class _Item {
  final Path path;
  final int part;
  final double depth;
  final Color color;
  _Item(this.path, this.part, this.depth, this.color);
}

class _Scene {
  List<_Item> items = [];
  int? pick(Offset p) {
    for (int i = items.length - 1; i >= 0; i--) {
      if (items[i].path.contains(p)) return items[i].part;
    }
    return null;
  }
}

Color _shade(Color c, double f) => Color.fromARGB(
      255,
      (c.r * 255 * f).clamp(0, 255).round(),
      (c.g * 255 * f).clamp(0, 255).round(),
      (c.b * 255 * f).clamp(0, 255).round(),
    );

class _ScenePainter extends CustomPainter {
  final Model3D model;
  final double yaw, pitch, zoom, animT, explodeFactor;
  final int? selected;
  final _Scene scene;

  _ScenePainter(
    this.model,
    this.yaw,
    this.pitch,
    this.zoom,
    this.animT,
    this.explodeFactor,
    this.selected,
    this.scene,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final cy = math.cos(yaw), sy = math.sin(yaw), cp = math.cos(pitch), sp = math.sin(pitch);
    V3 rot(V3 v) {
      final x1 = v.x * cy + v.z * sy;
      final z1 = -v.x * sy + v.z * cy;
      return V3(x1, v.y * cp - z1 * sp, v.y * sp + z1 * cp);
    }

    const camD = 14.5;
    final k = size.shortestSide / 12.0 * zoom;
    final cx = size.width / 2, cyc = size.height / 2 + 12;
    Offset proj(V3 r) {
      final f = camD / (camD - r.z).clamp(1.0, 100.0);
      return Offset(cx + r.x * k * f, cyc - r.y * k * f);
    }

    // 1. Lantai Blueprint Grid 3D
    final gridPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    final neonGridPaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.22)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    for (int i = -6; i <= 6; i++) {
      final p1 = proj(rot(V3(i * 0.85, -2.15, -5.1)));
      final p2 = proj(rot(V3(i * 0.85, -2.15, 5.1)));
      canvas.drawLine(p1, p2, i % 2 == 0 ? neonGridPaint : gridPaint);
      final p3 = proj(rot(V3(-5.1, -2.15, i * 0.85)));
      final p4 = proj(rot(V3(5.1, -2.15, i * 0.85)));
      canvas.drawLine(p3, p4, i % 2 == 0 ? neonGridPaint : gridPaint);
    }

    // 2. Proyeksi Komponen 3D
    final light = const V3(0.45, 0.75, 0.55).unit;
    final items = <_Item>[];
    for (int pi = 0; pi < model.parts.length; pi++) {
      final part = model.parts[pi];
      final isSel = pi == selected;
      final base = isSel ? Color.lerp(part.color, Colors.white, 0.45)! : part.color;
      final offset = part.explodeOffset * explodeFactor;
      for (final face in part.faces) {
        final rv = [for (final v in face) rot(v + offset)];
        final n = (rv[1] - rv[0]).cross(rv[2] - rv[0]).unit;
        final shade = 0.52 + 0.48 * n.dot(light).abs();
        var depth = 0.0;
        for (final v in rv) {
          depth += v.z;
        }
        depth /= rv.length;
        final pts = [for (final v in rv) proj(v)];
        final path = Path()..moveTo(pts[0].dx, pts[0].dy);
        for (int i = 1; i < pts.length; i++) {
          path.lineTo(pts[i].dx, pts[i].dy);
        }
        path.close();
        items.add(_Item(path, pi, depth, _shade(base, shade)));
      }
    }
    items.sort((a, b) => a.depth.compareTo(b.depth));
    scene.items = items;

    // 3. Render Poligon & Edge Highlight
    for (final it in items) {
      final isSelPart = it.part == selected;
      canvas.drawPath(it.path, Paint()..color = it.color);
      final edgePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelPart ? 2.0 : 0.9
        ..color = isSelPart
            ? const Color(0xFF00F0FF)
            : Colors.black.withValues(alpha: 0.32);
      canvas.drawPath(it.path, edgePaint);
    }

    // 4. Animasi Paket Data Bergerak
    if (explodeFactor < 0.2 && model.dataPaths.isNotEmpty) {
      final pulseGlow = Paint()
        ..color = const Color(0xFF00F0FF).withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      final pulseCore = Paint()..color = Colors.white;
      for (int pIdx = 0; pIdx < model.dataPaths.length; pIdx++) {
        final waypoints = model.dataPaths[pIdx];
        if (waypoints.length < 2) continue;
        final totalSegs = waypoints.length - 1;
        final progress = ((animT * 2.0) + pIdx * 0.33) % 1.0;
        final scaled = progress * totalSegs;
        final segIdx = scaled.floor().clamp(0, totalSegs - 1);
        final localT = scaled - segIdx;
        final pos3D = waypoints[segIdx] + (waypoints[segIdx + 1] - waypoints[segIdx]) * localT;
        final pos2D = proj(rot(pos3D));
        canvas.drawCircle(pos2D, 7.0, pulseGlow);
        canvas.drawCircle(pos2D, 3.2, pulseCore);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => true;
}

// ═════════════ Main Interactive Lab 3D Page ═════════════
class Lab3DPage extends StatefulWidget {
  const Lab3DPage({super.key});
  @override
  State<Lab3DPage> createState() => _Lab3DPageState();
}

class _Lab3DPageState extends State<Lab3DPage> with SingleTickerProviderStateMixin {
  int mi = 0;
  double yaw = 0.55, pitch = 0.32, zoom = 1.0, _z0 = 1.0;
  int? sel;
  bool autoRotate = true;
  bool exploded = false;
  final _scene = _Scene();
  late AnimationController _anim;

  Model3D get model => kModels[mi];

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
        yaw = 0.55;
        pitch = 0.32;
        zoom = 1.0;
        sel = null;
        exploded = false;
      });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (context, _, __) {
        final part = sel == null ? null : model.parts[sel!];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageTitle(
            tr('RPL Interactive 3D Hardware & Network Lab'),
            subtitle: tr(
              'Simulasi interaktif perangkat keras PC, Rack Server, IoT Robotics, dan Topologi Jaringan. Putar, zoom, bongkar komponen (Exploded View), dan klik bagian objek.',
            ),
          ),
          // Tab Pilihan Model 3D
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < kModels.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(kModels[i].title),
                      selected: i == mi,
                      selectedColor: kBlue,
                      labelStyle: TextStyle(
                        color: i == mi ? Colors.white : null,
                        fontWeight: FontWeight.w800,
                      ),
                      onSelected: (_) => setState(() {
                        mi = i;
                        yaw = 0.55;
                        pitch = 0.32;
                        zoom = 1.0;
                        sel = null;
                        exploded = false;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Viewport Utama 3D
          AnimatedBuilder(
            animation: _anim,
            builder: (context, child) {
              final currentYaw = autoRotate ? yaw + (_anim.value * math.pi * 2) : yaw;
              return Container(
                height: 460,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0F172A), Color(0xFF090D16)],
                  ),
                  border: Border.all(color: const Color(0xFF1E293B), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: kBlue.withValues(alpha: 0.14),
                      blurRadius: 24,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(children: [
                    // Canvas 3D
                    Positioned.fill(
                      child: Listener(
                        onPointerSignal: (e) {
                          if (e is PointerScrollEvent) {
                            setState(() => zoom = (zoom - e.scrollDelta.dy * 0.0015).clamp(0.5, 3.0));
                          }
                        },
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onScaleStart: (_) {
                            _z0 = zoom;
                            if (autoRotate) setState(() => autoRotate = false);
                          },
                          onScaleUpdate: (d) => setState(() {
                            if (d.pointerCount >= 2) {
                              zoom = (_z0 * d.scale).clamp(0.5, 3.0);
                            } else {
                              yaw += d.focalPointDelta.dx * 0.01;
                              pitch = (pitch + d.focalPointDelta.dy * 0.01).clamp(-1.35, 1.35);
                            }
                          }),
                          onTapUp: (d) => setState(() => sel = _scene.pick(d.localPosition)),
                          child: CustomPaint(
                            painter: _ScenePainter(
                              model,
                              currentYaw,
                              pitch,
                              zoom,
                              _anim.value,
                              exploded ? 1.0 : 0.0,
                              sel,
                              _scene,
                            ),
                            size: Size.infinite,
                          ),
                        ),
                      ),
                    ),
                    // Badge Kategori & Hint Atas
                    Positioned(
                      left: 16,
                      top: 14,
                      right: 16,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: kBlue,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              model.category,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.white12),
                              ),
                              child: Text(
                                model.hint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.w600, fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Kontrol Interaktif Kiri Bawah
                    Positioned(
                      left: 14,
                      bottom: 12,
                      child: Row(
                        children: [
                          FilterChip(
                            selected: exploded,
                            selectedColor: kOrange,
                            backgroundColor: Colors.white.withValues(alpha: 0.12),
                            label: Text(
                              exploded ? 'Satukan Komponen' : 'Bongkar (Exploded)',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                            avatar: Icon(
                              exploded ? Icons.compress_rounded : Icons.open_in_full_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            onSelected: (v) => setState(() => exploded = v),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            selected: autoRotate,
                            selectedColor: kGreen,
                            backgroundColor: Colors.white.withValues(alpha: 0.12),
                            label: Text(
                              isId
                                  ? (autoRotate ? 'Putar Otomatis: ON' : 'Putar Otomatis: OFF')
                                  : (autoRotate ? 'Auto-Rotate: ON' : 'Auto-Rotate: OFF'),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                            avatar: Icon(
                              autoRotate ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            onSelected: (v) => setState(() => autoRotate = v),
                          ),
                        ],
                      ),
                    ),
                    // Tombol Zoom & Reset Kanan Bawah
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Row(children: [
                        _btn(Icons.remove_rounded, () => setState(() => zoom = (zoom - 0.2).clamp(0.5, 3.0))),
                        _btn(Icons.add_rounded, () => setState(() => zoom = (zoom + 0.2).clamp(0.5, 3.0))),
                        _btn(Icons.restart_alt_rounded, _reset),
                      ]),
                    ),
                  ]),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          // Kartu Detail Komponen Terpilih
          CCard(
            child: part == null
                ? Row(children: [
                    const Icon(Icons.touch_app_rounded, color: kBlue, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Klik salah satu komponen objek 3D di atas (atau pilih chip komponen di bawah) untuk melihat spesifikasi & fungsi teknisnya.',
                        style: TextStyle(color: muted(context), fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                  ])
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: part.color,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: part.color.withValues(alpha: 0.6), blurRadius: 8),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          part.name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text(
                      part.info,
                      style: const TextStyle(height: 1.6, fontSize: 15),
                    ),
                  ]),
          ),
          const SizedBox(height: 12),
          // Daftar Chip Komponen
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (int i = 0; i < model.parts.length; i++)
              ActionChip(
                avatar: CircleAvatar(backgroundColor: model.parts[i].color, radius: 6),
                label: Text(
                  model.parts[i].name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: sel == i ? kBlue : null,
                  ),
                ),
                backgroundColor: sel == i ? kBlue.withValues(alpha: 0.18) : null,
                side: BorderSide(color: sel == i ? kBlue : Colors.transparent),
                onPressed: () => setState(() => sel = i),
              ),
          ]),
        ]);
      },
    );
  }

  Widget _btn(IconData i, VoidCallback f) => Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Material(
          color: Colors.white.withValues(alpha: 0.12),
          shape: const CircleBorder(),
          child: IconButton(
            icon: Icon(i, color: Colors.white, size: 20),
            onPressed: f,
          ),
        ),
      );
}