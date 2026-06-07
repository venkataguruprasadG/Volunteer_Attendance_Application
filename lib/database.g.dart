// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $VolunteersTable extends Volunteers
    with TableInfo<$VolunteersTable, Volunteer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VolunteersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'UNIQUE COLLATE NOCASE NOT NULL',
  );
  static const VerificationMeta _arrivalTimeMeta = const VerificationMeta(
    'arrivalTime',
  );
  @override
  late final GeneratedColumn<DateTime> arrivalTime = GeneratedColumn<DateTime>(
    'arrival_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _wantsNormalTeaMeta = const VerificationMeta(
    'wantsNormalTea',
  );
  @override
  late final GeneratedColumn<bool> wantsNormalTea = GeneratedColumn<bool>(
    'wants_normal_tea',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("wants_normal_tea" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _wantsGreenTeaMeta = const VerificationMeta(
    'wantsGreenTea',
  );
  @override
  late final GeneratedColumn<bool> wantsGreenTea = GeneratedColumn<bool>(
    'wants_green_tea',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("wants_green_tea" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _wantsLunchMeta = const VerificationMeta(
    'wantsLunch',
  );
  @override
  late final GeneratedColumn<bool> wantsLunch = GeneratedColumn<bool>(
    'wants_lunch',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("wants_lunch" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    arrivalTime,
    wantsNormalTea,
    wantsGreenTea,
    wantsLunch,
    date,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'volunteers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Volunteer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('arrival_time')) {
      context.handle(
        _arrivalTimeMeta,
        arrivalTime.isAcceptableOrUnknown(
          data['arrival_time']!,
          _arrivalTimeMeta,
        ),
      );
    }
    if (data.containsKey('wants_normal_tea')) {
      context.handle(
        _wantsNormalTeaMeta,
        wantsNormalTea.isAcceptableOrUnknown(
          data['wants_normal_tea']!,
          _wantsNormalTeaMeta,
        ),
      );
    }
    if (data.containsKey('wants_green_tea')) {
      context.handle(
        _wantsGreenTeaMeta,
        wantsGreenTea.isAcceptableOrUnknown(
          data['wants_green_tea']!,
          _wantsGreenTeaMeta,
        ),
      );
    }
    if (data.containsKey('wants_lunch')) {
      context.handle(
        _wantsLunchMeta,
        wantsLunch.isAcceptableOrUnknown(data['wants_lunch']!, _wantsLunchMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Volunteer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Volunteer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      arrivalTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}arrival_time'],
      )!,
      wantsNormalTea: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}wants_normal_tea'],
      )!,
      wantsGreenTea: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}wants_green_tea'],
      )!,
      wantsLunch: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}wants_lunch'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $VolunteersTable createAlias(String alias) {
    return $VolunteersTable(attachedDatabase, alias);
  }
}

class Volunteer extends DataClass implements Insertable<Volunteer> {
  final int id;
  final String name;
  final DateTime arrivalTime;
  final bool wantsNormalTea;
  final bool wantsGreenTea;
  final bool wantsLunch;
  final String date;
  const Volunteer({
    required this.id,
    required this.name,
    required this.arrivalTime,
    required this.wantsNormalTea,
    required this.wantsGreenTea,
    required this.wantsLunch,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['arrival_time'] = Variable<DateTime>(arrivalTime);
    map['wants_normal_tea'] = Variable<bool>(wantsNormalTea);
    map['wants_green_tea'] = Variable<bool>(wantsGreenTea);
    map['wants_lunch'] = Variable<bool>(wantsLunch);
    map['date'] = Variable<String>(date);
    return map;
  }

  VolunteersCompanion toCompanion(bool nullToAbsent) {
    return VolunteersCompanion(
      id: Value(id),
      name: Value(name),
      arrivalTime: Value(arrivalTime),
      wantsNormalTea: Value(wantsNormalTea),
      wantsGreenTea: Value(wantsGreenTea),
      wantsLunch: Value(wantsLunch),
      date: Value(date),
    );
  }

  factory Volunteer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Volunteer(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      arrivalTime: serializer.fromJson<DateTime>(json['arrivalTime']),
      wantsNormalTea: serializer.fromJson<bool>(json['wantsNormalTea']),
      wantsGreenTea: serializer.fromJson<bool>(json['wantsGreenTea']),
      wantsLunch: serializer.fromJson<bool>(json['wantsLunch']),
      date: serializer.fromJson<String>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'arrivalTime': serializer.toJson<DateTime>(arrivalTime),
      'wantsNormalTea': serializer.toJson<bool>(wantsNormalTea),
      'wantsGreenTea': serializer.toJson<bool>(wantsGreenTea),
      'wantsLunch': serializer.toJson<bool>(wantsLunch),
      'date': serializer.toJson<String>(date),
    };
  }

  Volunteer copyWith({
    int? id,
    String? name,
    DateTime? arrivalTime,
    bool? wantsNormalTea,
    bool? wantsGreenTea,
    bool? wantsLunch,
    String? date,
  }) => Volunteer(
    id: id ?? this.id,
    name: name ?? this.name,
    arrivalTime: arrivalTime ?? this.arrivalTime,
    wantsNormalTea: wantsNormalTea ?? this.wantsNormalTea,
    wantsGreenTea: wantsGreenTea ?? this.wantsGreenTea,
    wantsLunch: wantsLunch ?? this.wantsLunch,
    date: date ?? this.date,
  );
  Volunteer copyWithCompanion(VolunteersCompanion data) {
    return Volunteer(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      arrivalTime: data.arrivalTime.present
          ? data.arrivalTime.value
          : this.arrivalTime,
      wantsNormalTea: data.wantsNormalTea.present
          ? data.wantsNormalTea.value
          : this.wantsNormalTea,
      wantsGreenTea: data.wantsGreenTea.present
          ? data.wantsGreenTea.value
          : this.wantsGreenTea,
      wantsLunch: data.wantsLunch.present
          ? data.wantsLunch.value
          : this.wantsLunch,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Volunteer(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('arrivalTime: $arrivalTime, ')
          ..write('wantsNormalTea: $wantsNormalTea, ')
          ..write('wantsGreenTea: $wantsGreenTea, ')
          ..write('wantsLunch: $wantsLunch, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    arrivalTime,
    wantsNormalTea,
    wantsGreenTea,
    wantsLunch,
    date,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Volunteer &&
          other.id == this.id &&
          other.name == this.name &&
          other.arrivalTime == this.arrivalTime &&
          other.wantsNormalTea == this.wantsNormalTea &&
          other.wantsGreenTea == this.wantsGreenTea &&
          other.wantsLunch == this.wantsLunch &&
          other.date == this.date);
}

class VolunteersCompanion extends UpdateCompanion<Volunteer> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> arrivalTime;
  final Value<bool> wantsNormalTea;
  final Value<bool> wantsGreenTea;
  final Value<bool> wantsLunch;
  final Value<String> date;
  const VolunteersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.arrivalTime = const Value.absent(),
    this.wantsNormalTea = const Value.absent(),
    this.wantsGreenTea = const Value.absent(),
    this.wantsLunch = const Value.absent(),
    this.date = const Value.absent(),
  });
  VolunteersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.arrivalTime = const Value.absent(),
    this.wantsNormalTea = const Value.absent(),
    this.wantsGreenTea = const Value.absent(),
    this.wantsLunch = const Value.absent(),
    required String date,
  }) : name = Value(name),
       date = Value(date);
  static Insertable<Volunteer> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? arrivalTime,
    Expression<bool>? wantsNormalTea,
    Expression<bool>? wantsGreenTea,
    Expression<bool>? wantsLunch,
    Expression<String>? date,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (arrivalTime != null) 'arrival_time': arrivalTime,
      if (wantsNormalTea != null) 'wants_normal_tea': wantsNormalTea,
      if (wantsGreenTea != null) 'wants_green_tea': wantsGreenTea,
      if (wantsLunch != null) 'wants_lunch': wantsLunch,
      if (date != null) 'date': date,
    });
  }

  VolunteersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? arrivalTime,
    Value<bool>? wantsNormalTea,
    Value<bool>? wantsGreenTea,
    Value<bool>? wantsLunch,
    Value<String>? date,
  }) {
    return VolunteersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      wantsNormalTea: wantsNormalTea ?? this.wantsNormalTea,
      wantsGreenTea: wantsGreenTea ?? this.wantsGreenTea,
      wantsLunch: wantsLunch ?? this.wantsLunch,
      date: date ?? this.date,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (arrivalTime.present) {
      map['arrival_time'] = Variable<DateTime>(arrivalTime.value);
    }
    if (wantsNormalTea.present) {
      map['wants_normal_tea'] = Variable<bool>(wantsNormalTea.value);
    }
    if (wantsGreenTea.present) {
      map['wants_green_tea'] = Variable<bool>(wantsGreenTea.value);
    }
    if (wantsLunch.present) {
      map['wants_lunch'] = Variable<bool>(wantsLunch.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VolunteersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('arrivalTime: $arrivalTime, ')
          ..write('wantsNormalTea: $wantsNormalTea, ')
          ..write('wantsGreenTea: $wantsGreenTea, ')
          ..write('wantsLunch: $wantsLunch, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }
}

class $PermanentVolunteersTable extends PermanentVolunteers
    with TableInfo<$PermanentVolunteersTable, PermanentVolunteer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PermanentVolunteersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'UNIQUE COLLATE NOCASE NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<String> age = GeneratedColumn<String>(
    'age',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _centerMeta = const VerificationMeta('center');
  @override
  late final GeneratedColumn<String> center = GeneratedColumn<String>(
    'center',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _familyMeta = const VerificationMeta('family');
  @override
  late final GeneratedColumn<String> family = GeneratedColumn<String>(
    'family',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shirtSizeMeta = const VerificationMeta(
    'shirtSize',
  );
  @override
  late final GeneratedColumn<String> shirtSize = GeneratedColumn<String>(
    'shirt_size',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _participantTypeMeta = const VerificationMeta(
    'participantType',
  );
  @override
  late final GeneratedColumn<String> participantType = GeneratedColumn<String>(
    'participant_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serviceStartDateMeta = const VerificationMeta(
    'serviceStartDate',
  );
  @override
  late final GeneratedColumn<String> serviceStartDate = GeneratedColumn<String>(
    'service_start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dobMeta = const VerificationMeta('dob');
  @override
  late final GeneratedColumn<String> dob = GeneratedColumn<String>(
    'dob',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    createdAt,
    isActive,
    gender,
    age,
    center,
    family,
    phone,
    shirtSize,
    participantType,
    serviceStartDate,
    dob,
    location,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'permanent_volunteers';
  @override
  VerificationContext validateIntegrity(
    Insertable<PermanentVolunteer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    }
    if (data.containsKey('center')) {
      context.handle(
        _centerMeta,
        center.isAcceptableOrUnknown(data['center']!, _centerMeta),
      );
    }
    if (data.containsKey('family')) {
      context.handle(
        _familyMeta,
        family.isAcceptableOrUnknown(data['family']!, _familyMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('shirt_size')) {
      context.handle(
        _shirtSizeMeta,
        shirtSize.isAcceptableOrUnknown(data['shirt_size']!, _shirtSizeMeta),
      );
    }
    if (data.containsKey('participant_type')) {
      context.handle(
        _participantTypeMeta,
        participantType.isAcceptableOrUnknown(
          data['participant_type']!,
          _participantTypeMeta,
        ),
      );
    }
    if (data.containsKey('service_start_date')) {
      context.handle(
        _serviceStartDateMeta,
        serviceStartDate.isAcceptableOrUnknown(
          data['service_start_date']!,
          _serviceStartDateMeta,
        ),
      );
    }
    if (data.containsKey('dob')) {
      context.handle(
        _dobMeta,
        dob.isAcceptableOrUnknown(data['dob']!, _dobMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PermanentVolunteer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PermanentVolunteer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}age'],
      ),
      center: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}center'],
      ),
      family: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      shirtSize: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shirt_size'],
      ),
      participantType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}participant_type'],
      ),
      serviceStartDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_start_date'],
      ),
      dob: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dob'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
    );
  }

  @override
  $PermanentVolunteersTable createAlias(String alias) {
    return $PermanentVolunteersTable(attachedDatabase, alias);
  }
}

class PermanentVolunteer extends DataClass
    implements Insertable<PermanentVolunteer> {
  final int id;
  final String name;
  final DateTime createdAt;
  final bool isActive;
  final String? gender;
  final String? age;
  final String? center;
  final String? family;
  final String? phone;
  final String? shirtSize;
  final String? participantType;
  final String? serviceStartDate;
  final String? dob;
  final String? location;
  const PermanentVolunteer({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.isActive,
    this.gender,
    this.age,
    this.center,
    this.family,
    this.phone,
    this.shirtSize,
    this.participantType,
    this.serviceStartDate,
    this.dob,
    this.location,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || age != null) {
      map['age'] = Variable<String>(age);
    }
    if (!nullToAbsent || center != null) {
      map['center'] = Variable<String>(center);
    }
    if (!nullToAbsent || family != null) {
      map['family'] = Variable<String>(family);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || shirtSize != null) {
      map['shirt_size'] = Variable<String>(shirtSize);
    }
    if (!nullToAbsent || participantType != null) {
      map['participant_type'] = Variable<String>(participantType);
    }
    if (!nullToAbsent || serviceStartDate != null) {
      map['service_start_date'] = Variable<String>(serviceStartDate);
    }
    if (!nullToAbsent || dob != null) {
      map['dob'] = Variable<String>(dob);
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    return map;
  }

  PermanentVolunteersCompanion toCompanion(bool nullToAbsent) {
    return PermanentVolunteersCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      isActive: Value(isActive),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      age: age == null && nullToAbsent ? const Value.absent() : Value(age),
      center: center == null && nullToAbsent
          ? const Value.absent()
          : Value(center),
      family: family == null && nullToAbsent
          ? const Value.absent()
          : Value(family),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      shirtSize: shirtSize == null && nullToAbsent
          ? const Value.absent()
          : Value(shirtSize),
      participantType: participantType == null && nullToAbsent
          ? const Value.absent()
          : Value(participantType),
      serviceStartDate: serviceStartDate == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceStartDate),
      dob: dob == null && nullToAbsent ? const Value.absent() : Value(dob),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
    );
  }

  factory PermanentVolunteer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PermanentVolunteer(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      gender: serializer.fromJson<String?>(json['gender']),
      age: serializer.fromJson<String?>(json['age']),
      center: serializer.fromJson<String?>(json['center']),
      family: serializer.fromJson<String?>(json['family']),
      phone: serializer.fromJson<String?>(json['phone']),
      shirtSize: serializer.fromJson<String?>(json['shirtSize']),
      participantType: serializer.fromJson<String?>(json['participantType']),
      serviceStartDate: serializer.fromJson<String?>(json['serviceStartDate']),
      dob: serializer.fromJson<String?>(json['dob']),
      location: serializer.fromJson<String?>(json['location']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isActive': serializer.toJson<bool>(isActive),
      'gender': serializer.toJson<String?>(gender),
      'age': serializer.toJson<String?>(age),
      'center': serializer.toJson<String?>(center),
      'family': serializer.toJson<String?>(family),
      'phone': serializer.toJson<String?>(phone),
      'shirtSize': serializer.toJson<String?>(shirtSize),
      'participantType': serializer.toJson<String?>(participantType),
      'serviceStartDate': serializer.toJson<String?>(serviceStartDate),
      'dob': serializer.toJson<String?>(dob),
      'location': serializer.toJson<String?>(location),
    };
  }

  PermanentVolunteer copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    bool? isActive,
    Value<String?> gender = const Value.absent(),
    Value<String?> age = const Value.absent(),
    Value<String?> center = const Value.absent(),
    Value<String?> family = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> shirtSize = const Value.absent(),
    Value<String?> participantType = const Value.absent(),
    Value<String?> serviceStartDate = const Value.absent(),
    Value<String?> dob = const Value.absent(),
    Value<String?> location = const Value.absent(),
  }) => PermanentVolunteer(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    isActive: isActive ?? this.isActive,
    gender: gender.present ? gender.value : this.gender,
    age: age.present ? age.value : this.age,
    center: center.present ? center.value : this.center,
    family: family.present ? family.value : this.family,
    phone: phone.present ? phone.value : this.phone,
    shirtSize: shirtSize.present ? shirtSize.value : this.shirtSize,
    participantType: participantType.present
        ? participantType.value
        : this.participantType,
    serviceStartDate: serviceStartDate.present
        ? serviceStartDate.value
        : this.serviceStartDate,
    dob: dob.present ? dob.value : this.dob,
    location: location.present ? location.value : this.location,
  );
  PermanentVolunteer copyWithCompanion(PermanentVolunteersCompanion data) {
    return PermanentVolunteer(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      gender: data.gender.present ? data.gender.value : this.gender,
      age: data.age.present ? data.age.value : this.age,
      center: data.center.present ? data.center.value : this.center,
      family: data.family.present ? data.family.value : this.family,
      phone: data.phone.present ? data.phone.value : this.phone,
      shirtSize: data.shirtSize.present ? data.shirtSize.value : this.shirtSize,
      participantType: data.participantType.present
          ? data.participantType.value
          : this.participantType,
      serviceStartDate: data.serviceStartDate.present
          ? data.serviceStartDate.value
          : this.serviceStartDate,
      dob: data.dob.present ? data.dob.value : this.dob,
      location: data.location.present ? data.location.value : this.location,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PermanentVolunteer(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('isActive: $isActive, ')
          ..write('gender: $gender, ')
          ..write('age: $age, ')
          ..write('center: $center, ')
          ..write('family: $family, ')
          ..write('phone: $phone, ')
          ..write('shirtSize: $shirtSize, ')
          ..write('participantType: $participantType, ')
          ..write('serviceStartDate: $serviceStartDate, ')
          ..write('dob: $dob, ')
          ..write('location: $location')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    createdAt,
    isActive,
    gender,
    age,
    center,
    family,
    phone,
    shirtSize,
    participantType,
    serviceStartDate,
    dob,
    location,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PermanentVolunteer &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.isActive == this.isActive &&
          other.gender == this.gender &&
          other.age == this.age &&
          other.center == this.center &&
          other.family == this.family &&
          other.phone == this.phone &&
          other.shirtSize == this.shirtSize &&
          other.participantType == this.participantType &&
          other.serviceStartDate == this.serviceStartDate &&
          other.dob == this.dob &&
          other.location == this.location);
}

class PermanentVolunteersCompanion extends UpdateCompanion<PermanentVolunteer> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<bool> isActive;
  final Value<String?> gender;
  final Value<String?> age;
  final Value<String?> center;
  final Value<String?> family;
  final Value<String?> phone;
  final Value<String?> shirtSize;
  final Value<String?> participantType;
  final Value<String?> serviceStartDate;
  final Value<String?> dob;
  final Value<String?> location;
  const PermanentVolunteersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.gender = const Value.absent(),
    this.age = const Value.absent(),
    this.center = const Value.absent(),
    this.family = const Value.absent(),
    this.phone = const Value.absent(),
    this.shirtSize = const Value.absent(),
    this.participantType = const Value.absent(),
    this.serviceStartDate = const Value.absent(),
    this.dob = const Value.absent(),
    this.location = const Value.absent(),
  });
  PermanentVolunteersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.createdAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.gender = const Value.absent(),
    this.age = const Value.absent(),
    this.center = const Value.absent(),
    this.family = const Value.absent(),
    this.phone = const Value.absent(),
    this.shirtSize = const Value.absent(),
    this.participantType = const Value.absent(),
    this.serviceStartDate = const Value.absent(),
    this.dob = const Value.absent(),
    this.location = const Value.absent(),
  }) : name = Value(name);
  static Insertable<PermanentVolunteer> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<bool>? isActive,
    Expression<String>? gender,
    Expression<String>? age,
    Expression<String>? center,
    Expression<String>? family,
    Expression<String>? phone,
    Expression<String>? shirtSize,
    Expression<String>? participantType,
    Expression<String>? serviceStartDate,
    Expression<String>? dob,
    Expression<String>? location,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (isActive != null) 'is_active': isActive,
      if (gender != null) 'gender': gender,
      if (age != null) 'age': age,
      if (center != null) 'center': center,
      if (family != null) 'family': family,
      if (phone != null) 'phone': phone,
      if (shirtSize != null) 'shirt_size': shirtSize,
      if (participantType != null) 'participant_type': participantType,
      if (serviceStartDate != null) 'service_start_date': serviceStartDate,
      if (dob != null) 'dob': dob,
      if (location != null) 'location': location,
    });
  }

  PermanentVolunteersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<bool>? isActive,
    Value<String?>? gender,
    Value<String?>? age,
    Value<String?>? center,
    Value<String?>? family,
    Value<String?>? phone,
    Value<String?>? shirtSize,
    Value<String?>? participantType,
    Value<String?>? serviceStartDate,
    Value<String?>? dob,
    Value<String?>? location,
  }) {
    return PermanentVolunteersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      center: center ?? this.center,
      family: family ?? this.family,
      phone: phone ?? this.phone,
      shirtSize: shirtSize ?? this.shirtSize,
      participantType: participantType ?? this.participantType,
      serviceStartDate: serviceStartDate ?? this.serviceStartDate,
      dob: dob ?? this.dob,
      location: location ?? this.location,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (age.present) {
      map['age'] = Variable<String>(age.value);
    }
    if (center.present) {
      map['center'] = Variable<String>(center.value);
    }
    if (family.present) {
      map['family'] = Variable<String>(family.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (shirtSize.present) {
      map['shirt_size'] = Variable<String>(shirtSize.value);
    }
    if (participantType.present) {
      map['participant_type'] = Variable<String>(participantType.value);
    }
    if (serviceStartDate.present) {
      map['service_start_date'] = Variable<String>(serviceStartDate.value);
    }
    if (dob.present) {
      map['dob'] = Variable<String>(dob.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PermanentVolunteersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('isActive: $isActive, ')
          ..write('gender: $gender, ')
          ..write('age: $age, ')
          ..write('center: $center, ')
          ..write('family: $family, ')
          ..write('phone: $phone, ')
          ..write('shirtSize: $shirtSize, ')
          ..write('participantType: $participantType, ')
          ..write('serviceStartDate: $serviceStartDate, ')
          ..write('dob: $dob, ')
          ..write('location: $location')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VolunteersTable volunteers = $VolunteersTable(this);
  late final $PermanentVolunteersTable permanentVolunteers =
      $PermanentVolunteersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    volunteers,
    permanentVolunteers,
  ];
}

typedef $$VolunteersTableCreateCompanionBuilder =
    VolunteersCompanion Function({
      Value<int> id,
      required String name,
      Value<DateTime> arrivalTime,
      Value<bool> wantsNormalTea,
      Value<bool> wantsGreenTea,
      Value<bool> wantsLunch,
      required String date,
    });
typedef $$VolunteersTableUpdateCompanionBuilder =
    VolunteersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime> arrivalTime,
      Value<bool> wantsNormalTea,
      Value<bool> wantsGreenTea,
      Value<bool> wantsLunch,
      Value<String> date,
    });

class $$VolunteersTableFilterComposer
    extends Composer<_$AppDatabase, $VolunteersTable> {
  $$VolunteersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get arrivalTime => $composableBuilder(
    column: $table.arrivalTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wantsNormalTea => $composableBuilder(
    column: $table.wantsNormalTea,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wantsGreenTea => $composableBuilder(
    column: $table.wantsGreenTea,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wantsLunch => $composableBuilder(
    column: $table.wantsLunch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VolunteersTableOrderingComposer
    extends Composer<_$AppDatabase, $VolunteersTable> {
  $$VolunteersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get arrivalTime => $composableBuilder(
    column: $table.arrivalTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wantsNormalTea => $composableBuilder(
    column: $table.wantsNormalTea,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wantsGreenTea => $composableBuilder(
    column: $table.wantsGreenTea,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wantsLunch => $composableBuilder(
    column: $table.wantsLunch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VolunteersTableAnnotationComposer
    extends Composer<_$AppDatabase, $VolunteersTable> {
  $$VolunteersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get arrivalTime => $composableBuilder(
    column: $table.arrivalTime,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wantsNormalTea => $composableBuilder(
    column: $table.wantsNormalTea,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wantsGreenTea => $composableBuilder(
    column: $table.wantsGreenTea,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wantsLunch => $composableBuilder(
    column: $table.wantsLunch,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);
}

class $$VolunteersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VolunteersTable,
          Volunteer,
          $$VolunteersTableFilterComposer,
          $$VolunteersTableOrderingComposer,
          $$VolunteersTableAnnotationComposer,
          $$VolunteersTableCreateCompanionBuilder,
          $$VolunteersTableUpdateCompanionBuilder,
          (
            Volunteer,
            BaseReferences<_$AppDatabase, $VolunteersTable, Volunteer>,
          ),
          Volunteer,
          PrefetchHooks Function()
        > {
  $$VolunteersTableTableManager(_$AppDatabase db, $VolunteersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VolunteersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VolunteersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VolunteersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> arrivalTime = const Value.absent(),
                Value<bool> wantsNormalTea = const Value.absent(),
                Value<bool> wantsGreenTea = const Value.absent(),
                Value<bool> wantsLunch = const Value.absent(),
                Value<String> date = const Value.absent(),
              }) => VolunteersCompanion(
                id: id,
                name: name,
                arrivalTime: arrivalTime,
                wantsNormalTea: wantsNormalTea,
                wantsGreenTea: wantsGreenTea,
                wantsLunch: wantsLunch,
                date: date,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<DateTime> arrivalTime = const Value.absent(),
                Value<bool> wantsNormalTea = const Value.absent(),
                Value<bool> wantsGreenTea = const Value.absent(),
                Value<bool> wantsLunch = const Value.absent(),
                required String date,
              }) => VolunteersCompanion.insert(
                id: id,
                name: name,
                arrivalTime: arrivalTime,
                wantsNormalTea: wantsNormalTea,
                wantsGreenTea: wantsGreenTea,
                wantsLunch: wantsLunch,
                date: date,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VolunteersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VolunteersTable,
      Volunteer,
      $$VolunteersTableFilterComposer,
      $$VolunteersTableOrderingComposer,
      $$VolunteersTableAnnotationComposer,
      $$VolunteersTableCreateCompanionBuilder,
      $$VolunteersTableUpdateCompanionBuilder,
      (Volunteer, BaseReferences<_$AppDatabase, $VolunteersTable, Volunteer>),
      Volunteer,
      PrefetchHooks Function()
    >;
typedef $$PermanentVolunteersTableCreateCompanionBuilder =
    PermanentVolunteersCompanion Function({
      Value<int> id,
      required String name,
      Value<DateTime> createdAt,
      Value<bool> isActive,
      Value<String?> gender,
      Value<String?> age,
      Value<String?> center,
      Value<String?> family,
      Value<String?> phone,
      Value<String?> shirtSize,
      Value<String?> participantType,
      Value<String?> serviceStartDate,
      Value<String?> dob,
      Value<String?> location,
    });
typedef $$PermanentVolunteersTableUpdateCompanionBuilder =
    PermanentVolunteersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<bool> isActive,
      Value<String?> gender,
      Value<String?> age,
      Value<String?> center,
      Value<String?> family,
      Value<String?> phone,
      Value<String?> shirtSize,
      Value<String?> participantType,
      Value<String?> serviceStartDate,
      Value<String?> dob,
      Value<String?> location,
    });

class $$PermanentVolunteersTableFilterComposer
    extends Composer<_$AppDatabase, $PermanentVolunteersTable> {
  $$PermanentVolunteersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get center => $composableBuilder(
    column: $table.center,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shirtSize => $composableBuilder(
    column: $table.shirtSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get participantType => $composableBuilder(
    column: $table.participantType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serviceStartDate => $composableBuilder(
    column: $table.serviceStartDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dob => $composableBuilder(
    column: $table.dob,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PermanentVolunteersTableOrderingComposer
    extends Composer<_$AppDatabase, $PermanentVolunteersTable> {
  $$PermanentVolunteersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get center => $composableBuilder(
    column: $table.center,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shirtSize => $composableBuilder(
    column: $table.shirtSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get participantType => $composableBuilder(
    column: $table.participantType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceStartDate => $composableBuilder(
    column: $table.serviceStartDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dob => $composableBuilder(
    column: $table.dob,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PermanentVolunteersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PermanentVolunteersTable> {
  $$PermanentVolunteersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get center =>
      $composableBuilder(column: $table.center, builder: (column) => column);

  GeneratedColumn<String> get family =>
      $composableBuilder(column: $table.family, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get shirtSize =>
      $composableBuilder(column: $table.shirtSize, builder: (column) => column);

  GeneratedColumn<String> get participantType => $composableBuilder(
    column: $table.participantType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serviceStartDate => $composableBuilder(
    column: $table.serviceStartDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dob =>
      $composableBuilder(column: $table.dob, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);
}

class $$PermanentVolunteersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PermanentVolunteersTable,
          PermanentVolunteer,
          $$PermanentVolunteersTableFilterComposer,
          $$PermanentVolunteersTableOrderingComposer,
          $$PermanentVolunteersTableAnnotationComposer,
          $$PermanentVolunteersTableCreateCompanionBuilder,
          $$PermanentVolunteersTableUpdateCompanionBuilder,
          (
            PermanentVolunteer,
            BaseReferences<
              _$AppDatabase,
              $PermanentVolunteersTable,
              PermanentVolunteer
            >,
          ),
          PermanentVolunteer,
          PrefetchHooks Function()
        > {
  $$PermanentVolunteersTableTableManager(
    _$AppDatabase db,
    $PermanentVolunteersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PermanentVolunteersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PermanentVolunteersTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PermanentVolunteersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> age = const Value.absent(),
                Value<String?> center = const Value.absent(),
                Value<String?> family = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> shirtSize = const Value.absent(),
                Value<String?> participantType = const Value.absent(),
                Value<String?> serviceStartDate = const Value.absent(),
                Value<String?> dob = const Value.absent(),
                Value<String?> location = const Value.absent(),
              }) => PermanentVolunteersCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                isActive: isActive,
                gender: gender,
                age: age,
                center: center,
                family: family,
                phone: phone,
                shirtSize: shirtSize,
                participantType: participantType,
                serviceStartDate: serviceStartDate,
                dob: dob,
                location: location,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> age = const Value.absent(),
                Value<String?> center = const Value.absent(),
                Value<String?> family = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> shirtSize = const Value.absent(),
                Value<String?> participantType = const Value.absent(),
                Value<String?> serviceStartDate = const Value.absent(),
                Value<String?> dob = const Value.absent(),
                Value<String?> location = const Value.absent(),
              }) => PermanentVolunteersCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                isActive: isActive,
                gender: gender,
                age: age,
                center: center,
                family: family,
                phone: phone,
                shirtSize: shirtSize,
                participantType: participantType,
                serviceStartDate: serviceStartDate,
                dob: dob,
                location: location,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PermanentVolunteersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PermanentVolunteersTable,
      PermanentVolunteer,
      $$PermanentVolunteersTableFilterComposer,
      $$PermanentVolunteersTableOrderingComposer,
      $$PermanentVolunteersTableAnnotationComposer,
      $$PermanentVolunteersTableCreateCompanionBuilder,
      $$PermanentVolunteersTableUpdateCompanionBuilder,
      (
        PermanentVolunteer,
        BaseReferences<
          _$AppDatabase,
          $PermanentVolunteersTable,
          PermanentVolunteer
        >,
      ),
      PermanentVolunteer,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VolunteersTableTableManager get volunteers =>
      $$VolunteersTableTableManager(_db, _db.volunteers);
  $$PermanentVolunteersTableTableManager get permanentVolunteers =>
      $$PermanentVolunteersTableTableManager(_db, _db.permanentVolunteers);
}
