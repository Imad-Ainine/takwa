import 'dart:convert';

/// Question categories shared by the ask form, the FAQ and the fiqh
/// encyclopedia topics — one canonical list so ids never drift apart.
class ScholarQuestionCategory {
  final String id;
  final String titleEn;
  final String titleAr;

  const ScholarQuestionCategory({
    required this.id,
    required this.titleEn,
    required this.titleAr,
  });
}

const kScholarQuestionCategories = <ScholarQuestionCategory>[
  ScholarQuestionCategory(id: 'prayer', titleEn: 'Prayer', titleAr: 'الصلاة'),
  ScholarQuestionCategory(id: 'fasting', titleEn: 'Fasting', titleAr: 'الصيام'),
  ScholarQuestionCategory(id: 'zakat', titleEn: 'Zakat', titleAr: 'الزكاة'),
  ScholarQuestionCategory(id: 'family', titleEn: 'Family', titleAr: 'الأسرة'),
  ScholarQuestionCategory(id: 'finance', titleEn: 'Finance', titleAr: 'المعاملات'),
  ScholarQuestionCategory(id: 'other', titleEn: 'Other', titleAr: 'أخرى'),
];

/// Localized category title; falls back to English for unknown ids.
String scholarCategoryTitle(String categoryId, bool isArabic) {
  for (final c in kScholarQuestionCategories) {
    if (c.id == categoryId) return isArabic ? c.titleAr : c.titleEn;
  }
  return categoryId;
}

/// Lifecycle of a locally-stored question. 'pending' until the scholar
/// integration replies; 'answered' carries [ScholarQuestion.answer].
enum ScholarQuestionStatus { pending, answered }

/// A question the user asked a scholar.
///
/// Local-first with server sync: submissions land in the on-device
/// outbox (SharedPreferences, newest last) and are pushed to the
/// `scholar_questions` table best-effort (AskScholarService); once
/// pushed, the local id is swapped for the server uuid and the row
/// becomes the source of truth for status/answer (a scholar replying
/// updates the server row, which syncs back down on the next open).
/// `id` is therefore either a local timestamp id (not yet pushed) or
/// a server uuid.
class ScholarQuestion {
  final String id;
  final String question;
  final String? name;
  final String categoryId;
  final DateTime createdAt;
  final ScholarQuestionStatus status;
  final String? answer;

  /// Slug of the panel scholar who answered (or was assigned), when
  /// the server row carries one.
  final String? scholarId;

  const ScholarQuestion({
    required this.id,
    required this.question,
    this.name,
    required this.categoryId,
    required this.createdAt,
    this.status = ScholarQuestionStatus.pending,
    this.answer,
    this.scholarId,
  });

  ScholarQuestion copyWith({
    String? id,
    ScholarQuestionStatus? status,
    String? answer,
    String? scholarId,
  }) => ScholarQuestion(
    id: id ?? this.id,
    question: question,
    name: name,
    categoryId: categoryId,
    createdAt: createdAt,
    status: status ?? this.status,
    answer: answer ?? this.answer,
    scholarId: scholarId ?? this.scholarId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'question': question,
    'name': name,
    'categoryId': categoryId,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
    'answer': answer,
    'scholarId': scholarId,
  };

  factory ScholarQuestion.fromJson(Map<String, dynamic> json) {
    return ScholarQuestion(
      id: json['id'] as String,
      question: json['question'] as String,
      name: json['name'] as String?,
      categoryId: json['categoryId'] as String? ?? 'other',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      status: json['status'] == 'answered'
          ? ScholarQuestionStatus.answered
          : ScholarQuestionStatus.pending,
      answer: json['answer'] as String?,
      scholarId: json['scholarId'] as String?,
    );
  }

  /// Maps a `scholar_questions` server row (snake_case columns).
  factory ScholarQuestion.fromServerRow(Map<String, dynamic> row) =>
      ScholarQuestion(
        id: row['id'] as String? ?? '',
        question: row['question'] as String? ?? '',
        name: row['name'] as String?,
        categoryId: row['category_id'] as String? ?? 'other',
        createdAt:
            DateTime.tryParse(row['created_at'] as String? ?? '') ??
            DateTime.now(),
        status: row['status'] == 'answered'
            ? ScholarQuestionStatus.answered
            : ScholarQuestionStatus.pending,
        answer: row['answer'] as String?,
        scholarId: row['scholar_id'] as String?,
      );

  static List<ScholarQuestion> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map<String, dynamic>)
            ScholarQuestion.fromJson(item),
      ];
    } catch (_) {
      return const [];
    }
  }

  static String encodeList(List<ScholarQuestion> questions) =>
      jsonEncode([for (final q in questions) q.toJson()]);
}
