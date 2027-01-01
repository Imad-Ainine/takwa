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

/// A question the user asked a scholar, persisted on-device.
///
/// Local-first by design: until the Supabase questions table lands,
/// submissions live in SharedPreferences (newest last) so the user can
/// see, track and delete them. The JSON shape here is the same one the
/// future sync will send.
class ScholarQuestion {
  final String id;
  final String question;
  final String? name;
  final String categoryId;
  final DateTime createdAt;
  final ScholarQuestionStatus status;
  final String? answer;

  const ScholarQuestion({
    required this.id,
    required this.question,
    this.name,
    required this.categoryId,
    required this.createdAt,
    this.status = ScholarQuestionStatus.pending,
    this.answer,
  });

  ScholarQuestion copyWith({
    ScholarQuestionStatus? status,
    String? answer,
  }) => ScholarQuestion(
    id: id,
    question: question,
    name: name,
    categoryId: categoryId,
    createdAt: createdAt,
    status: status ?? this.status,
    answer: answer ?? this.answer,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'question': question,
    'name': name,
    'categoryId': categoryId,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
    'answer': answer,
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
    );
  }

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
