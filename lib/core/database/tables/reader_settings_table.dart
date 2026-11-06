import 'package:drift/drift.dart';

@DataClassName('ReaderSettingEntity')
class ReaderSettingsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get themeName => text().withDefault(const Constant('classic'))();
  RealColumn get fontSize => real().withDefault(const Constant(16.0))();
  RealColumn get lineHeight => real().withDefault(const Constant(1.5))();
  TextColumn get fontFamily => text().withDefault(const Constant('serif'))();
}
