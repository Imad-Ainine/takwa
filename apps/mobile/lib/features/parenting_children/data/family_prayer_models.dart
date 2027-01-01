/// The five daily prayers, as stable keys used in the local store.
const kFamilyPrayerKeys = <String>['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

class FamilyMember {
  const FamilyMember({required this.id, required this.name});

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory FamilyMember.fromJson(Map<String, dynamic> json) => FamilyMember(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
  );
}

/// Locally stored family prayer tracking state:
/// members plus per-day check-offs
/// (dateKey → memberId → prayerKey → prayed?).
class FamilyPrayerData {
  const FamilyPrayerData({required this.members, required this.checks});

  final List<FamilyMember> members;

  /// dateKey (yyyy-MM-dd) → memberId → prayerKey → bool.
  final Map<String, Map<String, Map<String, bool>>> checks;

  bool isChecked(String dateKey, String memberId, String prayerKey) =>
      checks[dateKey]?[memberId]?[prayerKey] ?? false;

  int countFor(String dateKey, String memberId) {
    final day = checks[dateKey]?[memberId];
    if (day == null) return 0;
    return kFamilyPrayerKeys.where((k) => day[k] ?? false).length;
  }

  FamilyPrayerData copyWith({
    List<FamilyMember>? members,
    Map<String, Map<String, Map<String, bool>>>? checks,
  }) => FamilyPrayerData(
    members: members ?? this.members,
    checks: checks ?? this.checks,
  );
}
