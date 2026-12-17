/// Modelos de domínio do marketplace (demanda, orçamento, convite, etc.).
/// Puros: só dependem de `dart:core`, portanto testáveis sem Supabase.
library;

import '../utils/tag_normalizer.dart';

DateTime? _dt(dynamic v) => v == null ? null : DateTime.parse(v as String).toLocal();
double? _num(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.trim()); // PostgREST pode serializar numeric como string
  return null;
}

/// Categorias de serviço (única fonte de verdade para chips, ícones e filtros).
class ServiceCategory {
  const ServiceCategory(this.name, this.iconKey, this.colorValue);
  final String name;
  final String iconKey;
  final int colorValue;
}

const List<ServiceCategory> kCategories = [
  ServiceCategory('Elétrica', 'bolt', 0xFFFFF1B8),
  ServiceCategory('Encanador', 'water', 0xFFD6E8FB),
  ServiceCategory('Limpeza', 'cleaning', 0xFFD3F0DF),
  ServiceCategory('Montagem', 'chair', 0xFFE4D6F5),
  ServiceCategory('Pintura', 'paint', 0xFFFBD3E0),
  ServiceCategory('Chaveiro', 'key', 0xFFD9F0C8),
  ServiceCategory('Pedreiro', 'build', 0xFFFFE0C2),
  ServiceCategory('Gesso', 'layers', 0xFFE6E6F0),
  ServiceCategory('Marcenaria', 'carpenter', 0xFFF1DFC8),
  ServiceCategory('Ar-condicionado', 'ac', 0xFFD4EEF9),
  ServiceCategory('Pequenos Reparos', 'repair', 0xFFFFE9B8),
  ServiceCategory('Jardinagem', 'garden', 0xFFD8F3D2),
  ServiceCategory('Dedetização', 'pest', 0xFFFFE3C9),
  ServiceCategory('Vidraceiro', 'window', 0xFFD6ECF3),
  ServiceCategory('Serralheria', 'fence', 0xFFE3E4EA),
  ServiceCategory('Telhados e Calhas', 'roof', 0xFFF3DACB),
  ServiceCategory('Impermeabilização', 'waterproof', 0xFFD2E6FA),
  ServiceCategory('Desentupidora', 'plumbing', 0xFFCFE0F3),
  ServiceCategory('Piscina', 'pool', 0xFFCDEFFA),
  ServiceCategory('Eletrodomésticos', 'appliance', 0xFFEAE0F7),
  ServiceCategory('TV e Antenas', 'tv', 0xFFDCE3F7),
  ServiceCategory('Câmeras e Alarmes', 'security', 0xFFF8D9D9),
  ServiceCategory('Portões e Interfones', 'gate', 0xFFD9E2EA),
  ServiceCategory('Energia Solar', 'solar', 0xFFFFF0B3),
  ServiceCategory('Gás e Aquecedores', 'gas', 0xFFFFD9C7),
  ServiceCategory('Pisos e Revestimentos', 'tiles', 0xFFE5DDD3),
  ServiceCategory('Cortinas e Persianas', 'curtains', 0xFFE9D9F3),
  ServiceCategory('Estofados e Tapetes', 'sofa', 0xFFF2DDEB),
  ServiceCategory('Mudanças e Fretes', 'truck', 0xFFF5E5C6),
  ServiceCategory('Informática e Redes', 'computer', 0xFFD3DDF5),
  ServiceCategory('Cuidador de Idosos', 'elderly', 0xFFFBD8E4),
  ServiceCategory('Babá', 'child', 0xFFFDE2F0),
  ServiceCategory('Pet Care', 'pets', 0xFFE8EBC9),
];

enum JobStatus {
  open('open'),
  awaitingPayment('awaiting_payment'),

  /// Pago e com data marcada: o serviço AINDA NÃO começou (sem cronômetro, sem "Finalizar").
  /// Só vira [inProgress] pela RPC `start_job` (janela de horário + geofence), nunca no cliente.
  scheduled('scheduled'),
  inProgress('in_progress'),
  awaitingApproval('awaiting_approval'),
  completed('completed'),
  canceled('canceled'),
  disputed('disputed');

  const JobStatus(this.wire);
  final String wire;

  static JobStatus parse(String? v) =>
      JobStatus.values.firstWhere((s) => s.wire == v, orElse: () => open);

  bool get isActive =>
      this == open || this == awaitingPayment || this == scheduled || this == inProgress || this == awaitingApproval || this == disputed;
}

class Job {
  const Job({
    required this.id,
    required this.clientId,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.paymentStatus,
    required this.urgency,
    required this.visibility,
    required this.createdAt,
    this.providerId,
    this.agreedPrice,
    this.laborAmount,
    this.materialsAmount,
    this.budgetEstimate,
    this.scheduledFor,
    this.addressSummary,
    this.photoPaths = const [],
    this.photoAnnotations = const [],
    this.quoteCount = 0,
    this.pinAttempts = 0,
    this.latitude,
    this.longitude,
    this.publicLat,
    this.publicLng,
    this.fuzzyRadiusM,
    this.paidAt,
    this.startedAt,
    this.startSimulated = false,
    this.finishedAt,
    this.approvedAt,
  });

  final String id;
  final String clientId;
  final String title;
  final String description;
  final String category;
  final JobStatus status;
  final String paymentStatus;
  final String urgency;
  final String visibility;
  final DateTime createdAt;
  final String? providerId;
  final double? agreedPrice;
  final double? laborAmount;
  final double? materialsAmount;
  final double? budgetEstimate;
  final DateTime? scheduledFor;
  final String? addressSummary;
  final List<String> photoPaths;
  final List<Map<String, dynamic>> photoAnnotations;
  final int quoteCount;
  final int pinAttempts;
  final double? latitude;
  final double? longitude;

  /// Centro FUZZY público (calculado só no servidor via HMAC) e raio do círculo aproximado.
  /// Seguro para feed/ordenação por distância. `latitude/longitude` ficam nulos após a
  /// trava de privacidade: o ponto exato só vem de `JobService.fetchLocationForViewer`.
  final double? publicLat;
  final double? publicLng;
  final int? fuzzyRadiusM;
  final DateTime? paidAt;

  bool get hasPublicCenter => publicLat != null && publicLng != null;

  /// Início REAL do serviço (gravado pelo servidor em `start_job` ou no aceite da emergência).
  final DateTime? startedAt;

  /// `true` se o início foi feito pelo modo de homologação (sem janela/geofence).
  final bool startSimulated;
  final DateTime? finishedAt;
  final DateTime? approvedAt;

  bool get isScheduledPhase => status == JobStatus.scheduled;

  bool get isEmergency => urgency == 'emergency';
  bool get isDirect => visibility == 'direct';
  bool get reservePaid => paymentStatus == 'escrow' || paymentStatus == 'released';

  /// Repasse líquido estimado/garantido ao profissional respeitando o Smart Split:
  /// a taxa de 15% (13,5% operacional + 1,5% garantia) incide somente sobre a mão de
  /// obra (Carteira A), mantendo 0% de comissão sobre materiais/peças (Carteira B).
  double get providerNetEstimate {
    final gross = agreedPrice ?? 0.0;
    if (gross <= 0) return 0.0;
    final mat = (materialsAmount ?? 0.0).clamp(0.0, gross);
    final labor = (laborAmount != null && laborAmount! > 0)
        ? laborAmount!.clamp(0.0, gross)
        : (gross - mat).clamp(0.0, gross);
    final effectiveMaterials =
        (laborAmount != null && laborAmount! > 0 && mat == 0.0 && gross > labor)
            ? (gross - labor)
            : mat;
    return labor * 0.85 + effectiveMaterials;
  }

  /// Código curto exibido ao usuário (#DESP-XXXXX).
  String get code => '#DESP-${id.replaceAll('-', '').substring(0, 5).toUpperCase()}';

  factory Job.fromMap(Map<String, dynamic> m) => Job(
    id: m['id'] as String,
    clientId: m['client_id'] as String,
    title: (m['title'] as String?) ?? '',
    description: (m['description'] as String?) ?? '',
    category: (m['category'] as String?) ?? '',
    status: JobStatus.parse(m['status'] as String?),
    paymentStatus: (m['payment_status'] as String?) ?? 'pending',
    urgency: (m['urgency'] as String?) ?? 'scheduled',
    visibility: (m['visibility'] as String?) ?? 'open',
    createdAt: _dt(m['created_at']) ?? DateTime.now(),
    providerId: m['provider_id'] as String?,
    agreedPrice: _num(m['agreed_price']),
    laborAmount: _num(m['labor_amount']),
    materialsAmount: _num(m['materials_amount']),
    budgetEstimate: _num(m['budget_estimate']),
    scheduledFor: _dt(m['scheduled_for']),
    addressSummary: m['address_summary'] as String?,
    photoPaths: ((m['photo_paths'] as List?) ?? const []).cast<String>(),
    photoAnnotations: [
      for (final item in ((m['photo_annotations'] as List?) ?? const []))
        if (item is Map) Map<String, dynamic>.from(item),
    ],
    quoteCount: (m['quote_count'] as num?)?.toInt() ?? 0,
    pinAttempts: (m['pin_attempts'] as num?)?.toInt() ?? 0,
    latitude: _num(m['latitude']),
    longitude: _num(m['longitude']),
    publicLat: _num(m['public_lat']),
    publicLng: _num(m['public_lng']),
    fuzzyRadiusM: _num(m['fuzzy_radius_m'])?.round(),
    paidAt: _dt(m['paid_at']),
    startedAt: _dt(m['started_at']),
    startSimulated: (m['start_simulated'] as bool?) ?? false,
    finishedAt: _dt(m['finished_at']),
    approvedAt: _dt(m['approved_at']),
  );
}

class Quote {
  const Quote({
    required this.id,
    required this.jobId,
    required this.providerId,
    required this.price,
    required this.status,
    required this.createdAt,
    this.message,
    this.estimatedHours,
    this.canStartAt,
  });

  final String id;
  final String jobId;
  final String providerId;
  final double price;
  final String status;
  final DateTime createdAt;
  final String? message;
  final double? estimatedHours;
  final DateTime? canStartAt;

  factory Quote.fromMap(Map<String, dynamic> m) => Quote(
    id: m['id'] as String,
    jobId: m['job_id'] as String,
    providerId: m['provider_id'] as String,
    price: _num(m['price']) ?? 0,
    status: (m['status'] as String?) ?? 'pending',
    createdAt: _dt(m['created_at']) ?? DateTime.now(),
    message: m['message'] as String?,
    estimatedHours: _num(m['estimated_hours']),
    canStartAt: _dt(m['can_start_at']),
  );
}

class JobInvite {
  const JobInvite({
    required this.jobId,
    required this.providerId,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
  });

  final String jobId;
  final String providerId;
  final String status;
  final DateTime expiresAt;
  final DateTime createdAt;

  bool get isLive => status == 'pending' && expiresAt.isAfter(DateTime.now());
  Duration get remaining => expiresAt.difference(DateTime.now());

  factory JobInvite.fromMap(Map<String, dynamic> m) => JobInvite(
    jobId: m['job_id'] as String,
    providerId: m['provider_id'] as String,
    status: (m['status'] as String?) ?? 'pending',
    expiresAt: _dt(m['expires_at']) ?? DateTime.now(),
    createdAt: _dt(m['created_at']) ?? DateTime.now(),
  );
}

/// Profissional como o cliente enxerga (view `provider_public_profiles`).
class ProviderCard {
  const ProviderCard({
    required this.id,
    required this.fullName,
    this.avatarUrl,
    this.bio,
    this.city,
    this.headline,
    this.specialties = const [],
    this.hourlyRate,
    this.visitFee = 30,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.jobsDone = 0,
    this.accepting = true,
    this.latitude,
    this.longitude,
    this.distanceKm,
    this.badges = const [],
    this.rankScore,
    Set<String>? specialtySlugs,
  }) : _slugs = specialtySlugs;

  final String id;
  final String fullName;
  final String? avatarUrl;
  final String? bio;
  final String? city;
  final String? headline;
  final List<String> specialties;
  final double? hourlyRate;
  final double visitFee;
  final double ratingAvg;
  final int ratingCount;
  final int jobsDone;
  final bool accepting;
  final double? latitude;
  final double? longitude;
  final double? distanceKm;

  /// Selos automáticos (códigos em [ProviderBadge]).
  final List<String> badges;

  /// Nota de ranqueamento (Média Bayesiana) calculada no banco. Ordena a busca.
  final double? rankScore;

  final Set<String>? _slugs;

  /// Tags do profissional já normalizadas (slugs canônicos): `contains` é O(1).
  /// Pré-computado em [ProviderCard.fromMap]; cartões criados à mão calculam sob demanda.
  Set<String> get slugs => _slugs ?? canonicalTagSet(specialties);

  /// `true` se o profissional atende a [category] (qualquer uma de suas N tags).
  bool matchesCategory(String? category) => slugSetMatchesCategory(slugs, category);

  String get title => (headline != null && headline!.trim().isNotEmpty)
      ? headline!
      : (specialties.isNotEmpty ? specialties.first : 'Profissional');

  /// "Super Profissional": selo concedido pelo banco (20 últimas avaliações nota 5).
  bool get isSuper => badges.contains(ProviderBadge.superPro.code);

  /// Valor usado para ordenar "Melhor avaliados": a nota Bayesiana quando existe.
  double get rankingValue => rankScore ?? ratingAvg;

  ProviderCard withDistance(double? km) => ProviderCard(
    id: id, fullName: fullName, avatarUrl: avatarUrl, bio: bio, city: city, headline: headline,
    specialties: specialties, hourlyRate: hourlyRate, visitFee: visitFee, ratingAvg: ratingAvg,
    ratingCount: ratingCount, jobsDone: jobsDone, accepting: accepting,
    latitude: latitude, longitude: longitude, distanceKm: km,
    badges: badges, rankScore: rankScore, specialtySlugs: slugs,
  );

  factory ProviderCard.fromMap(Map<String, dynamic> m) {
    final specialties = ((m['specialties'] as List?) ?? const []).cast<String>();
    return ProviderCard(
      id: m['id'] as String,
      fullName: (m['full_name'] as String?) ?? 'Profissional',
      avatarUrl: m['avatar_url'] as String?,
      bio: m['bio'] as String?,
      city: m['address_city'] as String?,
      headline: m['headline'] as String?,
      specialties: specialties,
      hourlyRate: _num(m['hourly_rate']),
      visitFee: _num(m['visit_fee']) ?? 30,
      ratingAvg: _num(m['rating_avg']) ?? 0,
      ratingCount: (m['rating_count'] as num?)?.toInt() ?? 0,
      jobsDone: (m['jobs_done'] as num?)?.toInt() ?? 0,
      accepting: m['accepting_jobs'] != false,
      latitude: _num(m['latitude']),
      longitude: _num(m['longitude']),
      badges: ((m['badges'] as List?) ?? const []).cast<String>(),
      rankScore: _num(m['rank_score']),
      specialtySlugs: canonicalTagSet(specialties),
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.jobId,
    required this.providerId,
    required this.senderId,
    required this.kind,
    required this.body,
    required this.createdAt,
    this.meta,
    this.clientMessageId,
  });

  final int id;
  final String jobId;
  final String providerId;
  final String senderId;

  /// UUID gerado no app a cada envio (idempotência: o banco tem UNIQUE por
  /// job+remetente+este id, então reenvio/eco nunca duplica o balão).
  final String? clientMessageId;
  final String kind;
  final String body;
  final DateTime createdAt;
  final Map<String, dynamic>? meta;

  factory ChatMessage.fromMap(Map<String, dynamic> m) => ChatMessage(
    id: (m['id'] as num).toInt(),
    jobId: m['job_id'] as String,
    providerId: m['provider_id'] as String,
    senderId: m['sender_id'] as String,
    kind: (m['kind'] as String?) ?? 'text',
    body: (m['body'] as String?) ?? '',
    createdAt: _dt(m['created_at']) ?? DateTime.now(),
    meta: (m['meta'] as Map?)?.cast<String, dynamic>(),
    clientMessageId: m['client_message_id'] as String?,
  );
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.createdAt,
    this.body,
    this.jobId,
    this.readAt,
  });

  final String id;
  final String kind;
  final String title;
  final String? body;
  final String? jobId;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get unread => readAt == null;

  AppNotification copyWith({DateTime? readAt}) => AppNotification(
    id: id,
    kind: kind,
    title: title,
    body: body,
    jobId: jobId,
    createdAt: createdAt,
    readAt: readAt ?? this.readAt,
  );

  factory AppNotification.fromMap(Map<String, dynamic> m) => AppNotification(
    id: m['id'] as String,
    kind: (m['kind'] as String?) ?? '',
    title: (m['title'] as String?) ?? '',
    body: m['body'] as String?,
    jobId: m['job_id'] as String?,
    createdAt: _dt(m['created_at']) ?? DateTime.now(),
    readAt: _dt(m['read_at']),
  );
}

class Payment {
  const Payment({
    required this.id,
    required this.jobId,
    required this.amount,
    required this.feeAmount,
    required this.netAmount,
    required this.method,
    required this.status,
    required this.createdAt,
    this.releasedAt,
  });

  final String id;
  final String jobId;
  final double amount;
  final double feeAmount;
  final double netAmount;
  final String method;
  final String status;
  final DateTime createdAt;
  final DateTime? releasedAt;

  factory Payment.fromMap(Map<String, dynamic> m) => Payment(
    id: m['id'] as String,
    jobId: m['job_id'] as String,
    amount: _num(m['amount']) ?? 0,
    feeAmount: _num(m['fee_amount']) ?? 0,
    netAmount: _num(m['net_amount']) ?? 0,
    method: (m['method'] as String?) ?? 'pix',
    status: (m['status'] as String?) ?? 'escrow',
    createdAt: _dt(m['created_at']) ?? DateTime.now(),
    releasedAt: _dt(m['released_at']),
  );
}

class PublicReview {
  const PublicReview({
    required this.id,
    required this.rating,
    required this.reviewerName,
    required this.createdAt,
    this.comment,
    this.tags = const [],
    this.photoPaths = const [],
    this.reply,
    this.replyAt,
  });

  final String id;
  final int rating;
  final String reviewerName;
  final String? comment;
  final List<String> tags;
  final DateTime createdAt;

  /// Fotos do serviço anexadas pelo cliente ("Serviço verificado").
  final List<String> photoPaths;

  /// Resposta pública do profissional (uma por avaliação).
  final String? reply;
  final DateTime? replyAt;

  bool get hasReply => reply != null && reply!.trim().isNotEmpty;

  factory PublicReview.fromMap(Map<String, dynamic> m) => PublicReview(
    id: m['id'] as String,
    rating: (m['rating'] as num).toInt(),
    reviewerName: (m['reviewer_name'] as String?) ?? 'Cliente',
    comment: m['comment'] as String?,
    tags: ((m['tags'] as List?) ?? const []).cast<String>(),
    createdAt: _dt(m['created_at']) ?? DateTime.now(),
    photoPaths: ((m['photo_paths'] as List?) ?? const []).cast<String>(),
    reply: m['reply'] as String?,
    replyAt: _dt(m['reply_at']),
  );
}

/// Selos automáticos concedidos pelo banco (`provider_profiles.badges`).
enum ProviderBadge {
  superPro('super', 'Super Profissional', 'As 20 últimas avaliações foram nota 5', null, 20),
  organizacao('organizacao', 'Mestre da Organização', '15 clientes elogiaram: "Limpou tudo depois"', 'Limpou tudo depois', 15),
  pontual('pontual', 'Sempre Pontual', '15 clientes elogiaram: "Super pontual"', 'Super pontual', 15),
  mestre('mestre', 'Mestre no que faz', '15 clientes elogiaram: "Mestre no que faz"', 'Mestre no que faz', 15),
  honesto('honesto', 'Preço Honesto', '15 clientes elogiaram: "Preço honesto"', 'Preço honesto', 15),
  confiavel('confiavel', 'Educado e Confiável', '15 clientes elogiaram: "Educado e confiável"', 'Educado e confiável', 15);

  const ProviderBadge(this.code, this.label, this.description, this.tag, this.goal);

  final String code;
  final String label;
  final String description;

  /// Pílula cujas marcações contam para o selo (null = regra própria).
  final String? tag;
  final int goal;

  static ProviderBadge? parse(String code) {
    for (final b in ProviderBadge.values) {
      if (b.code == code) return b;
    }
    return null;
  }
}

/// Pílulas de contexto (Quick Tags) e regras do fluxo guiado de avaliação.
class ReviewTags {
  const ReviewTags._();

  /// Pílula que aciona a "trava de retenção de crise".
  static const unresolved = 'Problema não resolvido';

  static const clientNegative = ['Atrasou', 'Deixou sujeira', 'Cobrou valor diferente', unresolved, 'Falta de educação'];
  static const clientPositive = ['Super pontual', 'Limpou tudo depois', 'Mestre no que faz', 'Preço honesto', 'Educado e confiável'];

  static const providerNegative = ['Local inseguro', 'Problema diferente do descrito', 'Acesso difícil', 'Pagamento com problema', 'Falta de respeito'];
  static const providerPositive = ['Ambiente seguro', 'Descrição realista', 'Acesso fácil', 'Pagamento tranquilo', 'Educado e respeitoso'];

  /// 1 a 3 estrelas = o que deu errado; 4 e 5 = o que impressionou.
  static bool isNegative(int rating) => rating >= 1 && rating <= 3;

  static String title(int rating) {
    if (rating == 0) return 'Como foi o atendimento?';
    return isNegative(rating) ? 'O que deu errado?' : 'O que mais te impressionou?';
  }

  /// Pílulas exibidas para a nota escolhida (`byClient`: o cliente avalia o profissional;
  /// senão, o profissional avalia o cliente). Sem nota, nenhuma.
  static List<String> options(int rating, {required bool byClient}) {
    if (rating == 0) return const [];
    if (byClient) return isNegative(rating) ? clientNegative : clientPositive;
    return isNegative(rating) ? providerNegative : providerPositive;
  }

  /// Ao mudar a nota, mantém só as pílulas que existem no novo conjunto.
  static Set<String> keepValid(Set<String> selected, int rating, {required bool byClient}) {
    final valid = options(rating, byClient: byClient).toSet();
    return selected.where(valid.contains).toSet();
  }

  /// Trava de retenção de crise: nota 1 ou 2 + "Problema não resolvido".
  static bool shouldOfferGuarantee(int rating, Iterable<String> tags) => rating >= 1 && rating <= 2 && tags.contains(unresolved);
}

class PortfolioItem {
  const PortfolioItem({required this.id, required this.imagePath, this.caption});

  final String id;
  final String imagePath;
  final String? caption;

  factory PortfolioItem.fromMap(Map<String, dynamic> m) => PortfolioItem(
    id: m['id'] as String,
    imagePath: m['image_path'] as String,
    caption: m['caption'] as String?,
  );
}

class Certificate {
  const Certificate({required this.id, required this.title, this.issuer, this.issuedAt});

  final String id;
  final String title;
  final String? issuer;
  final DateTime? issuedAt;

  factory Certificate.fromMap(Map<String, dynamic> m) => Certificate(
    id: m['id'] as String,
    title: (m['title'] as String?) ?? '',
    issuer: m['issuer'] as String?,
    issuedAt: _dt(m['issued_at']),
  );
}
