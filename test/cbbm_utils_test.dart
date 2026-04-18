import 'package:cbbm/models/cbbm_models.dart';
import 'package:cbbm/utils/cbbm_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('groupChurchesByLocation groups churches by state and city', () {
    final now = DateTime(2026, 4, 5);
    final churches = [
      ChurchRecord(
        id: '1',
        name: 'Iglesia A',
        pastorName: 'Pastor Uno',
        state: 'Jalisco',
        city: 'Guadalajara',
        address: 'Calle 1',
        schedules: const ['Domingo 10 AM'],
        photoUrl: '',
        moreInfo: '',
        mapsUrl: '',
        ownerId: 'u1',
        ownerRole: 'pastor',
        status: 'approved',
        createdAt: now,
        updatedAt: now,
      ),
      ChurchRecord(
        id: '2',
        name: 'Iglesia B',
        pastorName: 'Pastor Dos',
        state: 'Jalisco',
        city: 'Zapopan',
        address: 'Calle 2',
        schedules: const ['Miércoles 7 PM'],
        photoUrl: '',
        moreInfo: '',
        mapsUrl: '',
        ownerId: 'u2',
        ownerRole: 'missionary',
        status: 'approved',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final grouped = groupChurchesByLocation(churches);

    expect(grouped.keys, contains('Jalisco'));
    expect(grouped['Jalisco']!.keys, containsAll(['Guadalajara', 'Zapopan']));
    expect(grouped['Jalisco']!['Guadalajara']!.single.name, 'Iglesia A');
  });

  test('buildOfferingsCsv exports the expected header and data rows', () {
    final offerings = [
      OfferingRecord(
        id: 'o1',
        pastorId: 'p1',
        pastorName: 'Pastor Uno',
        missionaryId: 'm1',
        missionaryName: 'Misionero Uno',
        amount: 500,
        status: 'approved',
        date: DateTime(2026, 4, 5),
      ),
    ];

    final csv = buildOfferingsCsv(offerings);

    expect(csv, contains('fecha,pastor,misionero,monto,estado'));
    expect(csv, contains('"Pastor Uno"'));
    expect(csv, contains('500.00'));
    expect(csv, contains('"approved"'));
  });
}
