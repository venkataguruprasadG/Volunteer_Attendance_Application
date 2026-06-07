import 'dart:typed_data';
import 'package:drift/drift.dart';
import 'package:excel/excel.dart';
import 'database.dart';


class DuplicateVolunteerException implements Exception {
  final String message;
  DuplicateVolunteerException(this.message);
  @override
  String toString() => message;
}

class UnregisteredVolunteerException implements Exception {
  final String message;
  UnregisteredVolunteerException(this.message);
  @override
  String toString() => message;
}

class PermanentVolunteerWithStats {
  final PermanentVolunteer volunteer;
  final int attendedCount;
  final int absentCount;

  PermanentVolunteerWithStats({
    required this.volunteer,
    required this.attendedCount,
    required this.absentCount,
  });
}

class AttendanceRepository {
  final AppDatabase _db;

  AttendanceRepository(this._db);

  /// Helper to get today's date formatted as YYYY-MM-DD
  String _getTodayDateString() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  /// Returns a stream of today's volunteers for reactive UI updates
  Stream<List<Volunteer>> watchTodayVolunteers() {
    final today = _getTodayDateString();
    return (_db.select(_db.volunteers)..where((t) => t.date.equals(today))).watch();
  }

  /// Get the list of today's volunteers
  Future<List<Volunteer>> getTodayVolunteers() {
    final today = _getTodayDateString();
    return (_db.select(_db.volunteers)..where((t) => t.date.equals(today))).get();
  }

  /// Returns a stream of volunteers for a specific date for reactive UI updates
  Stream<List<Volunteer>> watchVolunteersForDate(String date) {
    return (_db.select(_db.volunteers)..where((t) => t.date.equals(date))).watch();
  }

  /// Get the list of volunteers for a specific date
  Future<List<Volunteer>> getVolunteersForDate(String date) {
    return (_db.select(_db.volunteers)..where((t) => t.date.equals(date))).get();
  }

  /// Main check-in method with validation logic
  Future<void> checkInVolunteer({
    required String name,
    required bool wantsNormalTea,
    required bool wantsGreenTea,
    required bool wantsLunch,
    required DateTime arrivalTime,
    required String date,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError('Volunteer name cannot be empty.');
    }

    // 1. Validate if volunteer is permanently registered (Anti-Imposter check!)
    final isRegistered = await (_db.select(_db.permanentVolunteers)
          ..where((t) => t.name.equals(cleanName)))
        .getSingleOrNull();

    if (isRegistered == null) {
      throw UnregisteredVolunteerException(
          "'$cleanName' is not registered in the Permanent Volunteer Registry. Please register them in the Registry tab first!");
    }

    if (!isRegistered.isActive) {
      throw UnregisteredVolunteerException(
          "'$cleanName' is marked as INACTIVE (Archived). An admin must restore them in the Registry tab first!");
    }

    // 2. Duplicate check (case-insensitive for the specified date)
    // Drift automatically uses the database-level UNIQUE COLLATE NOCASE index,
    // but running a pre-check allows us to throw a custom elegant exception with a friendly message.
    final existing = await (_db.select(_db.volunteers)
          ..where((t) => t.date.equals(date) & t.name.equals(cleanName)))
        .getSingleOrNull();

    if (existing != null) {
      throw DuplicateVolunteerException("'$cleanName' is already checked in for $date!");
    }

    // 3. Insert into database
    try {
      await _db.into(_db.volunteers).insert(
            VolunteersCompanion.insert(
              name: cleanName,
              wantsNormalTea: Value(wantsNormalTea),
              wantsGreenTea: Value(wantsGreenTea),
              wantsLunch: Value(wantsLunch),
              date: date,
              arrivalTime: Value(arrivalTime),
            ),
          );
    } catch (e) {
      // In case of a race condition or direct database constraint trigger
      if (e.toString().toLowerCase().contains('unique')) {
        throw DuplicateVolunteerException("'$cleanName' is already checked in for $date!");
      }
      rethrow;
    }
  }

  /// Update volunteer food preferences
  Future<void> updateVolunteerFood({
    required int id,
    required bool wantsNormalTea,
    required bool wantsGreenTea,
    required bool wantsLunch,
  }) {
    return (_db.update(_db.volunteers)..where((t) => t.id.equals(id))).write(
      VolunteersCompanion(
        wantsNormalTea: Value(wantsNormalTea),
        wantsGreenTea: Value(wantsGreenTea),
        wantsLunch: Value(wantsLunch),
      ),
    );
  }

  /// Delete a volunteer from attendance entirely
  Future<void> deleteVolunteer(int id) {
    return (_db.delete(_db.volunteers)..where((t) => t.id.equals(id))).go();
  }

  /// Watch permanent volunteers along with their calculated attendance stats reactively
  Stream<List<PermanentVolunteerWithStats>> watchPermanentVolunteersWithStats() {
    return _db.customSelect(
      'SELECT * FROM permanent_volunteers ORDER BY name ASC',
      readsFrom: {_db.permanentVolunteers, _db.volunteers},
    ).watch().asyncMap((rows) async {
      final vList = await _db.select(_db.volunteers).get();
      final pList = rows.map((r) => _db.permanentVolunteers.map(r.data)).toList();
      
      final todayStr = _getTodayDateString();
      DateTime? todayDate;
      try {
        todayDate = DateTime.parse(todayStr);
      } catch (_) {}

      DateTime? parseDate(String? s) {
        if (s == null) return null;
        try {
          return DateTime.parse(s.trim());
        } catch (_) {
          return null;
        }
      }

      final allDates = vList.map((v) => v.date).toSet();

      return pList.map((p) {
        final volunteerCheckIns = vList
            .where((v) => v.name.toLowerCase() == p.name.toLowerCase())
            .toList();

        final attendedDates = volunteerCheckIns.map((v) => v.date).toSet();
        final attendedCount = attendedDates.length;

        // Calculate effective start date (on or after which we count absences)
        DateTime startDate = DateTime(p.createdAt.year, p.createdAt.month, p.createdAt.day);
        if (p.serviceStartDate != null && p.serviceStartDate!.isNotEmpty) {
          final parsedStart = parseDate(p.serviceStartDate);
          if (parsedStart != null) {
            startDate = parsedStart;
          }
        }

        // Count sessions for absence:
        // 1. Must be on or after the volunteer's effective start date.
        // 2. Must be strictly before today (to not count today's active session as an absence).
        final validAbsenceDates = allDates.where((dateStr) {
          final date = parseDate(dateStr);
          if (date == null) return false;

          final isOnOrAfterStart = date.isAfter(startDate) ||
              (date.year == startDate.year && date.month == startDate.month && date.day == startDate.day);
          
          final isBeforeToday = todayDate == null || date.isBefore(todayDate);

          return isOnOrAfterStart && isBeforeToday;
        }).toSet();

        return PermanentVolunteerWithStats(
          volunteer: p,
          attendedCount: attendedCount,
          absentCount: 0,
        );
      }).toList();
    });
  }

  /// Register a volunteer in the permanent master list with full profile fields
  Future<void> registerPermanentVolunteer({
    required String name,
    String? gender,
    String? age,
    String? center,
    String? family,
    String? phone,
    String? shirtSize,
    String? participantType,
    String? serviceStartDate,
    String? dob,
    String? location,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError('Volunteer name cannot be empty.');
    }

    final existing = await (_db.select(_db.permanentVolunteers)
          ..where((t) => t.name.equals(cleanName)))
        .getSingleOrNull();

    if (existing != null) {
      throw DuplicateVolunteerException("'$cleanName' is already in the Permanent Registry.");
    }

    await _db.into(_db.permanentVolunteers).insert(
          PermanentVolunteersCompanion.insert(
            name: cleanName,
            createdAt: Value(DateTime.now()),
            isActive: const Value(true),
            gender: Value(gender),
            age: Value(age),
            center: Value(center),
            family: Value(family),
            phone: Value(phone),
            shirtSize: Value(shirtSize),
            participantType: Value(participantType),
            serviceStartDate: Value(serviceStartDate),
            dob: Value(dob),
            location: Value(location),
          ),
        );
  }

  /// Update an existing permanent volunteer's profile details
  Future<void> updatePermanentVolunteer({
    required int id,
    required String name,
    String? gender,
    String? age,
    String? center,
    String? family,
    String? phone,
    String? shirtSize,
    String? participantType,
    String? serviceStartDate,
    String? dob,
    String? location,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError('Volunteer name cannot be empty.');
    }
    
    // Check if name is taken by another record case-insensitively
    final existing = await (_db.select(_db.permanentVolunteers)
          ..where((t) => t.name.equals(cleanName) & t.id.equals(id).not()))
        .getSingleOrNull();
    if (existing != null) {
      throw DuplicateVolunteerException("'$cleanName' is already taken by another volunteer.");
    }

    // Get the old record to retrieve the current family name
    final oldRecord = await (_db.select(_db.permanentVolunteers)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    final oldFamily = oldRecord?.family;

    await (_db.update(_db.permanentVolunteers)..where((t) => t.id.equals(id))).write(
      PermanentVolunteersCompanion(
        name: Value(cleanName),
        gender: Value(gender),
        age: Value(age),
        center: Value(center),
        family: Value(family),
        phone: Value(phone),
        shirtSize: Value(shirtSize),
        participantType: Value(participantType),
        serviceStartDate: Value(serviceStartDate),
        dob: Value(dob),
        location: Value(location),
      ),
    );

    // If the family name changed, update all other members with the same old family name
    if (oldFamily != null &&
        oldFamily.trim().isNotEmpty &&
        family != null &&
        family.trim() != oldFamily.trim()) {
      await (_db.update(_db.permanentVolunteers)
            ..where((t) => t.family.equals(oldFamily.trim())))
          .write(PermanentVolunteersCompanion(family: Value(family.trim())));
    }
  }

  /// Helper to safely get string value from an Excel cell
  String? _getCellValue(Data? cell) {
    if (cell == null || cell.value == null) return null;
    return cell.value.toString().trim();
  }

  /// Helper to convert a dynamic value to CellValue
  CellValue? _toCellValue(dynamic val) {
    if (val == null) return null;
    if (val is int) return IntCellValue(val);
    if (val is double) return DoubleCellValue(val);
    if (val is bool) return BoolCellValue(val);
    return TextCellValue(val.toString());
  }

  /// Import volunteers from an Excel spreadsheet bytes
  Future<int> importRegistryFromExcel(Uint8List fileBytes) async {
    final excel = Excel.decodeBytes(fileBytes);
    int importCount = 0;

    for (var table in excel.tables.keys) {
      final sheet = excel.tables[table];
      if (sheet == null || sheet.maxRows < 2) continue;

      final headers = sheet.rows.first;
      int nameIdx = -1;
      int genderIdx = -1;
      int ageIdx = -1;
      int centerIdx = -1;
      int familyIdx = -1;
      int phoneIdx = -1;
      int shirtIdx = -1;
      int typeIdx = -1;
      int startDateIdx = -1;
      int dobIdx = -1;
      int locationIdx = -1;

      for (int i = 0; i < headers.length; i++) {
        final cellText = _getCellValue(headers[i])?.toLowerCase().replaceAll(' ', '') ?? '';
        if (cellText == 'volunteername' || cellText == 'name') {
          nameIdx = i;
        } else if (cellText == 'gender') {
          genderIdx = i;
        } else if (cellText == 'age') {
          ageIdx = i;
        } else if (cellText == 'center') {
          centerIdx = i;
        } else if (cellText == 'family') {
          familyIdx = i;
        } else if (cellText == 'phonenumber' || cellText == 'phone' || cellText == 'mobilenumber' || cellText == 'mobile') {
          phoneIdx = i;
        } else if (cellText == 'shirtsize') {
          shirtIdx = i;
        } else if (cellText == 'participanttype') {
          typeIdx = i;
        } else if (cellText == 'servicestartdate') {
          startDateIdx = i;
        } else if (cellText == 'dob' || cellText == 'dateofbirth') {
          dobIdx = i;
        } else if (cellText == 'location' || cellText == 'address') {
          locationIdx = i;
        }
      }

      if (nameIdx == -1) {
        throw ArgumentError("Could not find 'Volunteer Name' or 'Name' column in sheet '$table'.");
      }

      for (int r = 1; r < sheet.maxRows; r++) {
        final row = sheet.rows[r];
        if (row.length <= nameIdx) continue;

        final nameVal = _getCellValue(row[nameIdx]);
        if (nameVal == null || nameVal.trim().isEmpty) continue;

        final name = nameVal.trim();
        final gender = genderIdx != -1 && genderIdx < row.length ? _getCellValue(row[genderIdx]) : null;
        final age = ageIdx != -1 && ageIdx < row.length ? _getCellValue(row[ageIdx]) : null;
        final center = centerIdx != -1 && centerIdx < row.length ? _getCellValue(row[centerIdx]) : null;
        final family = familyIdx != -1 && familyIdx < row.length ? _getCellValue(row[familyIdx]) : null;
        final phone = phoneIdx != -1 && phoneIdx < row.length ? _getCellValue(row[phoneIdx]) : null;
        final shirtSize = shirtIdx != -1 && shirtIdx < row.length ? _getCellValue(row[shirtIdx]) : null;
        final type = typeIdx != -1 && typeIdx < row.length ? _getCellValue(row[typeIdx]) : null;
        final startDate = startDateIdx != -1 && startDateIdx < row.length ? _getCellValue(row[startDateIdx]) : null;
        final dob = dobIdx != -1 && dobIdx < row.length ? _getCellValue(row[dobIdx]) : null;
        final location = locationIdx != -1 && locationIdx < row.length ? _getCellValue(row[locationIdx]) : null;

        final existing = await (_db.select(_db.permanentVolunteers)
              ..where((t) => t.name.equals(name)))
            .getSingleOrNull();

        if (existing == null) {
          await _db.into(_db.permanentVolunteers).insert(
                PermanentVolunteersCompanion.insert(
                  name: name,
                  gender: Value(gender),
                  age: Value(age),
                  center: Value(center),
                  family: Value(family),
                  phone: Value(phone),
                  shirtSize: Value(shirtSize),
                  participantType: Value(type),
                  serviceStartDate: Value(startDate),
                  dob: Value(dob),
                  location: Value(location),
                  createdAt: Value(DateTime.now()),
                  isActive: const Value(true),
                ),
              );
          importCount++;
        } else {
          await (_db.update(_db.permanentVolunteers)..where((t) => t.id.equals(existing.id))).write(
            PermanentVolunteersCompanion(
              gender: Value(gender ?? existing.gender),
              age: Value(age ?? existing.age),
              center: Value(center ?? existing.center),
              family: Value(family ?? existing.family),
              phone: Value(phone ?? existing.phone),
              shirtSize: Value(shirtSize ?? existing.shirtSize),
              participantType: Value(type ?? existing.participantType),
              serviceStartDate: Value(startDate ?? existing.serviceStartDate),
              dob: Value(dob ?? existing.dob),
              location: Value(location ?? existing.location),
              isActive: const Value(true), // reactivate if archived
            ),
          );
        }
      }
    }
    return importCount;
  }

  /// Export all permanent volunteers and their attendance stats to Excel bytes
  Future<Uint8List> exportRegistryToExcel() async {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
    excel.rename(defaultSheet, 'Attendance Report');
    final Sheet sheet = excel['Attendance Report'];

    final headers = [
      'S.No',
      'Volunteer Name',
      'Gender',
      'Age',
      'Center',
      'Family',
      'Phone Number',
      'Shirt Size',
      'Participant Type',
      'Service start Date',
      'Dob',
      'Location',
      'Status',
      'First Checked In',
      'Last Checked In',
      'Total Days Attended'
    ];

    sheet.appendRow(headers.map((h) => _toCellValue(h)).toList());

    final pVolunteers = await _db.select(_db.permanentVolunteers).get();
    final allAttendance = await _db.select(_db.volunteers).get();

    int serialNumber = 1;
    for (var p in pVolunteers) {
      final checkIns = allAttendance
          .where((v) => v.name.toLowerCase() == p.name.toLowerCase())
          .toList();

      checkIns.sort((a, b) => a.arrivalTime.compareTo(b.arrivalTime));

      final totalDays = checkIns.map((v) => v.date).toSet().length;
      final firstCheckIn = checkIns.isNotEmpty ? checkIns.first.date : 'Never';
      final lastCheckIn = checkIns.isNotEmpty ? checkIns.last.date : 'Never';

      String status = 'Never Attended';
      if (!p.isActive) {
        status = 'Archived';
      } else if (checkIns.isNotEmpty) {
        status = 'Active';
      }

      final row = [
        serialNumber++,
        p.name,
        p.gender ?? '',
        p.age ?? '',
        p.center ?? '',
        p.family ?? '',
        p.phone ?? '',
        p.shirtSize ?? '',
        p.participantType ?? '',
        p.serviceStartDate ?? '',
        p.dob ?? '',
        p.location ?? '',
        status,
        firstCheckIn,
        lastCheckIn,
        totalDays,
      ];

      sheet.appendRow(row.map((val) => _toCellValue(val)).toList());
    }

    final bytes = excel.encode();
    return Uint8List.fromList(bytes ?? []);
  }

  /// Delete a volunteer permanently from the registry and delete all their history
  Future<void> deletePermanentVolunteer(int permanentId, String name) async {
    // 1. Delete from Permanent Registry
    await (_db.delete(_db.permanentVolunteers)..where((t) => t.id.equals(permanentId))).go();

    // 2. Delete all their historical check-ins from daily attendance (case-insensitively)
    await (_db.delete(_db.volunteers)..where((t) => t.name.equals(name))).go();
  }

  /// Soft-delete (archive) a permanent volunteer to block new check-ins but keep history
  Future<void> archivePermanentVolunteer(int permanentId) {
    return (_db.update(_db.permanentVolunteers)..where((t) => t.id.equals(permanentId))).write(
      const PermanentVolunteersCompanion(isActive: Value(false)),
    );
  }

  /// Restore (unarchive) an archived volunteer
  Future<void> restorePermanentVolunteer(int permanentId) {
    return (_db.update(_db.permanentVolunteers)..where((t) => t.id.equals(permanentId))).write(
      const PermanentVolunteersCompanion(isActive: Value(true)),
    );
  }

  /// Watch active permanent volunteers reactively
  Stream<List<PermanentVolunteer>> watchActivePermanentVolunteers() {
    return (_db.select(_db.permanentVolunteers)..where((t) => t.isActive.equals(true))).watch();
  }

  /// Get active permanent volunteers list
  Future<List<PermanentVolunteer>> getActivePermanentVolunteers() {
    return (_db.select(_db.permanentVolunteers)..where((t) => t.isActive.equals(true))).get();
  }
}
