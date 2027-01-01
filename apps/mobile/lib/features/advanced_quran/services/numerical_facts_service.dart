import '../data/numerical_facts.dart';

/// Read access to the numerical-facts dataset, with category filtering
/// for the screen's filter chips.
class NumericalFactsService {
  const NumericalFactsService();

  List<NumericalFact> allFacts() => kNumericalFacts;

  NumericalFact? factById(String id) {
    for (final f in kNumericalFacts) {
      if (f.id == id) return f;
    }
    return null;
  }

  /// Facts in [categoryId]; null/empty returns everything.
  List<NumericalFact> factsForCategory(String? categoryId) {
    if (categoryId == null || categoryId.isEmpty) return kNumericalFacts;
    return [
      for (final f in kNumericalFacts)
        if (f.categoryId == categoryId) f,
    ];
  }

  /// Category ids actually present in the dataset, in first-seen order.
  List<String> categoryIds() {
    final seen = <String>[];
    for (final f in kNumericalFacts) {
      if (!seen.contains(f.categoryId)) seen.add(f.categoryId);
    }
    return seen;
  }
}
