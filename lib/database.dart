import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

class Volunteers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().customConstraint('UNIQUE COLLATE NOCASE NOT NULL')();
  DateTimeColumn get arrivalTime => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get wantsNormalTea => boolean().withDefault(const Constant(false))();
  BoolColumn get wantsGreenTea => boolean().withDefault(const Constant(false))();
  BoolColumn get wantsLunch => boolean().withDefault(const Constant(false))();
  TextColumn get date => text()();
}

class PermanentVolunteers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().customConstraint('UNIQUE COLLATE NOCASE NOT NULL')();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get gender => text().nullable()();
  TextColumn get age => text().nullable()();
  TextColumn get center => text().nullable()();
  TextColumn get family => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get shirtSize => text().nullable()();
  TextColumn get participantType => text().nullable()();
  TextColumn get serviceStartDate => text().nullable()();
  TextColumn get dob => text().nullable()();
  TextColumn get location => text().nullable()();
}

@DriftDatabase(tables: [Volunteers, PermanentVolunteers])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'volunteer_camp_db'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(permanentVolunteers);
          }
          if (from < 3) {
            await m.addColumn(permanentVolunteers, permanentVolunteers.isActive);
          }
          if (from < 4) {
            await m.addColumn(permanentVolunteers, permanentVolunteers.gender);
            await m.addColumn(permanentVolunteers, permanentVolunteers.age);
            await m.addColumn(permanentVolunteers, permanentVolunteers.center);
            await m.addColumn(permanentVolunteers, permanentVolunteers.family);
            await m.addColumn(permanentVolunteers, permanentVolunteers.phone);
            await m.addColumn(permanentVolunteers, permanentVolunteers.shirtSize);
            await m.addColumn(permanentVolunteers, permanentVolunteers.participantType);
            await m.addColumn(permanentVolunteers, permanentVolunteers.serviceStartDate);
            await m.addColumn(permanentVolunteers, permanentVolunteers.dob);
            await m.addColumn(permanentVolunteers, permanentVolunteers.location);
          }
        },
      );
}
