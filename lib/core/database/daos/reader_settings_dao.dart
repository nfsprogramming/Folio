import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/reader_settings_table.dart';

part 'reader_settings_dao.g.dart';

@DriftAccessor(tables: [ReaderSettingsTable])
class ReaderSettingsDao extends DatabaseAccessor<AppDatabase>
    with _$ReaderSettingsDaoMixin {
  ReaderSettingsDao(super.db);

  Future<ReaderSettingEntity?> getSettings() async {
    final query = select(readerSettingsTable)..limit(1);
    return await query.getSingleOrNull();
  }

  Future<void> saveSettings(ReaderSettingsTableCompanion settings) async {
    final existing = await getSettings();
    if (existing == null) {
      await into(readerSettingsTable).insert(settings);
    } else {
      await (update(
        readerSettingsTable,
      )..where((t) => t.id.equals(existing.id))).write(settings);
    }
  }
}
