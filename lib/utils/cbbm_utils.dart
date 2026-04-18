import '../models/cbbm_models.dart';

Map<String, Map<String, List<ChurchRecord>>> groupChurchesByLocation(
  List<ChurchRecord> churches,
) {
  final grouped = <String, Map<String, List<ChurchRecord>>>{};
  for (final church in churches) {
    grouped.putIfAbsent(church.state, () => <String, List<ChurchRecord>>{});
    grouped[church.state]!
        .putIfAbsent(church.city, () => <ChurchRecord>[])
        .add(church);
  }
  return grouped;
}

String normalizeSearch(String value) => value.trim().toLowerCase();

bool matchesSearch(String haystack, String query) {
  if (query.trim().isEmpty) {
    return true;
  }
  return normalizeSearch(haystack).contains(normalizeSearch(query));
}

String buildOfferingsCsv(List<OfferingRecord> offerings) {
  final rows = <String>[
    'fecha,pastor,misionero,monto,estado',
  ];
  for (final offering in offerings) {
    rows.add(
      '${offering.date.toIso8601String()},'
      '${_csvCell(offering.pastorName)},'
      '${_csvCell(offering.missionaryName)},'
      '${offering.amount.toStringAsFixed(2)},'
      '${_csvCell(offering.status)}',
    );
  }
  return rows.join('\n');
}

String _csvCell(String value) {
  final sanitized = value.replaceAll('"', '""');
  return '"$sanitized"';
}
