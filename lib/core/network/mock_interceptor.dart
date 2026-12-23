import 'package:dio/dio.dart';
import '../constants/api_constants.dart';

/// Demo mode: every request is answered locally with fake data, so the app
/// runs without a backend (useful for screenshots).
///
/// Enabled by default. To hit the real API again, run with
/// `--dart-define=USE_MOCKS=false`.
const bool kUseMocks = bool.fromEnvironment('USE_MOCKS', defaultValue: true);

class MockInterceptor extends Interceptor {
  final _db = _MockDb();

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Small delay so loading states look natural.
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final path = Uri.parse(options.path).path;
    final method = options.method.toUpperCase();
    final body = options.data is Map<String, dynamic>
        ? options.data as Map<String, dynamic>
        : <String, dynamic>{};

    final data = _db.handle(method, path, body, options.queryParameters);
    handler.resolve(
      Response(requestOptions: options, statusCode: 200, data: data),
    );
  }
}

class _MockDb {
  int _seq = 100;
  String _id(String prefix) => '$prefix-${_seq++}';

  Map<String, dynamic> _ok(Object? data) => {'success': true, 'data': data};

  String _daysAgo(int d, {int hour = 9}) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour)
        .subtract(Duration(days: d))
        .toIso8601String();
  }

  String _dateOnly(int daysAgo) => _daysAgo(daysAgo).substring(0, 10);

  // ── Users ──────────────────────────────────────────────────────────────────
  late Map<String, dynamic> user = {
    'id': 'u-1',
    'email': 'alejandro@healup.app',
    'fullName': 'Alejandro Ruiz',
    'role': 'patient',
    'isActive': true,
    'profile': {
      'avatarUrl': 'https://i.pravatar.cc/300?img=11',
      'dateOfBirth': '1996-05-14',
      'gender': 'male',
      'heightCm': 178,
      'weightKg': 74,
      'medicalNotes': 'Sin alergias conocidas.',
    },
  };

  // ── Body parts ─────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> bodyParts = [
    {'id': 'bp-head', 'name': 'Cabeza', 'slug': 'head', 'region': 'upper'},
    {'id': 'bp-neck', 'name': 'Cuello', 'slug': 'neck', 'region': 'upper'},
    {'id': 'bp-lsh', 'name': 'Hombro Izquierdo', 'slug': 'left-shoulder', 'region': 'upper'},
    {'id': 'bp-rsh', 'name': 'Hombro Derecho', 'slug': 'right-shoulder', 'region': 'upper'},
    {'id': 'bp-lel', 'name': 'Codo Izquierdo', 'slug': 'left-elbow', 'region': 'upper'},
    {'id': 'bp-rel', 'name': 'Codo Derecho', 'slug': 'right-elbow', 'region': 'upper'},
    {'id': 'bp-lwr', 'name': 'Muñeca Izquierda', 'slug': 'left-wrist', 'region': 'upper'},
    {'id': 'bp-rwr', 'name': 'Muñeca Derecha', 'slug': 'right-wrist', 'region': 'upper'},
    {'id': 'bp-ub', 'name': 'Espalda Alta', 'slug': 'upper-back', 'region': 'core'},
    {'id': 'bp-lb', 'name': 'Espalda Baja', 'slug': 'lower-back', 'region': 'core'},
    {'id': 'bp-lhip', 'name': 'Cadera Izquierda', 'slug': 'left-hip', 'region': 'lower'},
    {'id': 'bp-rhip', 'name': 'Cadera Derecha', 'slug': 'right-hip', 'region': 'lower'},
    {'id': 'bp-lkn', 'name': 'Rodilla Izquierda', 'slug': 'left-knee', 'region': 'lower'},
    {'id': 'bp-rkn', 'name': 'Rodilla Derecha', 'slug': 'right-knee', 'region': 'lower'},
    {'id': 'bp-lan', 'name': 'Tobillo Izquierdo', 'slug': 'left-ankle', 'region': 'lower'},
    {'id': 'bp-ran', 'name': 'Tobillo Derecho', 'slug': 'right-ankle', 'region': 'lower'},
  ];

  Map<String, dynamic>? _bodyPart(String? id) {
    for (final bp in bodyParts) {
      if (bp['id'] == id) return bp;
    }
    return null;
  }

  // ── Exercises ──────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> categories = [
    {'id': 'cat-str', 'name': 'Fortalecimiento', 'description': 'Gana fuerza progresivamente'},
    {'id': 'cat-mob', 'name': 'Movilidad', 'description': 'Recupera el rango de movimiento'},
    {'id': 'cat-flex', 'name': 'Flexibilidad', 'description': 'Estiramientos suaves'},
    {'id': 'cat-card', 'name': 'Cardio Suave', 'description': 'Activación cardiovascular'},
    {'id': 'cat-rec', 'name': 'Recuperación', 'description': 'Frío, calor y descanso activo'},
  ];

  late final List<Map<String, dynamic>> exercises = [
    _ex('ex-1', 'Extensiones de Rodilla', 'Fortalecimiento', 'cat-str', 'beginner', 3, 12, 300,
        ['left-knee', 'right-knee'],
        'Siéntate en el borde de una silla y extiende lentamente la pierna hasta quedar paralela al suelo.',
        '1. Siéntate en una silla firme.\n2. Extiende la rodilla lentamente.\n3. Mantén 2 segundos.\n4. Baja con control en 3 segundos.',
        'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=800'),
    _ex('ex-2', 'Estiramiento de Cuádriceps', 'Flexibilidad', 'cat-flex', 'beginner', 2, 3, 120,
        ['left-knee', 'right-knee'],
        'De pie, lleva el talón hacia los glúteos y sostén el tobillo con la mano.',
        '1. Apóyate en una pared.\n2. Dobla la rodilla llevando el talón atrás.\n3. Sostén 30 segundos.\n4. Suelta lentamente.',
        'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=800'),
    _ex('ex-3', 'Caminata Terapéutica', 'Cardio Suave', 'cat-card', 'beginner', 1, 1, 900,
        ['left-knee', 'left-ankle', 'right-ankle'],
        'Caminata a paso moderado para mejorar la circulación y la movilidad articular.',
        '1. Usa calzado cómodo.\n2. Empieza con 5 min muy lentos.\n3. Aumenta el ritmo gradualmente.\n4. Termina con 5 min suaves.',
        'https://images.unsplash.com/photo-1476480862126-209bfaa8edc8?w=800'),
    _ex('ex-4', 'Elevaciones de Talón', 'Fortalecimiento', 'cat-str', 'intermediate', 3, 15, 240,
        ['left-ankle', 'right-ankle'],
        'Fortalece el complejo gemelo-sóleo y mejora la estabilidad del tobillo.',
        '1. Pies al ancho de caderas.\n2. Sube sobre las puntas.\n3. Mantén 1 segundo.\n4. Baja en 3 segundos.',
        'https://images.unsplash.com/photo-1599058917212-d750089bc07e?w=800'),
    _ex('ex-5', 'Crioterapia Local', 'Recuperación', 'cat-rec', 'beginner', 1, 1, 1200,
        ['left-knee', 'right-shoulder'],
        'Aplica frío para reducir la inflamación y aliviar el dolor.',
        '1. Envuelve el hielo en una toalla.\n2. Aplica sobre la zona.\n3. Máximo 20 minutos.\n4. Descansa 40 minutos.',
        null),
    _ex('ex-6', 'Péndulo de Codman', 'Movilidad', 'cat-mob', 'beginner', 2, 10, 180,
        ['right-shoulder', 'left-shoulder'],
        'Movimientos pendulares para mantener la movilidad del hombro sin cargar el manguito rotador.',
        '1. Inclina el torso hacia delante.\n2. Deja el brazo colgar libre.\n3. Haz círculos pequeños.\n4. Cambia de sentido.',
        'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800'),
    _ex('ex-7', 'Rotación Externa con Banda', 'Fortalecimiento', 'cat-str', 'intermediate', 3, 12, 360,
        ['right-shoulder', 'left-shoulder'],
        'Fortalece el manguito rotador con una banda elástica de baja resistencia.',
        '1. Codo pegado al cuerpo a 90°.\n2. Rota el antebrazo hacia fuera.\n3. Vuelve con control.\n4. Completa las series.',
        'https://images.unsplash.com/photo-1598289431512-b97b0917affc?w=800'),
    _ex('ex-8', 'Puente de Glúteo', 'Fortalecimiento', 'cat-str', 'intermediate', 3, 12, 300,
        ['lower-back', 'left-hip', 'right-hip'],
        'Activa glúteos y estabiliza la zona lumbar.',
        '1. Túmbate boca arriba con rodillas flexionadas.\n2. Eleva la cadera.\n3. Mantén 2 segundos.\n4. Baja vértebra a vértebra.',
        'https://images.unsplash.com/photo-1574680096145-d05b474e2155?w=800'),
    _ex('ex-9', 'Gato-Camello', 'Movilidad', 'cat-mob', 'beginner', 2, 10, 180,
        ['lower-back', 'upper-back'],
        'Movilización suave de la columna en cuadrupedia.',
        '1. Colócate a cuatro patas.\n2. Arquea la espalda hacia arriba.\n3. Luego hacia abajo.\n4. Respira lento.',
        'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=800'),
    _ex('ex-10', 'Sentadilla Asistida', 'Fortalecimiento', 'cat-str', 'advanced', 3, 10, 360,
        ['left-knee', 'right-knee', 'left-hip'],
        'Sentadilla parcial con apoyo para recuperar fuerza funcional.',
        '1. Sujétate a una barra o silla.\n2. Baja hasta 60° de flexión.\n3. Sube empujando con talones.\n4. Mantén rodillas alineadas.',
        'https://images.unsplash.com/photo-1566241142559-40e1dab266c6?w=800'),
  ];

  Map<String, dynamic> _ex(
    String id,
    String title,
    String category,
    String categoryId,
    String difficulty,
    int sets,
    int reps,
    int durationSeconds,
    List<String> parts,
    String description,
    String instructions,
    String? imageUrl,
  ) =>
      {
        'id': id,
        'title': title,
        'category': category,
        'categoryId': categoryId,
        'difficulty': difficulty,
        'defaultSets': sets,
        'defaultReps': reps,
        'durationSeconds': durationSeconds,
        'targetBodyParts': parts,
        'description': description,
        'instructions': instructions,
        'imageUrl': imageUrl,
        'videoUrl': null,
      };

  Map<String, dynamic>? _exercise(String id) {
    for (final e in exercises) {
      if (e['id'] == id) return e;
    }
    return null;
  }

  // ── Injuries ───────────────────────────────────────────────────────────────
  late final List<Map<String, dynamic>> injuries = [
    _injury('inj-1', 'Esguince LCL Rodilla', 'bp-lkn', 'moderate', 'subacute', 'active', 12,
        'Torcedura durante un partido de fútbol. Dolor en la cara externa de la rodilla.',
        ['Dolor lateral al caminar', 'Inflamación leve', 'Inestabilidad al girar'],
        ['Evita giros bruscos', 'Aplica hielo 20 min tras ejercitar', 'Usa rodillera en actividad'],
        ['ex-1', 'ex-2', 'ex-3']),
    _injury('inj-2', 'Tendinitis Manguito Rotador', 'bp-rsh', 'mild', 'functional', 'recovering', 28,
        'Molestia al elevar el brazo por encima de la cabeza tras entrenamiento de natación.',
        ['Dolor al elevar el brazo', 'Rigidez matutina'],
        ['Evita cargas por encima de la cabeza', 'Calienta antes de entrenar'],
        ['ex-6', 'ex-7']),
    _injury('inj-3', 'Esguince Tobillo Grado I', 'bp-lan', 'mild', 'functional', 'healed', 70,
        'Mal apoyo al bajar un escalón.',
        ['Dolor leve al apoyar'],
        ['Fortalece el tobillo con elevaciones de talón'],
        ['ex-4']),
  ];

  Map<String, dynamic> _injury(
    String id,
    String title,
    String bodyPartId,
    String severity,
    String phase,
    String status,
    int daysAgo,
    String description,
    List<String> symptoms,
    List<String> recommendations,
    List<String> exerciseIds,
  ) {
    final bp = _bodyPart(bodyPartId);
    return {
      'id': id,
      'title': title,
      'description': description,
      'bodyPartId': bodyPartId,
      'bodyPartName': bp?['name'],
      'bodyPartSlug': bp?['slug'],
      'severity': severity,
      'phase': phase,
      'status': status,
      'injuryDate': _dateOnly(daysAgo),
      'imageUrl': null,
      'symptoms': symptoms,
      'recommendations': recommendations,
      'whenToSeeSpecialist':
          'Si el dolor aumenta, aparece hinchazón importante o no puedes apoyar peso.',
      'importantNote':
          'Esta información no sustituye la valoración de un profesional sanitario.',
      'recommendedExercises':
          exerciseIds.map(_exercise).whereType<Map<String, dynamic>>().toList(),
    };
  }

  int _indexOfInjury(String id) => injuries.indexWhere((i) => i['id'] == id);

  // ── Routines ───────────────────────────────────────────────────────────────
  final Map<String, Map<String, dynamic>> routinesByInjury = {};

  Map<String, dynamic> _buildRoutine(Map<String, dynamic> injury) {
    final slug = injury['bodyPartSlug'] as String? ?? '';
    var matches = exercises
        .where((e) => (e['targetBodyParts'] as List).contains(slug))
        .toList();
    if (matches.isEmpty) matches = exercises.take(3).toList();
    return {
      'id': 'rt-${injury['id']}',
      'title': 'Rehabilitación · ${injury['bodyPartName'] ?? injury['title']}',
      'description': 'Rutina adaptada a la fase ${injury['phase']} de tu lesión.',
      'injuryId': injury['id'],
      'frequencyPerWeek': 4,
      'durationWeeks': 6,
      'status': 'active',
      'exercises': [
        for (var i = 0; i < matches.length; i++)
          {
            'id': 're-${injury['id']}-$i',
            'exerciseId': matches[i]['id'],
            'exerciseTitle': matches[i]['title'],
            'exerciseImageUrl': matches[i]['imageUrl'],
            'exerciseDescription': matches[i]['description'],
            'exerciseInstructions': matches[i]['instructions'],
            'exerciseDifficulty': matches[i]['difficulty'],
            'exerciseDurationSeconds': matches[i]['durationSeconds'],
            'exerciseVideoUrl': null,
            'exerciseDefaultSets': matches[i]['defaultSets'],
            'exerciseDefaultReps': matches[i]['defaultReps'],
            'orderIndex': i,
          },
      ],
    };
  }

  Map<String, dynamic>? _routineFor(String injuryId, {bool create = false}) {
    if (routinesByInjury.containsKey(injuryId)) return routinesByInjury[injuryId];
    final idx = _indexOfInjury(injuryId);
    if (idx < 0) return null;
    // Existing injuries start with a routine; new ones need "generate".
    if (!create && !injuryId.startsWith('inj-')) return null;
    return routinesByInjury[injuryId] = _buildRoutine(injuries[idx]);
  }

  // ── Sessions ───────────────────────────────────────────────────────────────
  late final List<Map<String, dynamic>> sessions = () {
    final now = DateTime.now();
    final weekday = now.weekday; // 1 = Monday
    // Sessions this week (only on days already passed) + previous weeks.
    final offsets = <int>[
      for (final d in [0, 1, 3]) if (d < weekday) d,
      7, 9, 11, 14, 16, 18, 21,
    ];
    final notes = [
      'Me sentí mejor que ayer',
      'Algo de molestia al final',
      'Sin dolor durante los ejercicios',
      'Buena sesión, más rango de movimiento',
      null,
    ];
    return [
      for (var i = 0; i < offsets.length; i++)
        {
          'id': 'ses-$i',
          'routineId': 'rt-inj-1',
          'routineTitle': 'Rehabilitación · Rodilla Izquierda',
          'durationMinutes': 18 + (i * 3) % 12,
          'painAfter': (2 + i ~/ 2).clamp(1, 6),
          'notes': notes[i % notes.length],
          'completedAt': _daysAgo(offsets[i], hour: 8 + i % 10),
        },
    ];
  }();

  // ── Pain logs ──────────────────────────────────────────────────────────────
  late final List<Map<String, dynamic>> painLogs = [
    for (final (i, p, n) in [
      (0, 2, 'Casi sin dolor en reposo'),
      (1, 3, 'Progresando bien'),
      (2, 3, 'Caminé 10 minutos sin problema'),
      (3, 4, 'Pude bajar escaleras'),
      (4, 4, 'El hielo ayudó bastante'),
      (5, 5, 'Un poco mejor'),
      (6, 6, 'Mucho dolor al caminar'),
      (8, 6, null),
      (10, 7, 'Primer día tras la lesión'),
    ])
      {
        'id': 'pl-$i',
        'painLevel': p,
        'notes': n,
        'injuryId': 'inj-1',
        'loggedAt': _daysAgo(i, hour: 20),
      },
  ];

  Map<String, dynamic> _painStats() {
    final levels = painLogs.map((p) => p['painLevel'] as int).toList();
    if (levels.isEmpty) {
      return {'averagePain': 0, 'maxPain': 0, 'minPain': 0, 'logCount': 0};
    }
    final avg = levels.reduce((a, b) => a + b) / levels.length;
    return {
      'averagePain': double.parse(avg.toStringAsFixed(1)),
      'maxPain': levels.reduce((a, b) => a > b ? a : b),
      'minPain': levels.reduce((a, b) => a < b ? a : b),
      'logCount': levels.length,
    };
  }

  // ── Gamification ───────────────────────────────────────────────────────────
  late final List<Map<String, dynamic>> achievements = [
    _ach('ach-1', 'Racha 7 Días', 'Completaste ejercicios 7 días seguidos', '🔥', 'Común', '#20A090', 7, 7, 5),
    _ach('ach-2', 'Racha 14 Días', 'Mantén la racha por 2 semanas', '⚡', 'Raro', '#2196F3', 14, 12, null),
    _ach('ach-3', 'Sin Dolor', 'Registra dolor nivel 1 o menos', '✨', 'Épico', '#9C27B0', 1, 0, null),
    _ach('ach-4', 'Primera Lesión', 'Registraste tu primera lesión', '📋', 'Común', '#20A090', 1, 1, 70),
    _ach('ach-5', 'Guerrero de Hielo', 'Aplicaste crioterapia 10 días seguidos', '🧊', 'Raro', '#2196F3', 10, 10, 2),
    _ach('ach-6', 'Recuperado', 'Completa el 100% de una recuperación', '🏆', 'Legendario', '#FF9800', 1, 1, 40),
    _ach('ach-7', 'Constancia', 'Completa 20 sesiones en total', '🎯', 'Común', '#20A090', 20, 20, 1),
    _ach('ach-8', 'Maratón', 'Completa 50 sesiones en total', '🏃', 'Épico', '#9C27B0', 50, 23, null),
  ];

  Map<String, dynamic> _ach(String id, String title, String desc, String icon, String rarity,
          String color, int target, int progress, int? unlockedDaysAgo) =>
      {
        'id': id,
        'title': title,
        'description': desc,
        'icon': icon,
        'rarity': rarity,
        'rarityColor': color,
        'targetValue': target,
        'currentProgress': progress,
        'isUnlocked': unlockedDaysAgo != null,
        'unlockedAt': unlockedDaysAgo != null ? _daysAgo(unlockedDaysAgo) : null,
      };

  final List<Map<String, dynamic>> dailyTasks = [
    {'id': 'dt-1', 'title': 'Estiramientos matutinos', 'category': 'Movilidad', 'isActive': true, 'isCompletedToday': true},
    {'id': 'dt-2', 'title': 'Aplicar hielo 20 min', 'category': 'Recuperación', 'isActive': true, 'isCompletedToday': true},
    {'id': 'dt-3', 'title': 'Tomar antiinflamatorio', 'category': 'Medicación', 'isActive': true, 'isCompletedToday': true},
    {'id': 'dt-4', 'title': 'Caminata de 15 min', 'category': 'Cardio', 'isActive': true, 'isCompletedToday': false},
    {'id': 'dt-5', 'title': 'Beber 2L de agua', 'category': 'Hábitos', 'isActive': true, 'isCompletedToday': false},
  ];

  // ── Router ─────────────────────────────────────────────────────────────────
  Map<String, dynamic> handle(
    String method,
    String path,
    Map<String, dynamic> body,
    Map<String, dynamic> query,
  ) {
    // Strip base path if a full URL slipped through.
    final base = Uri.parse(ApiConstants.baseUrl).path;
    if (path.startsWith(base)) path = path.substring(base.length);
    final seg = path.split('/').where((s) => s.isNotEmpty).toList();

    // Auth
    if (path == ApiConstants.login || path == ApiConstants.register) {
      if (path == ApiConstants.register) {
        user = {
          ...user,
          if (body['fullName'] != null) 'fullName': body['fullName'],
          if (body['email'] != null) 'email': body['email'],
        };
      }
      return _ok({
        'user': user,
        'tokens': {'accessToken': 'mock-access', 'refreshToken': 'mock-refresh'},
      });
    }
    if (path == ApiConstants.logout) return _ok(null);
    if (path == ApiConstants.refresh) {
      return _ok({'accessToken': 'mock-access', 'refreshToken': 'mock-refresh'});
    }
    if (path == ApiConstants.me) return _ok(user);

    // Profile
    if (path == ApiConstants.profileAvatar) {
      return _ok({'avatarUrl': 'https://i.pravatar.cc/300?img=12'});
    }
    if (path == ApiConstants.profile) {
      final profile = {...(user['profile'] as Map<String, dynamic>? ?? {})};
      for (final k in ['dateOfBirth', 'gender', 'heightCm', 'weightKg', 'medicalNotes']) {
        if (body.containsKey(k)) profile[k] = body[k];
      }
      user = {
        ...user,
        if (body['fullName'] != null) 'fullName': body['fullName'],
        'profile': profile,
      };
      return _ok(user);
    }

    // Injuries
    if (path == ApiConstants.bodyParts) return _ok(bodyParts);
    if (path == ApiConstants.injuries) {
      if (method == 'POST') {
        final created = _injury(
          _id('new'),
          body['title'] as String? ?? 'Nueva lesión',
          body['bodyPartId'] as String? ?? 'bp-lkn',
          body['severity'] as String? ?? 'moderate',
          body['phase'] as String? ?? 'acute',
          'active',
          0,
          body['description'] as String? ?? '',
          const [],
          const [],
          const [],
        );
        if (body['injuryDate'] != null) created['injuryDate'] = body['injuryDate'];
        injuries.insert(0, created);
        return _ok(created);
      }
      return _ok(injuries);
    }
    if (seg.length == 2 && seg[0] == 'injuries') {
      final idx = _indexOfInjury(seg[1]);
      if (method == 'DELETE') {
        if (idx >= 0) injuries.removeAt(idx);
        return _ok(null);
      }
      if (idx < 0) return _ok(null);
      if (method == 'PATCH' || method == 'PUT') {
        injuries[idx] = {...injuries[idx], ...body};
      }
      return _ok(injuries[idx]);
    }

    // Pain logs
    if (path == ApiConstants.painStats) return _ok(_painStats());
    if (path == ApiConstants.painLogs) {
      if (method == 'POST') {
        final log = {
          'id': _id('pl'),
          'painLevel': body['painLevel'] ?? 0,
          'notes': body['notes'],
          'injuryId': body['injuryId'],
          'loggedAt': DateTime.now().toIso8601String(),
        };
        painLogs.insert(0, log);
        return _ok(log);
      }
      final limit = int.tryParse('${query['limit'] ?? ''}') ?? painLogs.length;
      return _ok(painLogs.take(limit).toList());
    }

    // Exercises
    if (path == ApiConstants.exerciseCategories) return _ok(categories);
    if (path == ApiConstants.exercises) {
      Iterable<Map<String, dynamic>> list = exercises;
      final cat = query['categoryId'];
      final diff = query['difficulty'];
      final slug = query['bodyPartSlug'];
      if (cat != null) list = list.where((e) => e['categoryId'] == cat);
      if (diff != null) list = list.where((e) => e['difficulty'] == diff);
      if (slug != null) {
        list = list.where((e) => (e['targetBodyParts'] as List).contains(slug));
      }
      final all = list.toList();
      final limit = int.tryParse('${query['limit'] ?? ''}') ?? all.length;
      final page = int.tryParse('${query['page'] ?? ''}') ?? 1;
      return _ok(all.skip((page - 1) * limit).take(limit).toList());
    }
    if (seg.length == 2 && seg[0] == 'exercises') {
      return _ok(_exercise(seg[1]) ?? exercises.first);
    }

    // Routines
    if (seg.length >= 3 && seg[0] == 'routines' && seg[1] == 'by-injury') {
      final injuryId = seg[2];
      final generate = seg.length == 4 && seg[3] == 'generate';
      return _ok(_routineFor(injuryId, create: generate));
    }
    if (path == ApiConstants.routines) {
      for (final inj in injuries) {
        _routineFor(inj['id'] as String);
      }
      return _ok(routinesByInjury.values.toList());
    }
    if (seg.length >= 2 && seg[0] == 'routines') {
      final r = routinesByInjury.values.where((r) => r['id'] == seg[1]);
      return _ok(r.isEmpty ? null : r.first);
    }

    // Sessions
    if (path == ApiConstants.sessions) {
      if (method == 'POST') {
        final routineId = body['routineId'] as String?;
        String? title;
        for (final r in routinesByInjury.values) {
          if (r['id'] == routineId) title = r['title'] as String?;
        }
        final s = {
          'id': _id('ses'),
          'routineId': routineId,
          'routineTitle': title,
          'durationMinutes': body['durationMinutes'],
          'painAfter': body['painAfter'],
          'notes': body['notes'],
          'completedAt': DateTime.now().toIso8601String(),
        };
        sessions.insert(0, s);
        return _ok(s);
      }
      final rid = query['routineId'];
      return _ok(rid == null
          ? sessions
          : sessions.where((s) => s['routineId'] == rid).toList());
    }

    // Gamification
    if (path == ApiConstants.dashboard) {
      return _ok({
        'streakDays': 12,
        'totalDaysActive': 47,
        'totalRecoveredInjuries':
            injuries.where((i) => i['status'] == 'healed').length,
        'userLevel': 'Guerrero de Recuperación',
      });
    }
    if (path == ApiConstants.achievements) return _ok(achievements);
    if (path == ApiConstants.dailyTasks) {
      if (method == 'POST') {
        final t = {
          'id': _id('dt'),
          'title': body['title'] ?? 'Nueva tarea',
          'category': body['category'] ?? 'General',
          'isActive': true,
          'isCompletedToday': false,
        };
        dailyTasks.add(t);
        return _ok(t);
      }
      return _ok(dailyTasks);
    }
    if (seg.length == 4 && seg[0] == 'gamification' && seg[3] == 'complete') {
      for (final t in dailyTasks) {
        if (t['id'] == seg[2]) t['isCompletedToday'] = true;
      }
      return _ok(null);
    }

    // Unknown endpoint: empty success so nothing crashes.
    return _ok(null);
  }
}
