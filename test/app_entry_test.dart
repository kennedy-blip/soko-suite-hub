import 'package:flutter_test/flutter_test.dart';
import 'package:soko_suite_hub/models/app_entry.dart';
import 'package:soko_suite_hub/models/field_note.dart';

void main() {
  test('seed catalog includes the ten field portfolio applications', () {
    final apps = seedApps();
    expect(apps.length, 10);
    expect(apps.map((app) => app.name), containsAll(['TakaTrack', 'MaziwaVault', 'DukaStock', 'SokoKuku', 'MashinePulse', 'JuaVolt', 'BaridiGuard', 'ArdhiLab', 'MajiFlow', 'VunaGrain']));
  });

  test('app metadata survives JSON round trip', () {
    final app = seedApps().first.copyWith(pinned: true);
    final restored = AppEntry.fromJson(app.toJson());
    expect(restored.name, app.name);
    expect(restored.pinned, isTrue);
    expect(restored.readiness, app.readiness);
  });

  test('field note status and metadata survive JSON round trip', () {
    final note = FieldNote(id: 'n1', appId: 'taka-track', title: 'Sync test', body: 'Queue should resume', device: 'Android', priority: 'High', createdAt: DateTime.utc(2026, 12, 2), status: NoteStatus.inProgress);
    final restored = FieldNote.fromJson(note.toJson());
    expect(restored.status, NoteStatus.inProgress);
    expect(restored.title, note.title);
  });
}
