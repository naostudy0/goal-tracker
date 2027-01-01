// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_database.dart';

// ignore_for_file: type=lint
class $GoalsTable extends Goals with TableInfo<$GoalsTable, StoredGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsOnMeta = const VerificationMeta(
    'startsOn',
  );
  @override
  late final GeneratedColumn<String> startsOn = GeneratedColumn<String>(
    'starts_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsOnMeta = const VerificationMeta('endsOn');
  @override
  late final GeneratedColumn<String> endsOn = GeneratedColumn<String>(
    'ends_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, target, startsOn, endsOn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredGoal> instance, {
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
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('starts_on')) {
      context.handle(
        _startsOnMeta,
        startsOn.isAcceptableOrUnknown(data['starts_on']!, _startsOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startsOnMeta);
    }
    if (data.containsKey('ends_on')) {
      context.handle(
        _endsOnMeta,
        endsOn.isAcceptableOrUnknown(data['ends_on']!, _endsOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      startsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_on'],
      )!,
      endsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_on'],
      ),
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class StoredGoal extends DataClass implements Insertable<StoredGoal> {
  final int id;
  final String name;
  final int target;
  final String startsOn;
  final String? endsOn;
  const StoredGoal({
    required this.id,
    required this.name,
    required this.target,
    required this.startsOn,
    this.endsOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['target'] = Variable<int>(target);
    map['starts_on'] = Variable<String>(startsOn);
    if (!nullToAbsent || endsOn != null) {
      map['ends_on'] = Variable<String>(endsOn);
    }
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      name: Value(name),
      target: Value(target),
      startsOn: Value(startsOn),
      endsOn: endsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endsOn),
    );
  }

  factory StoredGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredGoal(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      target: serializer.fromJson<int>(json['target']),
      startsOn: serializer.fromJson<String>(json['startsOn']),
      endsOn: serializer.fromJson<String?>(json['endsOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'target': serializer.toJson<int>(target),
      'startsOn': serializer.toJson<String>(startsOn),
      'endsOn': serializer.toJson<String?>(endsOn),
    };
  }

  StoredGoal copyWith({
    int? id,
    String? name,
    int? target,
    String? startsOn,
    Value<String?> endsOn = const Value.absent(),
  }) => StoredGoal(
    id: id ?? this.id,
    name: name ?? this.name,
    target: target ?? this.target,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn.present ? endsOn.value : this.endsOn,
  );
  StoredGoal copyWithCompanion(GoalsCompanion data) {
    return StoredGoal(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      target: data.target.present ? data.target.value : this.target,
      startsOn: data.startsOn.present ? data.startsOn.value : this.startsOn,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredGoal(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('target: $target, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, target, startsOn, endsOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredGoal &&
          other.id == this.id &&
          other.name == this.name &&
          other.target == this.target &&
          other.startsOn == this.startsOn &&
          other.endsOn == this.endsOn);
}

class GoalsCompanion extends UpdateCompanion<StoredGoal> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> target;
  final Value<String> startsOn;
  final Value<String?> endsOn;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.target = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
  });
  GoalsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int target,
    required String startsOn,
    this.endsOn = const Value.absent(),
  }) : name = Value(name),
       target = Value(target),
       startsOn = Value(startsOn);
  static Insertable<StoredGoal> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? target,
    Expression<String>? startsOn,
    Expression<String>? endsOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (target != null) 'target': target,
      if (startsOn != null) 'starts_on': startsOn,
      if (endsOn != null) 'ends_on': endsOn,
    });
  }

  GoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? target,
    Value<String>? startsOn,
    Value<String?>? endsOn,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      target: target ?? this.target,
      startsOn: startsOn ?? this.startsOn,
      endsOn: endsOn ?? this.endsOn,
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
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (startsOn.present) {
      map['starts_on'] = Variable<String>(startsOn.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<String>(endsOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('target: $target, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn')
          ..write(')'))
        .toString();
  }
}

class $ContributionsTable extends Contributions
    with TableInfo<$ContributionsTable, StoredContribution> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContributionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id)',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, goalId, day, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contributions';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredContribution> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredContribution map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredContribution(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $ContributionsTable createAlias(String alias) {
    return $ContributionsTable(attachedDatabase, alias);
  }
}

class StoredContribution extends DataClass
    implements Insertable<StoredContribution> {
  final int id;
  final int goalId;
  final String day;
  final int count;
  const StoredContribution({
    required this.id,
    required this.goalId,
    required this.day,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal_id'] = Variable<int>(goalId);
    map['day'] = Variable<String>(day);
    map['count'] = Variable<int>(count);
    return map;
  }

  ContributionsCompanion toCompanion(bool nullToAbsent) {
    return ContributionsCompanion(
      id: Value(id),
      goalId: Value(goalId),
      day: Value(day),
      count: Value(count),
    );
  }

  factory StoredContribution.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredContribution(
      id: serializer.fromJson<int>(json['id']),
      goalId: serializer.fromJson<int>(json['goalId']),
      day: serializer.fromJson<String>(json['day']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goalId': serializer.toJson<int>(goalId),
      'day': serializer.toJson<String>(day),
      'count': serializer.toJson<int>(count),
    };
  }

  StoredContribution copyWith({
    int? id,
    int? goalId,
    String? day,
    int? count,
  }) => StoredContribution(
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    day: day ?? this.day,
    count: count ?? this.count,
  );
  StoredContribution copyWithCompanion(ContributionsCompanion data) {
    return StoredContribution(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      day: data.day.present ? data.day.value : this.day,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredContribution(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('day: $day, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, goalId, day, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredContribution &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.day == this.day &&
          other.count == this.count);
}

class ContributionsCompanion extends UpdateCompanion<StoredContribution> {
  final Value<int> id;
  final Value<int> goalId;
  final Value<String> day;
  final Value<int> count;
  const ContributionsCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.day = const Value.absent(),
    this.count = const Value.absent(),
  });
  ContributionsCompanion.insert({
    this.id = const Value.absent(),
    required int goalId,
    required String day,
    required int count,
  }) : goalId = Value(goalId),
       day = Value(day),
       count = Value(count);
  static Insertable<StoredContribution> custom({
    Expression<int>? id,
    Expression<int>? goalId,
    Expression<String>? day,
    Expression<int>? count,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (day != null) 'day': day,
      if (count != null) 'count': count,
    });
  }

  ContributionsCompanion copyWith({
    Value<int>? id,
    Value<int>? goalId,
    Value<String>? day,
    Value<int>? count,
  }) {
    return ContributionsCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      day: day ?? this.day,
      count: count ?? this.count,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContributionsCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('day: $day, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }
}

class $GoalRevisionsTable extends GoalRevisions
    with TableInfo<$GoalRevisionsTable, StoredGoalRevision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalRevisionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id)',
    ),
  );
  static const VerificationMeta _effectiveOnMeta = const VerificationMeta(
    'effectiveOn',
  );
  @override
  late final GeneratedColumn<String> effectiveOn = GeneratedColumn<String>(
    'effective_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsOnMeta = const VerificationMeta('endsOn');
  @override
  late final GeneratedColumn<String> endsOn = GeneratedColumn<String>(
    'ends_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    goalId,
    effectiveOn,
    target,
    endsOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredGoalRevision> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('effective_on')) {
      context.handle(
        _effectiveOnMeta,
        effectiveOn.isAcceptableOrUnknown(
          data['effective_on']!,
          _effectiveOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveOnMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('ends_on')) {
      context.handle(
        _endsOnMeta,
        endsOn.isAcceptableOrUnknown(data['ends_on']!, _endsOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredGoalRevision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredGoalRevision(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      effectiveOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_on'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      endsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_on'],
      ),
    );
  }

  @override
  $GoalRevisionsTable createAlias(String alias) {
    return $GoalRevisionsTable(attachedDatabase, alias);
  }
}

class StoredGoalRevision extends DataClass
    implements Insertable<StoredGoalRevision> {
  final int id;
  final int goalId;
  final String effectiveOn;
  final int target;
  final String? endsOn;
  const StoredGoalRevision({
    required this.id,
    required this.goalId,
    required this.effectiveOn,
    required this.target,
    this.endsOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal_id'] = Variable<int>(goalId);
    map['effective_on'] = Variable<String>(effectiveOn);
    map['target'] = Variable<int>(target);
    if (!nullToAbsent || endsOn != null) {
      map['ends_on'] = Variable<String>(endsOn);
    }
    return map;
  }

  GoalRevisionsCompanion toCompanion(bool nullToAbsent) {
    return GoalRevisionsCompanion(
      id: Value(id),
      goalId: Value(goalId),
      effectiveOn: Value(effectiveOn),
      target: Value(target),
      endsOn: endsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endsOn),
    );
  }

  factory StoredGoalRevision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredGoalRevision(
      id: serializer.fromJson<int>(json['id']),
      goalId: serializer.fromJson<int>(json['goalId']),
      effectiveOn: serializer.fromJson<String>(json['effectiveOn']),
      target: serializer.fromJson<int>(json['target']),
      endsOn: serializer.fromJson<String?>(json['endsOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goalId': serializer.toJson<int>(goalId),
      'effectiveOn': serializer.toJson<String>(effectiveOn),
      'target': serializer.toJson<int>(target),
      'endsOn': serializer.toJson<String?>(endsOn),
    };
  }

  StoredGoalRevision copyWith({
    int? id,
    int? goalId,
    String? effectiveOn,
    int? target,
    Value<String?> endsOn = const Value.absent(),
  }) => StoredGoalRevision(
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    effectiveOn: effectiveOn ?? this.effectiveOn,
    target: target ?? this.target,
    endsOn: endsOn.present ? endsOn.value : this.endsOn,
  );
  StoredGoalRevision copyWithCompanion(GoalRevisionsCompanion data) {
    return StoredGoalRevision(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      effectiveOn: data.effectiveOn.present
          ? data.effectiveOn.value
          : this.effectiveOn,
      target: data.target.present ? data.target.value : this.target,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredGoalRevision(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('effectiveOn: $effectiveOn, ')
          ..write('target: $target, ')
          ..write('endsOn: $endsOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, goalId, effectiveOn, target, endsOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredGoalRevision &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.effectiveOn == this.effectiveOn &&
          other.target == this.target &&
          other.endsOn == this.endsOn);
}

class GoalRevisionsCompanion extends UpdateCompanion<StoredGoalRevision> {
  final Value<int> id;
  final Value<int> goalId;
  final Value<String> effectiveOn;
  final Value<int> target;
  final Value<String?> endsOn;
  const GoalRevisionsCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.effectiveOn = const Value.absent(),
    this.target = const Value.absent(),
    this.endsOn = const Value.absent(),
  });
  GoalRevisionsCompanion.insert({
    this.id = const Value.absent(),
    required int goalId,
    required String effectiveOn,
    required int target,
    this.endsOn = const Value.absent(),
  }) : goalId = Value(goalId),
       effectiveOn = Value(effectiveOn),
       target = Value(target);
  static Insertable<StoredGoalRevision> custom({
    Expression<int>? id,
    Expression<int>? goalId,
    Expression<String>? effectiveOn,
    Expression<int>? target,
    Expression<String>? endsOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (effectiveOn != null) 'effective_on': effectiveOn,
      if (target != null) 'target': target,
      if (endsOn != null) 'ends_on': endsOn,
    });
  }

  GoalRevisionsCompanion copyWith({
    Value<int>? id,
    Value<int>? goalId,
    Value<String>? effectiveOn,
    Value<int>? target,
    Value<String?>? endsOn,
  }) {
    return GoalRevisionsCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      effectiveOn: effectiveOn ?? this.effectiveOn,
      target: target ?? this.target,
      endsOn: endsOn ?? this.endsOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (effectiveOn.present) {
      map['effective_on'] = Variable<String>(effectiveOn.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<String>(endsOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('effectiveOn: $effectiveOn, ')
          ..write('target: $target, ')
          ..write('endsOn: $endsOn')
          ..write(')'))
        .toString();
  }
}

class $DailyHabitsTable extends DailyHabits
    with TableInfo<$DailyHabitsTable, StoredDailyHabit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyHabitsTable(this.attachedDatabase, [this._alias]);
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
  );
  static const VerificationMeta _startsOnMeta = const VerificationMeta(
    'startsOn',
  );
  @override
  late final GeneratedColumn<String> startsOn = GeneratedColumn<String>(
    'starts_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsOnMeta = const VerificationMeta('endsOn');
  @override
  late final GeneratedColumn<String> endsOn = GeneratedColumn<String>(
    'ends_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, startsOn, endsOn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_habits';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredDailyHabit> instance, {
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
    if (data.containsKey('starts_on')) {
      context.handle(
        _startsOnMeta,
        startsOn.isAcceptableOrUnknown(data['starts_on']!, _startsOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startsOnMeta);
    }
    if (data.containsKey('ends_on')) {
      context.handle(
        _endsOnMeta,
        endsOn.isAcceptableOrUnknown(data['ends_on']!, _endsOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredDailyHabit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredDailyHabit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_on'],
      )!,
      endsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_on'],
      ),
    );
  }

  @override
  $DailyHabitsTable createAlias(String alias) {
    return $DailyHabitsTable(attachedDatabase, alias);
  }
}

class StoredDailyHabit extends DataClass
    implements Insertable<StoredDailyHabit> {
  final int id;
  final String name;
  final String startsOn;
  final String? endsOn;
  const StoredDailyHabit({
    required this.id,
    required this.name,
    required this.startsOn,
    this.endsOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['starts_on'] = Variable<String>(startsOn);
    if (!nullToAbsent || endsOn != null) {
      map['ends_on'] = Variable<String>(endsOn);
    }
    return map;
  }

  DailyHabitsCompanion toCompanion(bool nullToAbsent) {
    return DailyHabitsCompanion(
      id: Value(id),
      name: Value(name),
      startsOn: Value(startsOn),
      endsOn: endsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endsOn),
    );
  }

  factory StoredDailyHabit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredDailyHabit(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      startsOn: serializer.fromJson<String>(json['startsOn']),
      endsOn: serializer.fromJson<String?>(json['endsOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'startsOn': serializer.toJson<String>(startsOn),
      'endsOn': serializer.toJson<String?>(endsOn),
    };
  }

  StoredDailyHabit copyWith({
    int? id,
    String? name,
    String? startsOn,
    Value<String?> endsOn = const Value.absent(),
  }) => StoredDailyHabit(
    id: id ?? this.id,
    name: name ?? this.name,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn.present ? endsOn.value : this.endsOn,
  );
  StoredDailyHabit copyWithCompanion(DailyHabitsCompanion data) {
    return StoredDailyHabit(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      startsOn: data.startsOn.present ? data.startsOn.value : this.startsOn,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredDailyHabit(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, startsOn, endsOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredDailyHabit &&
          other.id == this.id &&
          other.name == this.name &&
          other.startsOn == this.startsOn &&
          other.endsOn == this.endsOn);
}

class DailyHabitsCompanion extends UpdateCompanion<StoredDailyHabit> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> startsOn;
  final Value<String?> endsOn;
  const DailyHabitsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
  });
  DailyHabitsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String startsOn,
    this.endsOn = const Value.absent(),
  }) : name = Value(name),
       startsOn = Value(startsOn);
  static Insertable<StoredDailyHabit> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? startsOn,
    Expression<String>? endsOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (startsOn != null) 'starts_on': startsOn,
      if (endsOn != null) 'ends_on': endsOn,
    });
  }

  DailyHabitsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? startsOn,
    Value<String?>? endsOn,
  }) {
    return DailyHabitsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      startsOn: startsOn ?? this.startsOn,
      endsOn: endsOn ?? this.endsOn,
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
    if (startsOn.present) {
      map['starts_on'] = Variable<String>(startsOn.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<String>(endsOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyHabitsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn')
          ..write(')'))
        .toString();
  }
}

class $DailyHabitChecksTable extends DailyHabitChecks
    with TableInfo<$DailyHabitChecksTable, StoredDailyHabitCheck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyHabitChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<int> habitId = GeneratedColumn<int>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES daily_habits (id)',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _performedMeta = const VerificationMeta(
    'performed',
  );
  @override
  late final GeneratedColumn<bool> performed = GeneratedColumn<bool>(
    'performed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("performed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [habitId, day, performed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_habit_checks';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredDailyHabitCheck> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('performed')) {
      context.handle(
        _performedMeta,
        performed.isAcceptableOrUnknown(data['performed']!, _performedMeta),
      );
    } else if (isInserting) {
      context.missing(_performedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {habitId, day};
  @override
  StoredDailyHabitCheck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredDailyHabitCheck(
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}habit_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      performed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}performed'],
      )!,
    );
  }

  @override
  $DailyHabitChecksTable createAlias(String alias) {
    return $DailyHabitChecksTable(attachedDatabase, alias);
  }
}

class StoredDailyHabitCheck extends DataClass
    implements Insertable<StoredDailyHabitCheck> {
  final int habitId;
  final String day;
  final bool performed;
  const StoredDailyHabitCheck({
    required this.habitId,
    required this.day,
    required this.performed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['habit_id'] = Variable<int>(habitId);
    map['day'] = Variable<String>(day);
    map['performed'] = Variable<bool>(performed);
    return map;
  }

  DailyHabitChecksCompanion toCompanion(bool nullToAbsent) {
    return DailyHabitChecksCompanion(
      habitId: Value(habitId),
      day: Value(day),
      performed: Value(performed),
    );
  }

  factory StoredDailyHabitCheck.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredDailyHabitCheck(
      habitId: serializer.fromJson<int>(json['habitId']),
      day: serializer.fromJson<String>(json['day']),
      performed: serializer.fromJson<bool>(json['performed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'habitId': serializer.toJson<int>(habitId),
      'day': serializer.toJson<String>(day),
      'performed': serializer.toJson<bool>(performed),
    };
  }

  StoredDailyHabitCheck copyWith({
    int? habitId,
    String? day,
    bool? performed,
  }) => StoredDailyHabitCheck(
    habitId: habitId ?? this.habitId,
    day: day ?? this.day,
    performed: performed ?? this.performed,
  );
  StoredDailyHabitCheck copyWithCompanion(DailyHabitChecksCompanion data) {
    return StoredDailyHabitCheck(
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      day: data.day.present ? data.day.value : this.day,
      performed: data.performed.present ? data.performed.value : this.performed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredDailyHabitCheck(')
          ..write('habitId: $habitId, ')
          ..write('day: $day, ')
          ..write('performed: $performed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(habitId, day, performed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredDailyHabitCheck &&
          other.habitId == this.habitId &&
          other.day == this.day &&
          other.performed == this.performed);
}

class DailyHabitChecksCompanion extends UpdateCompanion<StoredDailyHabitCheck> {
  final Value<int> habitId;
  final Value<String> day;
  final Value<bool> performed;
  final Value<int> rowid;
  const DailyHabitChecksCompanion({
    this.habitId = const Value.absent(),
    this.day = const Value.absent(),
    this.performed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyHabitChecksCompanion.insert({
    required int habitId,
    required String day,
    required bool performed,
    this.rowid = const Value.absent(),
  }) : habitId = Value(habitId),
       day = Value(day),
       performed = Value(performed);
  static Insertable<StoredDailyHabitCheck> custom({
    Expression<int>? habitId,
    Expression<String>? day,
    Expression<bool>? performed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (habitId != null) 'habit_id': habitId,
      if (day != null) 'day': day,
      if (performed != null) 'performed': performed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyHabitChecksCompanion copyWith({
    Value<int>? habitId,
    Value<String>? day,
    Value<bool>? performed,
    Value<int>? rowid,
  }) {
    return DailyHabitChecksCompanion(
      habitId: habitId ?? this.habitId,
      day: day ?? this.day,
      performed: performed ?? this.performed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (habitId.present) {
      map['habit_id'] = Variable<int>(habitId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (performed.present) {
      map['performed'] = Variable<bool>(performed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyHabitChecksCompanion(')
          ..write('habitId: $habitId, ')
          ..write('day: $day, ')
          ..write('performed: $performed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ManualGoalsTable extends ManualGoals
    with TableInfo<$ManualGoalsTable, StoredManualGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ManualGoalsTable(this.attachedDatabase, [this._alias]);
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
  );
  static const VerificationMeta _startsOnMeta = const VerificationMeta(
    'startsOn',
  );
  @override
  late final GeneratedColumn<String> startsOn = GeneratedColumn<String>(
    'starts_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsOnMeta = const VerificationMeta('endsOn');
  @override
  late final GeneratedColumn<String> endsOn = GeneratedColumn<String>(
    'ends_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _achievedOnMeta = const VerificationMeta(
    'achievedOn',
  );
  @override
  late final GeneratedColumn<String> achievedOn = GeneratedColumn<String>(
    'achieved_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    startsOn,
    endsOn,
    achievedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'manual_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredManualGoal> instance, {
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
    if (data.containsKey('starts_on')) {
      context.handle(
        _startsOnMeta,
        startsOn.isAcceptableOrUnknown(data['starts_on']!, _startsOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startsOnMeta);
    }
    if (data.containsKey('ends_on')) {
      context.handle(
        _endsOnMeta,
        endsOn.isAcceptableOrUnknown(data['ends_on']!, _endsOnMeta),
      );
    }
    if (data.containsKey('achieved_on')) {
      context.handle(
        _achievedOnMeta,
        achievedOn.isAcceptableOrUnknown(data['achieved_on']!, _achievedOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredManualGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredManualGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_on'],
      )!,
      endsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_on'],
      ),
      achievedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achieved_on'],
      ),
    );
  }

  @override
  $ManualGoalsTable createAlias(String alias) {
    return $ManualGoalsTable(attachedDatabase, alias);
  }
}

class StoredManualGoal extends DataClass
    implements Insertable<StoredManualGoal> {
  final int id;
  final String name;
  final String startsOn;
  final String? endsOn;
  final String? achievedOn;
  const StoredManualGoal({
    required this.id,
    required this.name,
    required this.startsOn,
    this.endsOn,
    this.achievedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['starts_on'] = Variable<String>(startsOn);
    if (!nullToAbsent || endsOn != null) {
      map['ends_on'] = Variable<String>(endsOn);
    }
    if (!nullToAbsent || achievedOn != null) {
      map['achieved_on'] = Variable<String>(achievedOn);
    }
    return map;
  }

  ManualGoalsCompanion toCompanion(bool nullToAbsent) {
    return ManualGoalsCompanion(
      id: Value(id),
      name: Value(name),
      startsOn: Value(startsOn),
      endsOn: endsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endsOn),
      achievedOn: achievedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(achievedOn),
    );
  }

  factory StoredManualGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredManualGoal(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      startsOn: serializer.fromJson<String>(json['startsOn']),
      endsOn: serializer.fromJson<String?>(json['endsOn']),
      achievedOn: serializer.fromJson<String?>(json['achievedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'startsOn': serializer.toJson<String>(startsOn),
      'endsOn': serializer.toJson<String?>(endsOn),
      'achievedOn': serializer.toJson<String?>(achievedOn),
    };
  }

  StoredManualGoal copyWith({
    int? id,
    String? name,
    String? startsOn,
    Value<String?> endsOn = const Value.absent(),
    Value<String?> achievedOn = const Value.absent(),
  }) => StoredManualGoal(
    id: id ?? this.id,
    name: name ?? this.name,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn.present ? endsOn.value : this.endsOn,
    achievedOn: achievedOn.present ? achievedOn.value : this.achievedOn,
  );
  StoredManualGoal copyWithCompanion(ManualGoalsCompanion data) {
    return StoredManualGoal(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      startsOn: data.startsOn.present ? data.startsOn.value : this.startsOn,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
      achievedOn: data.achievedOn.present
          ? data.achievedOn.value
          : this.achievedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredManualGoal(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('achievedOn: $achievedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, startsOn, endsOn, achievedOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredManualGoal &&
          other.id == this.id &&
          other.name == this.name &&
          other.startsOn == this.startsOn &&
          other.endsOn == this.endsOn &&
          other.achievedOn == this.achievedOn);
}

class ManualGoalsCompanion extends UpdateCompanion<StoredManualGoal> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> startsOn;
  final Value<String?> endsOn;
  final Value<String?> achievedOn;
  const ManualGoalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
    this.achievedOn = const Value.absent(),
  });
  ManualGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String startsOn,
    this.endsOn = const Value.absent(),
    this.achievedOn = const Value.absent(),
  }) : name = Value(name),
       startsOn = Value(startsOn);
  static Insertable<StoredManualGoal> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? startsOn,
    Expression<String>? endsOn,
    Expression<String>? achievedOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (startsOn != null) 'starts_on': startsOn,
      if (endsOn != null) 'ends_on': endsOn,
      if (achievedOn != null) 'achieved_on': achievedOn,
    });
  }

  ManualGoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? startsOn,
    Value<String?>? endsOn,
    Value<String?>? achievedOn,
  }) {
    return ManualGoalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      startsOn: startsOn ?? this.startsOn,
      endsOn: endsOn ?? this.endsOn,
      achievedOn: achievedOn ?? this.achievedOn,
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
    if (startsOn.present) {
      map['starts_on'] = Variable<String>(startsOn.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<String>(endsOn.value);
    }
    if (achievedOn.present) {
      map['achieved_on'] = Variable<String>(achievedOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ManualGoalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('achievedOn: $achievedOn')
          ..write(')'))
        .toString();
  }
}

class $ManualActivitiesTable extends ManualActivities
    with TableInfo<$ManualActivitiesTable, StoredManualActivity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ManualActivitiesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES manual_goals (id)',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studyMinutesMeta = const VerificationMeta(
    'studyMinutes',
  );
  @override
  late final GeneratedColumn<int> studyMinutes = GeneratedColumn<int>(
    'study_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conversationMinutesMeta =
      const VerificationMeta('conversationMinutes');
  @override
  late final GeneratedColumn<int> conversationMinutes = GeneratedColumn<int>(
    'conversation_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reflectionMeta = const VerificationMeta(
    'reflection',
  );
  @override
  late final GeneratedColumn<String> reflection = GeneratedColumn<String>(
    'reflection',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    goalId,
    day,
    studyMinutes,
    conversationMinutes,
    reflection,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'manual_activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredManualActivity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('study_minutes')) {
      context.handle(
        _studyMinutesMeta,
        studyMinutes.isAcceptableOrUnknown(
          data['study_minutes']!,
          _studyMinutesMeta,
        ),
      );
    }
    if (data.containsKey('conversation_minutes')) {
      context.handle(
        _conversationMinutesMeta,
        conversationMinutes.isAcceptableOrUnknown(
          data['conversation_minutes']!,
          _conversationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('reflection')) {
      context.handle(
        _reflectionMeta,
        reflection.isAcceptableOrUnknown(data['reflection']!, _reflectionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredManualActivity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredManualActivity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      studyMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}study_minutes'],
      ),
      conversationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conversation_minutes'],
      ),
      reflection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reflection'],
      ),
    );
  }

  @override
  $ManualActivitiesTable createAlias(String alias) {
    return $ManualActivitiesTable(attachedDatabase, alias);
  }
}

class StoredManualActivity extends DataClass
    implements Insertable<StoredManualActivity> {
  final int id;
  final int goalId;
  final String day;
  final int? studyMinutes;
  final int? conversationMinutes;
  final String? reflection;
  const StoredManualActivity({
    required this.id,
    required this.goalId,
    required this.day,
    this.studyMinutes,
    this.conversationMinutes,
    this.reflection,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal_id'] = Variable<int>(goalId);
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || studyMinutes != null) {
      map['study_minutes'] = Variable<int>(studyMinutes);
    }
    if (!nullToAbsent || conversationMinutes != null) {
      map['conversation_minutes'] = Variable<int>(conversationMinutes);
    }
    if (!nullToAbsent || reflection != null) {
      map['reflection'] = Variable<String>(reflection);
    }
    return map;
  }

  ManualActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ManualActivitiesCompanion(
      id: Value(id),
      goalId: Value(goalId),
      day: Value(day),
      studyMinutes: studyMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(studyMinutes),
      conversationMinutes: conversationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(conversationMinutes),
      reflection: reflection == null && nullToAbsent
          ? const Value.absent()
          : Value(reflection),
    );
  }

  factory StoredManualActivity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredManualActivity(
      id: serializer.fromJson<int>(json['id']),
      goalId: serializer.fromJson<int>(json['goalId']),
      day: serializer.fromJson<String>(json['day']),
      studyMinutes: serializer.fromJson<int?>(json['studyMinutes']),
      conversationMinutes: serializer.fromJson<int?>(
        json['conversationMinutes'],
      ),
      reflection: serializer.fromJson<String?>(json['reflection']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goalId': serializer.toJson<int>(goalId),
      'day': serializer.toJson<String>(day),
      'studyMinutes': serializer.toJson<int?>(studyMinutes),
      'conversationMinutes': serializer.toJson<int?>(conversationMinutes),
      'reflection': serializer.toJson<String?>(reflection),
    };
  }

  StoredManualActivity copyWith({
    int? id,
    int? goalId,
    String? day,
    Value<int?> studyMinutes = const Value.absent(),
    Value<int?> conversationMinutes = const Value.absent(),
    Value<String?> reflection = const Value.absent(),
  }) => StoredManualActivity(
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    day: day ?? this.day,
    studyMinutes: studyMinutes.present ? studyMinutes.value : this.studyMinutes,
    conversationMinutes: conversationMinutes.present
        ? conversationMinutes.value
        : this.conversationMinutes,
    reflection: reflection.present ? reflection.value : this.reflection,
  );
  StoredManualActivity copyWithCompanion(ManualActivitiesCompanion data) {
    return StoredManualActivity(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      day: data.day.present ? data.day.value : this.day,
      studyMinutes: data.studyMinutes.present
          ? data.studyMinutes.value
          : this.studyMinutes,
      conversationMinutes: data.conversationMinutes.present
          ? data.conversationMinutes.value
          : this.conversationMinutes,
      reflection: data.reflection.present
          ? data.reflection.value
          : this.reflection,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredManualActivity(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('day: $day, ')
          ..write('studyMinutes: $studyMinutes, ')
          ..write('conversationMinutes: $conversationMinutes, ')
          ..write('reflection: $reflection')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    goalId,
    day,
    studyMinutes,
    conversationMinutes,
    reflection,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredManualActivity &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.day == this.day &&
          other.studyMinutes == this.studyMinutes &&
          other.conversationMinutes == this.conversationMinutes &&
          other.reflection == this.reflection);
}

class ManualActivitiesCompanion extends UpdateCompanion<StoredManualActivity> {
  final Value<int> id;
  final Value<int> goalId;
  final Value<String> day;
  final Value<int?> studyMinutes;
  final Value<int?> conversationMinutes;
  final Value<String?> reflection;
  const ManualActivitiesCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.day = const Value.absent(),
    this.studyMinutes = const Value.absent(),
    this.conversationMinutes = const Value.absent(),
    this.reflection = const Value.absent(),
  });
  ManualActivitiesCompanion.insert({
    this.id = const Value.absent(),
    required int goalId,
    required String day,
    this.studyMinutes = const Value.absent(),
    this.conversationMinutes = const Value.absent(),
    this.reflection = const Value.absent(),
  }) : goalId = Value(goalId),
       day = Value(day);
  static Insertable<StoredManualActivity> custom({
    Expression<int>? id,
    Expression<int>? goalId,
    Expression<String>? day,
    Expression<int>? studyMinutes,
    Expression<int>? conversationMinutes,
    Expression<String>? reflection,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (day != null) 'day': day,
      if (studyMinutes != null) 'study_minutes': studyMinutes,
      if (conversationMinutes != null)
        'conversation_minutes': conversationMinutes,
      if (reflection != null) 'reflection': reflection,
    });
  }

  ManualActivitiesCompanion copyWith({
    Value<int>? id,
    Value<int>? goalId,
    Value<String>? day,
    Value<int?>? studyMinutes,
    Value<int?>? conversationMinutes,
    Value<String?>? reflection,
  }) {
    return ManualActivitiesCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      day: day ?? this.day,
      studyMinutes: studyMinutes ?? this.studyMinutes,
      conversationMinutes: conversationMinutes ?? this.conversationMinutes,
      reflection: reflection ?? this.reflection,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (studyMinutes.present) {
      map['study_minutes'] = Variable<int>(studyMinutes.value);
    }
    if (conversationMinutes.present) {
      map['conversation_minutes'] = Variable<int>(conversationMinutes.value);
    }
    if (reflection.present) {
      map['reflection'] = Variable<String>(reflection.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ManualActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('day: $day, ')
          ..write('studyMinutes: $studyMinutes, ')
          ..write('conversationMinutes: $conversationMinutes, ')
          ..write('reflection: $reflection')
          ..write(')'))
        .toString();
  }
}

class $LatestValueGoalsTable extends LatestValueGoals
    with TableInfo<$LatestValueGoalsTable, StoredLatestValueGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LatestValueGoalsTable(this.attachedDatabase, [this._alias]);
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
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMostMeta = const VerificationMeta('atMost');
  @override
  late final GeneratedColumn<bool> atMost = GeneratedColumn<bool>(
    'at_most',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("at_most" IN (0, 1))',
    ),
  );
  static const VerificationMeta _startsOnMeta = const VerificationMeta(
    'startsOn',
  );
  @override
  late final GeneratedColumn<String> startsOn = GeneratedColumn<String>(
    'starts_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsOnMeta = const VerificationMeta('endsOn');
  @override
  late final GeneratedColumn<String> endsOn = GeneratedColumn<String>(
    'ends_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    unit,
    target,
    atMost,
    startsOn,
    endsOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'latest_value_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredLatestValueGoal> instance, {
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
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('at_most')) {
      context.handle(
        _atMostMeta,
        atMost.isAcceptableOrUnknown(data['at_most']!, _atMostMeta),
      );
    } else if (isInserting) {
      context.missing(_atMostMeta);
    }
    if (data.containsKey('starts_on')) {
      context.handle(
        _startsOnMeta,
        startsOn.isAcceptableOrUnknown(data['starts_on']!, _startsOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startsOnMeta);
    }
    if (data.containsKey('ends_on')) {
      context.handle(
        _endsOnMeta,
        endsOn.isAcceptableOrUnknown(data['ends_on']!, _endsOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredLatestValueGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredLatestValueGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      atMost: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}at_most'],
      )!,
      startsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_on'],
      )!,
      endsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_on'],
      ),
    );
  }

  @override
  $LatestValueGoalsTable createAlias(String alias) {
    return $LatestValueGoalsTable(attachedDatabase, alias);
  }
}

class StoredLatestValueGoal extends DataClass
    implements Insertable<StoredLatestValueGoal> {
  final int id;
  final String name;
  final String unit;
  final int target;
  final bool atMost;
  final String startsOn;
  final String? endsOn;
  const StoredLatestValueGoal({
    required this.id,
    required this.name,
    required this.unit,
    required this.target,
    required this.atMost,
    required this.startsOn,
    this.endsOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['unit'] = Variable<String>(unit);
    map['target'] = Variable<int>(target);
    map['at_most'] = Variable<bool>(atMost);
    map['starts_on'] = Variable<String>(startsOn);
    if (!nullToAbsent || endsOn != null) {
      map['ends_on'] = Variable<String>(endsOn);
    }
    return map;
  }

  LatestValueGoalsCompanion toCompanion(bool nullToAbsent) {
    return LatestValueGoalsCompanion(
      id: Value(id),
      name: Value(name),
      unit: Value(unit),
      target: Value(target),
      atMost: Value(atMost),
      startsOn: Value(startsOn),
      endsOn: endsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endsOn),
    );
  }

  factory StoredLatestValueGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredLatestValueGoal(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      unit: serializer.fromJson<String>(json['unit']),
      target: serializer.fromJson<int>(json['target']),
      atMost: serializer.fromJson<bool>(json['atMost']),
      startsOn: serializer.fromJson<String>(json['startsOn']),
      endsOn: serializer.fromJson<String?>(json['endsOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'unit': serializer.toJson<String>(unit),
      'target': serializer.toJson<int>(target),
      'atMost': serializer.toJson<bool>(atMost),
      'startsOn': serializer.toJson<String>(startsOn),
      'endsOn': serializer.toJson<String?>(endsOn),
    };
  }

  StoredLatestValueGoal copyWith({
    int? id,
    String? name,
    String? unit,
    int? target,
    bool? atMost,
    String? startsOn,
    Value<String?> endsOn = const Value.absent(),
  }) => StoredLatestValueGoal(
    id: id ?? this.id,
    name: name ?? this.name,
    unit: unit ?? this.unit,
    target: target ?? this.target,
    atMost: atMost ?? this.atMost,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn.present ? endsOn.value : this.endsOn,
  );
  StoredLatestValueGoal copyWithCompanion(LatestValueGoalsCompanion data) {
    return StoredLatestValueGoal(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      unit: data.unit.present ? data.unit.value : this.unit,
      target: data.target.present ? data.target.value : this.target,
      atMost: data.atMost.present ? data.atMost.value : this.atMost,
      startsOn: data.startsOn.present ? data.startsOn.value : this.startsOn,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredLatestValueGoal(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('unit: $unit, ')
          ..write('target: $target, ')
          ..write('atMost: $atMost, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, unit, target, atMost, startsOn, endsOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredLatestValueGoal &&
          other.id == this.id &&
          other.name == this.name &&
          other.unit == this.unit &&
          other.target == this.target &&
          other.atMost == this.atMost &&
          other.startsOn == this.startsOn &&
          other.endsOn == this.endsOn);
}

class LatestValueGoalsCompanion extends UpdateCompanion<StoredLatestValueGoal> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> unit;
  final Value<int> target;
  final Value<bool> atMost;
  final Value<String> startsOn;
  final Value<String?> endsOn;
  const LatestValueGoalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.unit = const Value.absent(),
    this.target = const Value.absent(),
    this.atMost = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
  });
  LatestValueGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String unit,
    required int target,
    required bool atMost,
    required String startsOn,
    this.endsOn = const Value.absent(),
  }) : name = Value(name),
       unit = Value(unit),
       target = Value(target),
       atMost = Value(atMost),
       startsOn = Value(startsOn);
  static Insertable<StoredLatestValueGoal> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? unit,
    Expression<int>? target,
    Expression<bool>? atMost,
    Expression<String>? startsOn,
    Expression<String>? endsOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (unit != null) 'unit': unit,
      if (target != null) 'target': target,
      if (atMost != null) 'at_most': atMost,
      if (startsOn != null) 'starts_on': startsOn,
      if (endsOn != null) 'ends_on': endsOn,
    });
  }

  LatestValueGoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? unit,
    Value<int>? target,
    Value<bool>? atMost,
    Value<String>? startsOn,
    Value<String?>? endsOn,
  }) {
    return LatestValueGoalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      target: target ?? this.target,
      atMost: atMost ?? this.atMost,
      startsOn: startsOn ?? this.startsOn,
      endsOn: endsOn ?? this.endsOn,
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
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (atMost.present) {
      map['at_most'] = Variable<bool>(atMost.value);
    }
    if (startsOn.present) {
      map['starts_on'] = Variable<String>(startsOn.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<String>(endsOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LatestValueGoalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('unit: $unit, ')
          ..write('target: $target, ')
          ..write('atMost: $atMost, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn')
          ..write(')'))
        .toString();
  }
}

class $MeasurementsTable extends Measurements
    with TableInfo<$MeasurementsTable, StoredMeasurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES latest_value_goals (id)',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMicrosMeta = const VerificationMeta(
    'recordedAtMicros',
  );
  @override
  late final GeneratedColumn<int> recordedAtMicros = GeneratedColumn<int>(
    'recorded_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    goalId,
    day,
    recordedAtMicros,
    value,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredMeasurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('recorded_at_micros')) {
      context.handle(
        _recordedAtMicrosMeta,
        recordedAtMicros.isAcceptableOrUnknown(
          data['recorded_at_micros']!,
          _recordedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMicrosMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredMeasurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredMeasurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      recordedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at_micros'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $MeasurementsTable createAlias(String alias) {
    return $MeasurementsTable(attachedDatabase, alias);
  }
}

class StoredMeasurement extends DataClass
    implements Insertable<StoredMeasurement> {
  final int id;
  final int goalId;
  final String day;
  final int recordedAtMicros;
  final int value;
  const StoredMeasurement({
    required this.id,
    required this.goalId,
    required this.day,
    required this.recordedAtMicros,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal_id'] = Variable<int>(goalId);
    map['day'] = Variable<String>(day);
    map['recorded_at_micros'] = Variable<int>(recordedAtMicros);
    map['value'] = Variable<int>(value);
    return map;
  }

  MeasurementsCompanion toCompanion(bool nullToAbsent) {
    return MeasurementsCompanion(
      id: Value(id),
      goalId: Value(goalId),
      day: Value(day),
      recordedAtMicros: Value(recordedAtMicros),
      value: Value(value),
    );
  }

  factory StoredMeasurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredMeasurement(
      id: serializer.fromJson<int>(json['id']),
      goalId: serializer.fromJson<int>(json['goalId']),
      day: serializer.fromJson<String>(json['day']),
      recordedAtMicros: serializer.fromJson<int>(json['recordedAtMicros']),
      value: serializer.fromJson<int>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goalId': serializer.toJson<int>(goalId),
      'day': serializer.toJson<String>(day),
      'recordedAtMicros': serializer.toJson<int>(recordedAtMicros),
      'value': serializer.toJson<int>(value),
    };
  }

  StoredMeasurement copyWith({
    int? id,
    int? goalId,
    String? day,
    int? recordedAtMicros,
    int? value,
  }) => StoredMeasurement(
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    day: day ?? this.day,
    recordedAtMicros: recordedAtMicros ?? this.recordedAtMicros,
    value: value ?? this.value,
  );
  StoredMeasurement copyWithCompanion(MeasurementsCompanion data) {
    return StoredMeasurement(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      day: data.day.present ? data.day.value : this.day,
      recordedAtMicros: data.recordedAtMicros.present
          ? data.recordedAtMicros.value
          : this.recordedAtMicros,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredMeasurement(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('day: $day, ')
          ..write('recordedAtMicros: $recordedAtMicros, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, goalId, day, recordedAtMicros, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredMeasurement &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.day == this.day &&
          other.recordedAtMicros == this.recordedAtMicros &&
          other.value == this.value);
}

class MeasurementsCompanion extends UpdateCompanion<StoredMeasurement> {
  final Value<int> id;
  final Value<int> goalId;
  final Value<String> day;
  final Value<int> recordedAtMicros;
  final Value<int> value;
  const MeasurementsCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.day = const Value.absent(),
    this.recordedAtMicros = const Value.absent(),
    this.value = const Value.absent(),
  });
  MeasurementsCompanion.insert({
    this.id = const Value.absent(),
    required int goalId,
    required String day,
    required int recordedAtMicros,
    required int value,
  }) : goalId = Value(goalId),
       day = Value(day),
       recordedAtMicros = Value(recordedAtMicros),
       value = Value(value);
  static Insertable<StoredMeasurement> custom({
    Expression<int>? id,
    Expression<int>? goalId,
    Expression<String>? day,
    Expression<int>? recordedAtMicros,
    Expression<int>? value,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (day != null) 'day': day,
      if (recordedAtMicros != null) 'recorded_at_micros': recordedAtMicros,
      if (value != null) 'value': value,
    });
  }

  MeasurementsCompanion copyWith({
    Value<int>? id,
    Value<int>? goalId,
    Value<String>? day,
    Value<int>? recordedAtMicros,
    Value<int>? value,
  }) {
    return MeasurementsCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      day: day ?? this.day,
      recordedAtMicros: recordedAtMicros ?? this.recordedAtMicros,
      value: value ?? this.value,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (recordedAtMicros.present) {
      map['recorded_at_micros'] = Variable<int>(recordedAtMicros.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('day: $day, ')
          ..write('recordedAtMicros: $recordedAtMicros, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

class $GoalProfilesTable extends GoalProfiles
    with TableInfo<$GoalProfilesTable, StoredGoalProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedOnMeta = const VerificationMeta(
    'closedOn',
  );
  @override
  late final GeneratedColumn<String> closedOn = GeneratedColumn<String>(
    'closed_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    goalId,
    description,
    reason,
    closedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredGoalProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('closed_on')) {
      context.handle(
        _closedOnMeta,
        closedOn.isAcceptableOrUnknown(data['closed_on']!, _closedOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, goalId};
  @override
  StoredGoalProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredGoalProfile(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      closedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closed_on'],
      ),
    );
  }

  @override
  $GoalProfilesTable createAlias(String alias) {
    return $GoalProfilesTable(attachedDatabase, alias);
  }
}

class StoredGoalProfile extends DataClass
    implements Insertable<StoredGoalProfile> {
  final String kind;
  final int goalId;
  final String? description;
  final String? reason;
  final String? closedOn;
  const StoredGoalProfile({
    required this.kind,
    required this.goalId,
    this.description,
    this.reason,
    this.closedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['goal_id'] = Variable<int>(goalId);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || closedOn != null) {
      map['closed_on'] = Variable<String>(closedOn);
    }
    return map;
  }

  GoalProfilesCompanion toCompanion(bool nullToAbsent) {
    return GoalProfilesCompanion(
      kind: Value(kind),
      goalId: Value(goalId),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      closedOn: closedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(closedOn),
    );
  }

  factory StoredGoalProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredGoalProfile(
      kind: serializer.fromJson<String>(json['kind']),
      goalId: serializer.fromJson<int>(json['goalId']),
      description: serializer.fromJson<String?>(json['description']),
      reason: serializer.fromJson<String?>(json['reason']),
      closedOn: serializer.fromJson<String?>(json['closedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'goalId': serializer.toJson<int>(goalId),
      'description': serializer.toJson<String?>(description),
      'reason': serializer.toJson<String?>(reason),
      'closedOn': serializer.toJson<String?>(closedOn),
    };
  }

  StoredGoalProfile copyWith({
    String? kind,
    int? goalId,
    Value<String?> description = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<String?> closedOn = const Value.absent(),
  }) => StoredGoalProfile(
    kind: kind ?? this.kind,
    goalId: goalId ?? this.goalId,
    description: description.present ? description.value : this.description,
    reason: reason.present ? reason.value : this.reason,
    closedOn: closedOn.present ? closedOn.value : this.closedOn,
  );
  StoredGoalProfile copyWithCompanion(GoalProfilesCompanion data) {
    return StoredGoalProfile(
      kind: data.kind.present ? data.kind.value : this.kind,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      description: data.description.present
          ? data.description.value
          : this.description,
      reason: data.reason.present ? data.reason.value : this.reason,
      closedOn: data.closedOn.present ? data.closedOn.value : this.closedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredGoalProfile(')
          ..write('kind: $kind, ')
          ..write('goalId: $goalId, ')
          ..write('description: $description, ')
          ..write('reason: $reason, ')
          ..write('closedOn: $closedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, goalId, description, reason, closedOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredGoalProfile &&
          other.kind == this.kind &&
          other.goalId == this.goalId &&
          other.description == this.description &&
          other.reason == this.reason &&
          other.closedOn == this.closedOn);
}

class GoalProfilesCompanion extends UpdateCompanion<StoredGoalProfile> {
  final Value<String> kind;
  final Value<int> goalId;
  final Value<String?> description;
  final Value<String?> reason;
  final Value<String?> closedOn;
  final Value<int> rowid;
  const GoalProfilesCompanion({
    this.kind = const Value.absent(),
    this.goalId = const Value.absent(),
    this.description = const Value.absent(),
    this.reason = const Value.absent(),
    this.closedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalProfilesCompanion.insert({
    required String kind,
    required int goalId,
    this.description = const Value.absent(),
    this.reason = const Value.absent(),
    this.closedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       goalId = Value(goalId);
  static Insertable<StoredGoalProfile> custom({
    Expression<String>? kind,
    Expression<int>? goalId,
    Expression<String>? description,
    Expression<String>? reason,
    Expression<String>? closedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (goalId != null) 'goal_id': goalId,
      if (description != null) 'description': description,
      if (reason != null) 'reason': reason,
      if (closedOn != null) 'closed_on': closedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalProfilesCompanion copyWith({
    Value<String>? kind,
    Value<int>? goalId,
    Value<String?>? description,
    Value<String?>? reason,
    Value<String?>? closedOn,
    Value<int>? rowid,
  }) {
    return GoalProfilesCompanion(
      kind: kind ?? this.kind,
      goalId: goalId ?? this.goalId,
      description: description ?? this.description,
      reason: reason ?? this.reason,
      closedOn: closedOn ?? this.closedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (closedOn.present) {
      map['closed_on'] = Variable<String>(closedOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalProfilesCompanion(')
          ..write('kind: $kind, ')
          ..write('goalId: $goalId, ')
          ..write('description: $description, ')
          ..write('reason: $reason, ')
          ..write('closedOn: $closedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalFieldsTable extends JournalFields
    with TableInfo<$JournalFieldsTable, StoredJournalField> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalFieldsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldKindMeta = const VerificationMeta(
    'fieldKind',
  );
  @override
  late final GeneratedColumn<String> fieldKind = GeneratedColumn<String>(
    'field_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _retiredOnMeta = const VerificationMeta(
    'retiredOn',
  );
  @override
  late final GeneratedColumn<String> retiredOn = GeneratedColumn<String>(
    'retired_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    goalId,
    fieldKind,
    label,
    unit,
    retiredOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_fields';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredJournalField> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('field_kind')) {
      context.handle(
        _fieldKindMeta,
        fieldKind.isAcceptableOrUnknown(data['field_kind']!, _fieldKindMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldKindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('retired_on')) {
      context.handle(
        _retiredOnMeta,
        retiredOn.isAcceptableOrUnknown(data['retired_on']!, _retiredOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {kind, goalId, id},
  ];
  @override
  StoredJournalField map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredJournalField(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      fieldKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_kind'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      retiredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}retired_on'],
      ),
    );
  }

  @override
  $JournalFieldsTable createAlias(String alias) {
    return $JournalFieldsTable(attachedDatabase, alias);
  }
}

class StoredJournalField extends DataClass
    implements Insertable<StoredJournalField> {
  final int id;
  final String kind;
  final int goalId;
  final String fieldKind;
  final String label;
  final String? unit;
  final String? retiredOn;
  const StoredJournalField({
    required this.id,
    required this.kind,
    required this.goalId,
    required this.fieldKind,
    required this.label,
    this.unit,
    this.retiredOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['goal_id'] = Variable<int>(goalId);
    map['field_kind'] = Variable<String>(fieldKind);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || retiredOn != null) {
      map['retired_on'] = Variable<String>(retiredOn);
    }
    return map;
  }

  JournalFieldsCompanion toCompanion(bool nullToAbsent) {
    return JournalFieldsCompanion(
      id: Value(id),
      kind: Value(kind),
      goalId: Value(goalId),
      fieldKind: Value(fieldKind),
      label: Value(label),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      retiredOn: retiredOn == null && nullToAbsent
          ? const Value.absent()
          : Value(retiredOn),
    );
  }

  factory StoredJournalField.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredJournalField(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      goalId: serializer.fromJson<int>(json['goalId']),
      fieldKind: serializer.fromJson<String>(json['fieldKind']),
      label: serializer.fromJson<String>(json['label']),
      unit: serializer.fromJson<String?>(json['unit']),
      retiredOn: serializer.fromJson<String?>(json['retiredOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'goalId': serializer.toJson<int>(goalId),
      'fieldKind': serializer.toJson<String>(fieldKind),
      'label': serializer.toJson<String>(label),
      'unit': serializer.toJson<String?>(unit),
      'retiredOn': serializer.toJson<String?>(retiredOn),
    };
  }

  StoredJournalField copyWith({
    int? id,
    String? kind,
    int? goalId,
    String? fieldKind,
    String? label,
    Value<String?> unit = const Value.absent(),
    Value<String?> retiredOn = const Value.absent(),
  }) => StoredJournalField(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    goalId: goalId ?? this.goalId,
    fieldKind: fieldKind ?? this.fieldKind,
    label: label ?? this.label,
    unit: unit.present ? unit.value : this.unit,
    retiredOn: retiredOn.present ? retiredOn.value : this.retiredOn,
  );
  StoredJournalField copyWithCompanion(JournalFieldsCompanion data) {
    return StoredJournalField(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      fieldKind: data.fieldKind.present ? data.fieldKind.value : this.fieldKind,
      label: data.label.present ? data.label.value : this.label,
      unit: data.unit.present ? data.unit.value : this.unit,
      retiredOn: data.retiredOn.present ? data.retiredOn.value : this.retiredOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredJournalField(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('goalId: $goalId, ')
          ..write('fieldKind: $fieldKind, ')
          ..write('label: $label, ')
          ..write('unit: $unit, ')
          ..write('retiredOn: $retiredOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, kind, goalId, fieldKind, label, unit, retiredOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredJournalField &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.goalId == this.goalId &&
          other.fieldKind == this.fieldKind &&
          other.label == this.label &&
          other.unit == this.unit &&
          other.retiredOn == this.retiredOn);
}

class JournalFieldsCompanion extends UpdateCompanion<StoredJournalField> {
  final Value<int> id;
  final Value<String> kind;
  final Value<int> goalId;
  final Value<String> fieldKind;
  final Value<String> label;
  final Value<String?> unit;
  final Value<String?> retiredOn;
  const JournalFieldsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.goalId = const Value.absent(),
    this.fieldKind = const Value.absent(),
    this.label = const Value.absent(),
    this.unit = const Value.absent(),
    this.retiredOn = const Value.absent(),
  });
  JournalFieldsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required int goalId,
    required String fieldKind,
    required String label,
    this.unit = const Value.absent(),
    this.retiredOn = const Value.absent(),
  }) : kind = Value(kind),
       goalId = Value(goalId),
       fieldKind = Value(fieldKind),
       label = Value(label);
  static Insertable<StoredJournalField> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? goalId,
    Expression<String>? fieldKind,
    Expression<String>? label,
    Expression<String>? unit,
    Expression<String>? retiredOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (goalId != null) 'goal_id': goalId,
      if (fieldKind != null) 'field_kind': fieldKind,
      if (label != null) 'label': label,
      if (unit != null) 'unit': unit,
      if (retiredOn != null) 'retired_on': retiredOn,
    });
  }

  JournalFieldsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<int>? goalId,
    Value<String>? fieldKind,
    Value<String>? label,
    Value<String?>? unit,
    Value<String?>? retiredOn,
  }) {
    return JournalFieldsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      goalId: goalId ?? this.goalId,
      fieldKind: fieldKind ?? this.fieldKind,
      label: label ?? this.label,
      unit: unit ?? this.unit,
      retiredOn: retiredOn ?? this.retiredOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (fieldKind.present) {
      map['field_kind'] = Variable<String>(fieldKind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (retiredOn.present) {
      map['retired_on'] = Variable<String>(retiredOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalFieldsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('goalId: $goalId, ')
          ..write('fieldKind: $fieldKind, ')
          ..write('label: $label, ')
          ..write('unit: $unit, ')
          ..write('retiredOn: $retiredOn')
          ..write(')'))
        .toString();
  }
}

class $JournalEntriesTable extends JournalEntries
    with TableInfo<$JournalEntriesTable, StoredJournalEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMicrosMeta = const VerificationMeta(
    'recordedAtMicros',
  );
  @override
  late final GeneratedColumn<int> recordedAtMicros = GeneratedColumn<int>(
    'recorded_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    goalId,
    day,
    recordedAtMicros,
    updatedAtMicros,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredJournalEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('recorded_at_micros')) {
      context.handle(
        _recordedAtMicrosMeta,
        recordedAtMicros.isAcceptableOrUnknown(
          data['recorded_at_micros']!,
          _recordedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMicrosMeta);
    }
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {kind, goalId, id},
  ];
  @override
  StoredJournalEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredJournalEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      recordedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at_micros'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $JournalEntriesTable createAlias(String alias) {
    return $JournalEntriesTable(attachedDatabase, alias);
  }
}

class StoredJournalEntry extends DataClass
    implements Insertable<StoredJournalEntry> {
  final int id;
  final String kind;
  final int goalId;
  final String day;
  final int recordedAtMicros;
  final int updatedAtMicros;
  final String? note;
  const StoredJournalEntry({
    required this.id,
    required this.kind,
    required this.goalId,
    required this.day,
    required this.recordedAtMicros,
    required this.updatedAtMicros,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['goal_id'] = Variable<int>(goalId);
    map['day'] = Variable<String>(day);
    map['recorded_at_micros'] = Variable<int>(recordedAtMicros);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  JournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return JournalEntriesCompanion(
      id: Value(id),
      kind: Value(kind),
      goalId: Value(goalId),
      day: Value(day),
      recordedAtMicros: Value(recordedAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory StoredJournalEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredJournalEntry(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      goalId: serializer.fromJson<int>(json['goalId']),
      day: serializer.fromJson<String>(json['day']),
      recordedAtMicros: serializer.fromJson<int>(json['recordedAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'goalId': serializer.toJson<int>(goalId),
      'day': serializer.toJson<String>(day),
      'recordedAtMicros': serializer.toJson<int>(recordedAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
      'note': serializer.toJson<String?>(note),
    };
  }

  StoredJournalEntry copyWith({
    int? id,
    String? kind,
    int? goalId,
    String? day,
    int? recordedAtMicros,
    int? updatedAtMicros,
    Value<String?> note = const Value.absent(),
  }) => StoredJournalEntry(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    goalId: goalId ?? this.goalId,
    day: day ?? this.day,
    recordedAtMicros: recordedAtMicros ?? this.recordedAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    note: note.present ? note.value : this.note,
  );
  StoredJournalEntry copyWithCompanion(JournalEntriesCompanion data) {
    return StoredJournalEntry(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      day: data.day.present ? data.day.value : this.day,
      recordedAtMicros: data.recordedAtMicros.present
          ? data.recordedAtMicros.value
          : this.recordedAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredJournalEntry(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('goalId: $goalId, ')
          ..write('day: $day, ')
          ..write('recordedAtMicros: $recordedAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    goalId,
    day,
    recordedAtMicros,
    updatedAtMicros,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredJournalEntry &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.goalId == this.goalId &&
          other.day == this.day &&
          other.recordedAtMicros == this.recordedAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros &&
          other.note == this.note);
}

class JournalEntriesCompanion extends UpdateCompanion<StoredJournalEntry> {
  final Value<int> id;
  final Value<String> kind;
  final Value<int> goalId;
  final Value<String> day;
  final Value<int> recordedAtMicros;
  final Value<int> updatedAtMicros;
  final Value<String?> note;
  const JournalEntriesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.goalId = const Value.absent(),
    this.day = const Value.absent(),
    this.recordedAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
    this.note = const Value.absent(),
  });
  JournalEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required int goalId,
    required String day,
    required int recordedAtMicros,
    required int updatedAtMicros,
    this.note = const Value.absent(),
  }) : kind = Value(kind),
       goalId = Value(goalId),
       day = Value(day),
       recordedAtMicros = Value(recordedAtMicros),
       updatedAtMicros = Value(updatedAtMicros);
  static Insertable<StoredJournalEntry> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? goalId,
    Expression<String>? day,
    Expression<int>? recordedAtMicros,
    Expression<int>? updatedAtMicros,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (goalId != null) 'goal_id': goalId,
      if (day != null) 'day': day,
      if (recordedAtMicros != null) 'recorded_at_micros': recordedAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
      if (note != null) 'note': note,
    });
  }

  JournalEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<int>? goalId,
    Value<String>? day,
    Value<int>? recordedAtMicros,
    Value<int>? updatedAtMicros,
    Value<String?>? note,
  }) {
    return JournalEntriesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      goalId: goalId ?? this.goalId,
      day: day ?? this.day,
      recordedAtMicros: recordedAtMicros ?? this.recordedAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (recordedAtMicros.present) {
      map['recorded_at_micros'] = Variable<int>(recordedAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntriesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('goalId: $goalId, ')
          ..write('day: $day, ')
          ..write('recordedAtMicros: $recordedAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $JournalValuesTable extends JournalValues
    with TableInfo<$JournalValuesTable, StoredJournalValue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldIdMeta = const VerificationMeta(
    'fieldId',
  );
  @override
  late final GeneratedColumn<int> fieldId = GeneratedColumn<int>(
    'field_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedMeta = const VerificationMeta(
    'checked',
  );
  @override
  late final GeneratedColumn<bool> checked = GeneratedColumn<bool>(
    'checked',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("checked" IN (0, 1))',
    ),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    goalId,
    entryId,
    fieldId,
    amount,
    checked,
    body,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredJournalValue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('field_id')) {
      context.handle(
        _fieldIdMeta,
        fieldId.isAcceptableOrUnknown(data['field_id']!, _fieldIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('checked')) {
      context.handle(
        _checkedMeta,
        checked.isAcceptableOrUnknown(data['checked']!, _checkedMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId, fieldId};
  @override
  StoredJournalValue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredJournalValue(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      )!,
      fieldId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}field_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      checked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}checked'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      ),
    );
  }

  @override
  $JournalValuesTable createAlias(String alias) {
    return $JournalValuesTable(attachedDatabase, alias);
  }
}

class StoredJournalValue extends DataClass
    implements Insertable<StoredJournalValue> {
  final String kind;
  final int goalId;
  final int entryId;
  final int fieldId;
  final int? amount;
  final bool? checked;
  final String? body;
  const StoredJournalValue({
    required this.kind,
    required this.goalId,
    required this.entryId,
    required this.fieldId,
    this.amount,
    this.checked,
    this.body,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['goal_id'] = Variable<int>(goalId);
    map['entry_id'] = Variable<int>(entryId);
    map['field_id'] = Variable<int>(fieldId);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || checked != null) {
      map['checked'] = Variable<bool>(checked);
    }
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    return map;
  }

  JournalValuesCompanion toCompanion(bool nullToAbsent) {
    return JournalValuesCompanion(
      kind: Value(kind),
      goalId: Value(goalId),
      entryId: Value(entryId),
      fieldId: Value(fieldId),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      checked: checked == null && nullToAbsent
          ? const Value.absent()
          : Value(checked),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
    );
  }

  factory StoredJournalValue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredJournalValue(
      kind: serializer.fromJson<String>(json['kind']),
      goalId: serializer.fromJson<int>(json['goalId']),
      entryId: serializer.fromJson<int>(json['entryId']),
      fieldId: serializer.fromJson<int>(json['fieldId']),
      amount: serializer.fromJson<int?>(json['amount']),
      checked: serializer.fromJson<bool?>(json['checked']),
      body: serializer.fromJson<String?>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'goalId': serializer.toJson<int>(goalId),
      'entryId': serializer.toJson<int>(entryId),
      'fieldId': serializer.toJson<int>(fieldId),
      'amount': serializer.toJson<int?>(amount),
      'checked': serializer.toJson<bool?>(checked),
      'body': serializer.toJson<String?>(body),
    };
  }

  StoredJournalValue copyWith({
    String? kind,
    int? goalId,
    int? entryId,
    int? fieldId,
    Value<int?> amount = const Value.absent(),
    Value<bool?> checked = const Value.absent(),
    Value<String?> body = const Value.absent(),
  }) => StoredJournalValue(
    kind: kind ?? this.kind,
    goalId: goalId ?? this.goalId,
    entryId: entryId ?? this.entryId,
    fieldId: fieldId ?? this.fieldId,
    amount: amount.present ? amount.value : this.amount,
    checked: checked.present ? checked.value : this.checked,
    body: body.present ? body.value : this.body,
  );
  StoredJournalValue copyWithCompanion(JournalValuesCompanion data) {
    return StoredJournalValue(
      kind: data.kind.present ? data.kind.value : this.kind,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      fieldId: data.fieldId.present ? data.fieldId.value : this.fieldId,
      amount: data.amount.present ? data.amount.value : this.amount,
      checked: data.checked.present ? data.checked.value : this.checked,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredJournalValue(')
          ..write('kind: $kind, ')
          ..write('goalId: $goalId, ')
          ..write('entryId: $entryId, ')
          ..write('fieldId: $fieldId, ')
          ..write('amount: $amount, ')
          ..write('checked: $checked, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(kind, goalId, entryId, fieldId, amount, checked, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredJournalValue &&
          other.kind == this.kind &&
          other.goalId == this.goalId &&
          other.entryId == this.entryId &&
          other.fieldId == this.fieldId &&
          other.amount == this.amount &&
          other.checked == this.checked &&
          other.body == this.body);
}

class JournalValuesCompanion extends UpdateCompanion<StoredJournalValue> {
  final Value<String> kind;
  final Value<int> goalId;
  final Value<int> entryId;
  final Value<int> fieldId;
  final Value<int?> amount;
  final Value<bool?> checked;
  final Value<String?> body;
  final Value<int> rowid;
  const JournalValuesCompanion({
    this.kind = const Value.absent(),
    this.goalId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.fieldId = const Value.absent(),
    this.amount = const Value.absent(),
    this.checked = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalValuesCompanion.insert({
    required String kind,
    required int goalId,
    required int entryId,
    required int fieldId,
    this.amount = const Value.absent(),
    this.checked = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       goalId = Value(goalId),
       entryId = Value(entryId),
       fieldId = Value(fieldId);
  static Insertable<StoredJournalValue> custom({
    Expression<String>? kind,
    Expression<int>? goalId,
    Expression<int>? entryId,
    Expression<int>? fieldId,
    Expression<int>? amount,
    Expression<bool>? checked,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (goalId != null) 'goal_id': goalId,
      if (entryId != null) 'entry_id': entryId,
      if (fieldId != null) 'field_id': fieldId,
      if (amount != null) 'amount': amount,
      if (checked != null) 'checked': checked,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalValuesCompanion copyWith({
    Value<String>? kind,
    Value<int>? goalId,
    Value<int>? entryId,
    Value<int>? fieldId,
    Value<int?>? amount,
    Value<bool?>? checked,
    Value<String?>? body,
    Value<int>? rowid,
  }) {
    return JournalValuesCompanion(
      kind: kind ?? this.kind,
      goalId: goalId ?? this.goalId,
      entryId: entryId ?? this.entryId,
      fieldId: fieldId ?? this.fieldId,
      amount: amount ?? this.amount,
      checked: checked ?? this.checked,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (fieldId.present) {
      map['field_id'] = Variable<int>(fieldId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (checked.present) {
      map['checked'] = Variable<bool>(checked.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalValuesCompanion(')
          ..write('kind: $kind, ')
          ..write('goalId: $goalId, ')
          ..write('entryId: $entryId, ')
          ..write('fieldId: $fieldId, ')
          ..write('amount: $amount, ')
          ..write('checked: $checked, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$GoalDatabase extends GeneratedDatabase {
  _$GoalDatabase(QueryExecutor e) : super(e);
  $GoalDatabaseManager get managers => $GoalDatabaseManager(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $ContributionsTable contributions = $ContributionsTable(this);
  late final $GoalRevisionsTable goalRevisions = $GoalRevisionsTable(this);
  late final $DailyHabitsTable dailyHabits = $DailyHabitsTable(this);
  late final $DailyHabitChecksTable dailyHabitChecks = $DailyHabitChecksTable(
    this,
  );
  late final $ManualGoalsTable manualGoals = $ManualGoalsTable(this);
  late final $ManualActivitiesTable manualActivities = $ManualActivitiesTable(
    this,
  );
  late final $LatestValueGoalsTable latestValueGoals = $LatestValueGoalsTable(
    this,
  );
  late final $MeasurementsTable measurements = $MeasurementsTable(this);
  late final $GoalProfilesTable goalProfiles = $GoalProfilesTable(this);
  late final $JournalFieldsTable journalFields = $JournalFieldsTable(this);
  late final $JournalEntriesTable journalEntries = $JournalEntriesTable(this);
  late final $JournalValuesTable journalValues = $JournalValuesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    goals,
    contributions,
    goalRevisions,
    dailyHabits,
    dailyHabitChecks,
    manualGoals,
    manualActivities,
    latestValueGoals,
    measurements,
    goalProfiles,
    journalFields,
    journalEntries,
    journalValues,
  ];
}

typedef $$GoalsTableCreateCompanionBuilder = GoalsCompanion Function({
  Value<int> id,
  required String name,
  required int target,
  required String startsOn,
  Value<String?> endsOn,
});
typedef $$GoalsTableUpdateCompanionBuilder = GoalsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> target,
  Value<String> startsOn,
  Value<String?> endsOn,
});

final class $$GoalsTableReferences
    extends BaseReferences<_$GoalDatabase, $GoalsTable, StoredGoal> {
  $$GoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ContributionsTable, List<StoredContribution>>
  _contributionsRefsTable(_$GoalDatabase db) => MultiTypedResultKey.fromTable(
    db.contributions,
    aliasName: 'goals__id__contributions__goal_id',
  );

  $$ContributionsTableProcessedTableManager get contributionsRefs {
    final manager = $$ContributionsTableTableManager(
      $_db,
      $_db.contributions,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_contributionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GoalRevisionsTable, List<StoredGoalRevision>>
  _goalRevisionsRefsTable(_$GoalDatabase db) => MultiTypedResultKey.fromTable(
    db.goalRevisions,
    aliasName: 'goals__id__goal_revisions__goal_id',
  );

  $$GoalRevisionsTableProcessedTableManager get goalRevisionsRefs {
    final manager = $$GoalRevisionsTableTableManager(
      $_db,
      $_db.goalRevisions,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_goalRevisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GoalsTableFilterComposer extends Composer<_$GoalDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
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

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> contributionsRefs(
    Expression<bool> Function($$ContributionsTableFilterComposer f) f,
  ) {
    final $$ContributionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contributions,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContributionsTableFilterComposer(
            $db: $db,
            $table: $db.contributions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> goalRevisionsRefs(
    Expression<bool> Function($$GoalRevisionsTableFilterComposer f) f,
  ) {
    final $$GoalRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalRevisions,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.goalRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GoalsTableOrderingComposer
    extends Composer<_$GoalDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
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

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$GoalDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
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

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get startsOn =>
      $composableBuilder(column: $table.startsOn, builder: (column) => column);

  GeneratedColumn<String> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  Expression<T> contributionsRefs<T extends Object>(
    Expression<T> Function($$ContributionsTableAnnotationComposer a) f,
  ) {
    final $$ContributionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contributions,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContributionsTableAnnotationComposer(
            $db: $db,
            $table: $db.contributions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> goalRevisionsRefs<T extends Object>(
    Expression<T> Function($$GoalRevisionsTableAnnotationComposer a) f,
  ) {
    final $$GoalRevisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalRevisions,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalRevisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.goalRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $GoalsTable,
          StoredGoal,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (StoredGoal, $$GoalsTableReferences),
          StoredGoal,
          PrefetchHooks Function({
            bool contributionsRefs,
            bool goalRevisionsRefs,
          })
        > {
  $$GoalsTableTableManager(_$GoalDatabase db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<String> startsOn = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                name: name,
                target: target,
                startsOn: startsOn,
                endsOn: endsOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int target,
                required String startsOn,
                Value<String?> endsOn = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                name: name,
                target: target,
                startsOn: startsOn,
                endsOn: endsOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalsTable, StoredGoal>(table),
                  $$GoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({contributionsRefs = false, goalRevisionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (contributionsRefs) db.contributions,
                    if (goalRevisionsRefs) db.goalRevisions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (contributionsRefs)
                        await $_getPrefetchedDataByColumns<
                          StoredGoal,
                          $GoalsTable,
                          StoredContribution,
                          $ContributionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GoalsTableReferences
                              ._contributionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GoalsTableReferences(
                                db,
                                table,
                                p0,
                              ).contributionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'goal_id',
                          typedResults: items,
                        ),
                      if (goalRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          StoredGoal,
                          $GoalsTable,
                          StoredGoalRevision,
                          $GoalRevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GoalsTableReferences
                              ._goalRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GoalsTableReferences(
                                db,
                                table,
                                p0,
                              ).goalRevisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'goal_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $GoalsTable,
      StoredGoal,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (StoredGoal, $$GoalsTableReferences),
      StoredGoal,
      PrefetchHooks Function({bool contributionsRefs, bool goalRevisionsRefs})
    >;
typedef $$ContributionsTableCreateCompanionBuilder =
    ContributionsCompanion Function({
      Value<int> id,
      required int goalId,
      required String day,
      required int count,
    });
typedef $$ContributionsTableUpdateCompanionBuilder =
    ContributionsCompanion Function({
      Value<int> id,
      Value<int> goalId,
      Value<String> day,
      Value<int> count,
    });

final class $$ContributionsTableReferences
    extends
        BaseReferences<
          _$GoalDatabase,
          $ContributionsTable,
          StoredContribution
        > {
  $$ContributionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GoalsTable _goalIdTable(_$GoalDatabase db) =>
      db.goals.createAlias('contributions__goal_id__goals__id');

  $$GoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<int>('goal_id')!;

    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ContributionsTableFilterComposer
    extends Composer<_$GoalDatabase, $ContributionsTable> {
  $$ContributionsTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContributionsTableOrderingComposer
    extends Composer<_$GoalDatabase, $ContributionsTable> {
  $$ContributionsTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContributionsTableAnnotationComposer
    extends Composer<_$GoalDatabase, $ContributionsTable> {
  $$ContributionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContributionsTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $ContributionsTable,
          StoredContribution,
          $$ContributionsTableFilterComposer,
          $$ContributionsTableOrderingComposer,
          $$ContributionsTableAnnotationComposer,
          $$ContributionsTableCreateCompanionBuilder,
          $$ContributionsTableUpdateCompanionBuilder,
          (StoredContribution, $$ContributionsTableReferences),
          StoredContribution,
          PrefetchHooks Function({bool goalId})
        > {
  $$ContributionsTableTableManager(_$GoalDatabase db, $ContributionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContributionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContributionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContributionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> goalId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> count = const Value.absent(),
              }) => ContributionsCompanion(
                id: id,
                goalId: goalId,
                day: day,
                count: count,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int goalId,
                required String day,
                required int count,
              }) => ContributionsCompanion.insert(
                id: id,
                goalId: goalId,
                day: day,
                count: count,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContributionsTable, StoredContribution>(table),
                  $$ContributionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (goalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.goalId,
                        referencedTable: $$ContributionsTableReferences
                            ._goalIdTable(db),
                        referencedColumn: $$ContributionsTableReferences
                            ._goalIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ContributionsTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $ContributionsTable,
      StoredContribution,
      $$ContributionsTableFilterComposer,
      $$ContributionsTableOrderingComposer,
      $$ContributionsTableAnnotationComposer,
      $$ContributionsTableCreateCompanionBuilder,
      $$ContributionsTableUpdateCompanionBuilder,
      (StoredContribution, $$ContributionsTableReferences),
      StoredContribution,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$GoalRevisionsTableCreateCompanionBuilder =
    GoalRevisionsCompanion Function({
      Value<int> id,
      required int goalId,
      required String effectiveOn,
      required int target,
      Value<String?> endsOn,
    });
typedef $$GoalRevisionsTableUpdateCompanionBuilder =
    GoalRevisionsCompanion Function({
      Value<int> id,
      Value<int> goalId,
      Value<String> effectiveOn,
      Value<int> target,
      Value<String?> endsOn,
    });

final class $$GoalRevisionsTableReferences
    extends
        BaseReferences<
          _$GoalDatabase,
          $GoalRevisionsTable,
          StoredGoalRevision
        > {
  $$GoalRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GoalsTable _goalIdTable(_$GoalDatabase db) =>
      db.goals.createAlias('goal_revisions__goal_id__goals__id');

  $$GoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<int>('goal_id')!;

    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GoalRevisionsTableFilterComposer
    extends Composer<_$GoalDatabase, $GoalRevisionsTable> {
  $$GoalRevisionsTableFilterComposer({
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

  ColumnFilters<String> get effectiveOn => $composableBuilder(
    column: $table.effectiveOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnFilters(column),
  );

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalRevisionsTableOrderingComposer
    extends Composer<_$GoalDatabase, $GoalRevisionsTable> {
  $$GoalRevisionsTableOrderingComposer({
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

  ColumnOrderings<String> get effectiveOn => $composableBuilder(
    column: $table.effectiveOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalRevisionsTableAnnotationComposer
    extends Composer<_$GoalDatabase, $GoalRevisionsTable> {
  $$GoalRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get effectiveOn => $composableBuilder(
    column: $table.effectiveOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalRevisionsTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $GoalRevisionsTable,
          StoredGoalRevision,
          $$GoalRevisionsTableFilterComposer,
          $$GoalRevisionsTableOrderingComposer,
          $$GoalRevisionsTableAnnotationComposer,
          $$GoalRevisionsTableCreateCompanionBuilder,
          $$GoalRevisionsTableUpdateCompanionBuilder,
          (StoredGoalRevision, $$GoalRevisionsTableReferences),
          StoredGoalRevision,
          PrefetchHooks Function({bool goalId})
        > {
  $$GoalRevisionsTableTableManager(_$GoalDatabase db, $GoalRevisionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalRevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> goalId = const Value.absent(),
                Value<String> effectiveOn = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
              }) => GoalRevisionsCompanion(
                id: id,
                goalId: goalId,
                effectiveOn: effectiveOn,
                target: target,
                endsOn: endsOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int goalId,
                required String effectiveOn,
                required int target,
                Value<String?> endsOn = const Value.absent(),
              }) => GoalRevisionsCompanion.insert(
                id: id,
                goalId: goalId,
                effectiveOn: effectiveOn,
                target: target,
                endsOn: endsOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalRevisionsTable, StoredGoalRevision>(table),
                  $$GoalRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (goalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.goalId,
                        referencedTable: $$GoalRevisionsTableReferences
                            ._goalIdTable(db),
                        referencedColumn: $$GoalRevisionsTableReferences
                            ._goalIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GoalRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $GoalRevisionsTable,
      StoredGoalRevision,
      $$GoalRevisionsTableFilterComposer,
      $$GoalRevisionsTableOrderingComposer,
      $$GoalRevisionsTableAnnotationComposer,
      $$GoalRevisionsTableCreateCompanionBuilder,
      $$GoalRevisionsTableUpdateCompanionBuilder,
      (StoredGoalRevision, $$GoalRevisionsTableReferences),
      StoredGoalRevision,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$DailyHabitsTableCreateCompanionBuilder =
    DailyHabitsCompanion Function({
      Value<int> id,
      required String name,
      required String startsOn,
      Value<String?> endsOn,
    });
typedef $$DailyHabitsTableUpdateCompanionBuilder =
    DailyHabitsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> startsOn,
      Value<String?> endsOn,
    });

final class $$DailyHabitsTableReferences
    extends
        BaseReferences<_$GoalDatabase, $DailyHabitsTable, StoredDailyHabit> {
  $$DailyHabitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $DailyHabitChecksTable,
    List<StoredDailyHabitCheck>
  >
  _dailyHabitChecksRefsTable(_$GoalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.dailyHabitChecks,
        aliasName: 'daily_habits__id__daily_habit_checks__habit_id',
      );

  $$DailyHabitChecksTableProcessedTableManager get dailyHabitChecksRefs {
    final manager = $$DailyHabitChecksTableTableManager(
      $_db,
      $_db.dailyHabitChecks,
    ).filter((f) => f.habitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _dailyHabitChecksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DailyHabitsTableFilterComposer
    extends Composer<_$GoalDatabase, $DailyHabitsTable> {
  $$DailyHabitsTableFilterComposer({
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

  ColumnFilters<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> dailyHabitChecksRefs(
    Expression<bool> Function($$DailyHabitChecksTableFilterComposer f) f,
  ) {
    final $$DailyHabitChecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyHabitChecks,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyHabitChecksTableFilterComposer(
            $db: $db,
            $table: $db.dailyHabitChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DailyHabitsTableOrderingComposer
    extends Composer<_$GoalDatabase, $DailyHabitsTable> {
  $$DailyHabitsTableOrderingComposer({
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

  ColumnOrderings<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyHabitsTableAnnotationComposer
    extends Composer<_$GoalDatabase, $DailyHabitsTable> {
  $$DailyHabitsTableAnnotationComposer({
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

  GeneratedColumn<String> get startsOn =>
      $composableBuilder(column: $table.startsOn, builder: (column) => column);

  GeneratedColumn<String> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  Expression<T> dailyHabitChecksRefs<T extends Object>(
    Expression<T> Function($$DailyHabitChecksTableAnnotationComposer a) f,
  ) {
    final $$DailyHabitChecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyHabitChecks,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyHabitChecksTableAnnotationComposer(
            $db: $db,
            $table: $db.dailyHabitChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DailyHabitsTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $DailyHabitsTable,
          StoredDailyHabit,
          $$DailyHabitsTableFilterComposer,
          $$DailyHabitsTableOrderingComposer,
          $$DailyHabitsTableAnnotationComposer,
          $$DailyHabitsTableCreateCompanionBuilder,
          $$DailyHabitsTableUpdateCompanionBuilder,
          (StoredDailyHabit, $$DailyHabitsTableReferences),
          StoredDailyHabit,
          PrefetchHooks Function({bool dailyHabitChecksRefs})
        > {
  $$DailyHabitsTableTableManager(_$GoalDatabase db, $DailyHabitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyHabitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyHabitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyHabitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> startsOn = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
              }) => DailyHabitsCompanion(
                id: id,
                name: name,
                startsOn: startsOn,
                endsOn: endsOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String startsOn,
                Value<String?> endsOn = const Value.absent(),
              }) => DailyHabitsCompanion.insert(
                id: id,
                name: name,
                startsOn: startsOn,
                endsOn: endsOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyHabitsTable, StoredDailyHabit>(table),
                  $$DailyHabitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dailyHabitChecksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (dailyHabitChecksRefs) db.dailyHabitChecks,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (dailyHabitChecksRefs)
                    await $_getPrefetchedDataByColumns<
                      StoredDailyHabit,
                      $DailyHabitsTable,
                      StoredDailyHabitCheck,
                      $DailyHabitChecksTable
                    >(
                      currentTable: table,
                      referencedTable: $$DailyHabitsTableReferences
                          ._dailyHabitChecksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DailyHabitsTableReferences(
                            db,
                            table,
                            p0,
                          ).dailyHabitChecksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'habit_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DailyHabitsTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $DailyHabitsTable,
      StoredDailyHabit,
      $$DailyHabitsTableFilterComposer,
      $$DailyHabitsTableOrderingComposer,
      $$DailyHabitsTableAnnotationComposer,
      $$DailyHabitsTableCreateCompanionBuilder,
      $$DailyHabitsTableUpdateCompanionBuilder,
      (StoredDailyHabit, $$DailyHabitsTableReferences),
      StoredDailyHabit,
      PrefetchHooks Function({bool dailyHabitChecksRefs})
    >;
typedef $$DailyHabitChecksTableCreateCompanionBuilder =
    DailyHabitChecksCompanion Function({
      required int habitId,
      required String day,
      required bool performed,
      Value<int> rowid,
    });
typedef $$DailyHabitChecksTableUpdateCompanionBuilder =
    DailyHabitChecksCompanion Function({
      Value<int> habitId,
      Value<String> day,
      Value<bool> performed,
      Value<int> rowid,
    });

final class $$DailyHabitChecksTableReferences
    extends
        BaseReferences<
          _$GoalDatabase,
          $DailyHabitChecksTable,
          StoredDailyHabitCheck
        > {
  $$DailyHabitChecksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DailyHabitsTable _habitIdTable(_$GoalDatabase db) => db.dailyHabits
      .createAlias('daily_habit_checks__habit_id__daily_habits__id');

  $$DailyHabitsTableProcessedTableManager get habitId {
    final $_column = $_itemColumn<int>('habit_id')!;

    final manager = $$DailyHabitsTableTableManager(
      $_db,
      $_db.dailyHabits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_habitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DailyHabitChecksTableFilterComposer
    extends Composer<_$GoalDatabase, $DailyHabitChecksTable> {
  $$DailyHabitChecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get performed => $composableBuilder(
    column: $table.performed,
    builder: (column) => ColumnFilters(column),
  );

  $$DailyHabitsTableFilterComposer get habitId {
    final $$DailyHabitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.dailyHabits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyHabitsTableFilterComposer(
            $db: $db,
            $table: $db.dailyHabits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyHabitChecksTableOrderingComposer
    extends Composer<_$GoalDatabase, $DailyHabitChecksTable> {
  $$DailyHabitChecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get performed => $composableBuilder(
    column: $table.performed,
    builder: (column) => ColumnOrderings(column),
  );

  $$DailyHabitsTableOrderingComposer get habitId {
    final $$DailyHabitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.dailyHabits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyHabitsTableOrderingComposer(
            $db: $db,
            $table: $db.dailyHabits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyHabitChecksTableAnnotationComposer
    extends Composer<_$GoalDatabase, $DailyHabitChecksTable> {
  $$DailyHabitChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<bool> get performed =>
      $composableBuilder(column: $table.performed, builder: (column) => column);

  $$DailyHabitsTableAnnotationComposer get habitId {
    final $$DailyHabitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.dailyHabits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyHabitsTableAnnotationComposer(
            $db: $db,
            $table: $db.dailyHabits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyHabitChecksTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $DailyHabitChecksTable,
          StoredDailyHabitCheck,
          $$DailyHabitChecksTableFilterComposer,
          $$DailyHabitChecksTableOrderingComposer,
          $$DailyHabitChecksTableAnnotationComposer,
          $$DailyHabitChecksTableCreateCompanionBuilder,
          $$DailyHabitChecksTableUpdateCompanionBuilder,
          (StoredDailyHabitCheck, $$DailyHabitChecksTableReferences),
          StoredDailyHabitCheck,
          PrefetchHooks Function({bool habitId})
        > {
  $$DailyHabitChecksTableTableManager(
    _$GoalDatabase db,
    $DailyHabitChecksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyHabitChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyHabitChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyHabitChecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> habitId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<bool> performed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyHabitChecksCompanion(
                habitId: habitId,
                day: day,
                performed: performed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int habitId,
                required String day,
                required bool performed,
                Value<int> rowid = const Value.absent(),
              }) => DailyHabitChecksCompanion.insert(
                habitId: habitId,
                day: day,
                performed: performed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyHabitChecksTable, StoredDailyHabitCheck>(
                    table,
                  ),
                  $$DailyHabitChecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({habitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (habitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.habitId,
                        referencedTable: $$DailyHabitChecksTableReferences
                            ._habitIdTable(db),
                        referencedColumn: $$DailyHabitChecksTableReferences
                            ._habitIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DailyHabitChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $DailyHabitChecksTable,
      StoredDailyHabitCheck,
      $$DailyHabitChecksTableFilterComposer,
      $$DailyHabitChecksTableOrderingComposer,
      $$DailyHabitChecksTableAnnotationComposer,
      $$DailyHabitChecksTableCreateCompanionBuilder,
      $$DailyHabitChecksTableUpdateCompanionBuilder,
      (StoredDailyHabitCheck, $$DailyHabitChecksTableReferences),
      StoredDailyHabitCheck,
      PrefetchHooks Function({bool habitId})
    >;
typedef $$ManualGoalsTableCreateCompanionBuilder =
    ManualGoalsCompanion Function({
      Value<int> id,
      required String name,
      required String startsOn,
      Value<String?> endsOn,
      Value<String?> achievedOn,
    });
typedef $$ManualGoalsTableUpdateCompanionBuilder =
    ManualGoalsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> startsOn,
      Value<String?> endsOn,
      Value<String?> achievedOn,
    });

final class $$ManualGoalsTableReferences
    extends
        BaseReferences<_$GoalDatabase, $ManualGoalsTable, StoredManualGoal> {
  $$ManualGoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ManualActivitiesTable, List<StoredManualActivity>>
  _manualActivitiesRefsTable(_$GoalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.manualActivities,
        aliasName: 'manual_goals__id__manual_activities__goal_id',
      );

  $$ManualActivitiesTableProcessedTableManager get manualActivitiesRefs {
    final manager = $$ManualActivitiesTableTableManager(
      $_db,
      $_db.manualActivities,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _manualActivitiesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ManualGoalsTableFilterComposer
    extends Composer<_$GoalDatabase, $ManualGoalsTable> {
  $$ManualGoalsTableFilterComposer({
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

  ColumnFilters<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get achievedOn => $composableBuilder(
    column: $table.achievedOn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> manualActivitiesRefs(
    Expression<bool> Function($$ManualActivitiesTableFilterComposer f) f,
  ) {
    final $$ManualActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.manualActivities,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManualActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.manualActivities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ManualGoalsTableOrderingComposer
    extends Composer<_$GoalDatabase, $ManualGoalsTable> {
  $$ManualGoalsTableOrderingComposer({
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

  ColumnOrderings<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get achievedOn => $composableBuilder(
    column: $table.achievedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ManualGoalsTableAnnotationComposer
    extends Composer<_$GoalDatabase, $ManualGoalsTable> {
  $$ManualGoalsTableAnnotationComposer({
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

  GeneratedColumn<String> get startsOn =>
      $composableBuilder(column: $table.startsOn, builder: (column) => column);

  GeneratedColumn<String> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  GeneratedColumn<String> get achievedOn => $composableBuilder(
    column: $table.achievedOn,
    builder: (column) => column,
  );

  Expression<T> manualActivitiesRefs<T extends Object>(
    Expression<T> Function($$ManualActivitiesTableAnnotationComposer a) f,
  ) {
    final $$ManualActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.manualActivities,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManualActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.manualActivities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ManualGoalsTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $ManualGoalsTable,
          StoredManualGoal,
          $$ManualGoalsTableFilterComposer,
          $$ManualGoalsTableOrderingComposer,
          $$ManualGoalsTableAnnotationComposer,
          $$ManualGoalsTableCreateCompanionBuilder,
          $$ManualGoalsTableUpdateCompanionBuilder,
          (StoredManualGoal, $$ManualGoalsTableReferences),
          StoredManualGoal,
          PrefetchHooks Function({bool manualActivitiesRefs})
        > {
  $$ManualGoalsTableTableManager(_$GoalDatabase db, $ManualGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ManualGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ManualGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ManualGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> startsOn = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
                Value<String?> achievedOn = const Value.absent(),
              }) => ManualGoalsCompanion(
                id: id,
                name: name,
                startsOn: startsOn,
                endsOn: endsOn,
                achievedOn: achievedOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String startsOn,
                Value<String?> endsOn = const Value.absent(),
                Value<String?> achievedOn = const Value.absent(),
              }) => ManualGoalsCompanion.insert(
                id: id,
                name: name,
                startsOn: startsOn,
                endsOn: endsOn,
                achievedOn: achievedOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ManualGoalsTable, StoredManualGoal>(table),
                  $$ManualGoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({manualActivitiesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (manualActivitiesRefs) db.manualActivities,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (manualActivitiesRefs)
                    await $_getPrefetchedDataByColumns<
                      StoredManualGoal,
                      $ManualGoalsTable,
                      StoredManualActivity,
                      $ManualActivitiesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ManualGoalsTableReferences
                          ._manualActivitiesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ManualGoalsTableReferences(
                            db,
                            table,
                            p0,
                          ).manualActivitiesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'goal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ManualGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $ManualGoalsTable,
      StoredManualGoal,
      $$ManualGoalsTableFilterComposer,
      $$ManualGoalsTableOrderingComposer,
      $$ManualGoalsTableAnnotationComposer,
      $$ManualGoalsTableCreateCompanionBuilder,
      $$ManualGoalsTableUpdateCompanionBuilder,
      (StoredManualGoal, $$ManualGoalsTableReferences),
      StoredManualGoal,
      PrefetchHooks Function({bool manualActivitiesRefs})
    >;
typedef $$ManualActivitiesTableCreateCompanionBuilder =
    ManualActivitiesCompanion Function({
      Value<int> id,
      required int goalId,
      required String day,
      Value<int?> studyMinutes,
      Value<int?> conversationMinutes,
      Value<String?> reflection,
    });
typedef $$ManualActivitiesTableUpdateCompanionBuilder =
    ManualActivitiesCompanion Function({
      Value<int> id,
      Value<int> goalId,
      Value<String> day,
      Value<int?> studyMinutes,
      Value<int?> conversationMinutes,
      Value<String?> reflection,
    });

final class $$ManualActivitiesTableReferences
    extends
        BaseReferences<
          _$GoalDatabase,
          $ManualActivitiesTable,
          StoredManualActivity
        > {
  $$ManualActivitiesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ManualGoalsTable _goalIdTable(_$GoalDatabase db) => db.manualGoals
      .createAlias('manual_activities__goal_id__manual_goals__id');

  $$ManualGoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<int>('goal_id')!;

    final manager = $$ManualGoalsTableTableManager(
      $_db,
      $_db.manualGoals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ManualActivitiesTableFilterComposer
    extends Composer<_$GoalDatabase, $ManualActivitiesTable> {
  $$ManualActivitiesTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get studyMinutes => $composableBuilder(
    column: $table.studyMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get conversationMinutes => $composableBuilder(
    column: $table.conversationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reflection => $composableBuilder(
    column: $table.reflection,
    builder: (column) => ColumnFilters(column),
  );

  $$ManualGoalsTableFilterComposer get goalId {
    final $$ManualGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.manualGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManualGoalsTableFilterComposer(
            $db: $db,
            $table: $db.manualGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ManualActivitiesTableOrderingComposer
    extends Composer<_$GoalDatabase, $ManualActivitiesTable> {
  $$ManualActivitiesTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get studyMinutes => $composableBuilder(
    column: $table.studyMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get conversationMinutes => $composableBuilder(
    column: $table.conversationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reflection => $composableBuilder(
    column: $table.reflection,
    builder: (column) => ColumnOrderings(column),
  );

  $$ManualGoalsTableOrderingComposer get goalId {
    final $$ManualGoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.manualGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManualGoalsTableOrderingComposer(
            $db: $db,
            $table: $db.manualGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ManualActivitiesTableAnnotationComposer
    extends Composer<_$GoalDatabase, $ManualActivitiesTable> {
  $$ManualActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get studyMinutes => $composableBuilder(
    column: $table.studyMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get conversationMinutes => $composableBuilder(
    column: $table.conversationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reflection => $composableBuilder(
    column: $table.reflection,
    builder: (column) => column,
  );

  $$ManualGoalsTableAnnotationComposer get goalId {
    final $$ManualGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.manualGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManualGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.manualGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ManualActivitiesTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $ManualActivitiesTable,
          StoredManualActivity,
          $$ManualActivitiesTableFilterComposer,
          $$ManualActivitiesTableOrderingComposer,
          $$ManualActivitiesTableAnnotationComposer,
          $$ManualActivitiesTableCreateCompanionBuilder,
          $$ManualActivitiesTableUpdateCompanionBuilder,
          (StoredManualActivity, $$ManualActivitiesTableReferences),
          StoredManualActivity,
          PrefetchHooks Function({bool goalId})
        > {
  $$ManualActivitiesTableTableManager(
    _$GoalDatabase db,
    $ManualActivitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ManualActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ManualActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ManualActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> goalId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int?> studyMinutes = const Value.absent(),
                Value<int?> conversationMinutes = const Value.absent(),
                Value<String?> reflection = const Value.absent(),
              }) => ManualActivitiesCompanion(
                id: id,
                goalId: goalId,
                day: day,
                studyMinutes: studyMinutes,
                conversationMinutes: conversationMinutes,
                reflection: reflection,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int goalId,
                required String day,
                Value<int?> studyMinutes = const Value.absent(),
                Value<int?> conversationMinutes = const Value.absent(),
                Value<String?> reflection = const Value.absent(),
              }) => ManualActivitiesCompanion.insert(
                id: id,
                goalId: goalId,
                day: day,
                studyMinutes: studyMinutes,
                conversationMinutes: conversationMinutes,
                reflection: reflection,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ManualActivitiesTable, StoredManualActivity>(
                    table,
                  ),
                  $$ManualActivitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (goalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.goalId,
                        referencedTable: $$ManualActivitiesTableReferences
                            ._goalIdTable(db),
                        referencedColumn: $$ManualActivitiesTableReferences
                            ._goalIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ManualActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $ManualActivitiesTable,
      StoredManualActivity,
      $$ManualActivitiesTableFilterComposer,
      $$ManualActivitiesTableOrderingComposer,
      $$ManualActivitiesTableAnnotationComposer,
      $$ManualActivitiesTableCreateCompanionBuilder,
      $$ManualActivitiesTableUpdateCompanionBuilder,
      (StoredManualActivity, $$ManualActivitiesTableReferences),
      StoredManualActivity,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$LatestValueGoalsTableCreateCompanionBuilder =
    LatestValueGoalsCompanion Function({
      Value<int> id,
      required String name,
      required String unit,
      required int target,
      required bool atMost,
      required String startsOn,
      Value<String?> endsOn,
    });
typedef $$LatestValueGoalsTableUpdateCompanionBuilder =
    LatestValueGoalsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> unit,
      Value<int> target,
      Value<bool> atMost,
      Value<String> startsOn,
      Value<String?> endsOn,
    });

final class $$LatestValueGoalsTableReferences
    extends
        BaseReferences<
          _$GoalDatabase,
          $LatestValueGoalsTable,
          StoredLatestValueGoal
        > {
  $$LatestValueGoalsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$MeasurementsTable, List<StoredMeasurement>>
  _measurementsRefsTable(_$GoalDatabase db) => MultiTypedResultKey.fromTable(
    db.measurements,
    aliasName: 'latest_value_goals__id__measurements__goal_id',
  );

  $$MeasurementsTableProcessedTableManager get measurementsRefs {
    final manager = $$MeasurementsTableTableManager(
      $_db,
      $_db.measurements,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_measurementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LatestValueGoalsTableFilterComposer
    extends Composer<_$GoalDatabase, $LatestValueGoalsTable> {
  $$LatestValueGoalsTableFilterComposer({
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

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get atMost => $composableBuilder(
    column: $table.atMost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> measurementsRefs(
    Expression<bool> Function($$MeasurementsTableFilterComposer f) f,
  ) {
    final $$MeasurementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementsTableFilterComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LatestValueGoalsTableOrderingComposer
    extends Composer<_$GoalDatabase, $LatestValueGoalsTable> {
  $$LatestValueGoalsTableOrderingComposer({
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

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get atMost => $composableBuilder(
    column: $table.atMost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LatestValueGoalsTableAnnotationComposer
    extends Composer<_$GoalDatabase, $LatestValueGoalsTable> {
  $$LatestValueGoalsTableAnnotationComposer({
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

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<bool> get atMost =>
      $composableBuilder(column: $table.atMost, builder: (column) => column);

  GeneratedColumn<String> get startsOn =>
      $composableBuilder(column: $table.startsOn, builder: (column) => column);

  GeneratedColumn<String> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  Expression<T> measurementsRefs<T extends Object>(
    Expression<T> Function($$MeasurementsTableAnnotationComposer a) f,
  ) {
    final $$MeasurementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementsTableAnnotationComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LatestValueGoalsTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $LatestValueGoalsTable,
          StoredLatestValueGoal,
          $$LatestValueGoalsTableFilterComposer,
          $$LatestValueGoalsTableOrderingComposer,
          $$LatestValueGoalsTableAnnotationComposer,
          $$LatestValueGoalsTableCreateCompanionBuilder,
          $$LatestValueGoalsTableUpdateCompanionBuilder,
          (StoredLatestValueGoal, $$LatestValueGoalsTableReferences),
          StoredLatestValueGoal,
          PrefetchHooks Function({bool measurementsRefs})
        > {
  $$LatestValueGoalsTableTableManager(
    _$GoalDatabase db,
    $LatestValueGoalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LatestValueGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LatestValueGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LatestValueGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<bool> atMost = const Value.absent(),
                Value<String> startsOn = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
              }) => LatestValueGoalsCompanion(
                id: id,
                name: name,
                unit: unit,
                target: target,
                atMost: atMost,
                startsOn: startsOn,
                endsOn: endsOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String unit,
                required int target,
                required bool atMost,
                required String startsOn,
                Value<String?> endsOn = const Value.absent(),
              }) => LatestValueGoalsCompanion.insert(
                id: id,
                name: name,
                unit: unit,
                target: target,
                atMost: atMost,
                startsOn: startsOn,
                endsOn: endsOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LatestValueGoalsTable, StoredLatestValueGoal>(
                    table,
                  ),
                  $$LatestValueGoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({measurementsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (measurementsRefs) db.measurements],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (measurementsRefs)
                    await $_getPrefetchedDataByColumns<
                      StoredLatestValueGoal,
                      $LatestValueGoalsTable,
                      StoredMeasurement,
                      $MeasurementsTable
                    >(
                      currentTable: table,
                      referencedTable: $$LatestValueGoalsTableReferences
                          ._measurementsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LatestValueGoalsTableReferences(
                            db,
                            table,
                            p0,
                          ).measurementsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'goal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LatestValueGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $LatestValueGoalsTable,
      StoredLatestValueGoal,
      $$LatestValueGoalsTableFilterComposer,
      $$LatestValueGoalsTableOrderingComposer,
      $$LatestValueGoalsTableAnnotationComposer,
      $$LatestValueGoalsTableCreateCompanionBuilder,
      $$LatestValueGoalsTableUpdateCompanionBuilder,
      (StoredLatestValueGoal, $$LatestValueGoalsTableReferences),
      StoredLatestValueGoal,
      PrefetchHooks Function({bool measurementsRefs})
    >;
typedef $$MeasurementsTableCreateCompanionBuilder =
    MeasurementsCompanion Function({
      Value<int> id,
      required int goalId,
      required String day,
      required int recordedAtMicros,
      required int value,
    });
typedef $$MeasurementsTableUpdateCompanionBuilder =
    MeasurementsCompanion Function({
      Value<int> id,
      Value<int> goalId,
      Value<String> day,
      Value<int> recordedAtMicros,
      Value<int> value,
    });

final class $$MeasurementsTableReferences
    extends
        BaseReferences<_$GoalDatabase, $MeasurementsTable, StoredMeasurement> {
  $$MeasurementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LatestValueGoalsTable _goalIdTable(_$GoalDatabase db) => db
      .latestValueGoals
      .createAlias('measurements__goal_id__latest_value_goals__id');

  $$LatestValueGoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<int>('goal_id')!;

    final manager = $$LatestValueGoalsTableTableManager(
      $_db,
      $_db.latestValueGoals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MeasurementsTableFilterComposer
    extends Composer<_$GoalDatabase, $MeasurementsTable> {
  $$MeasurementsTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAtMicros => $composableBuilder(
    column: $table.recordedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  $$LatestValueGoalsTableFilterComposer get goalId {
    final $$LatestValueGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.latestValueGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LatestValueGoalsTableFilterComposer(
            $db: $db,
            $table: $db.latestValueGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementsTableOrderingComposer
    extends Composer<_$GoalDatabase, $MeasurementsTable> {
  $$MeasurementsTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAtMicros => $composableBuilder(
    column: $table.recordedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  $$LatestValueGoalsTableOrderingComposer get goalId {
    final $$LatestValueGoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.latestValueGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LatestValueGoalsTableOrderingComposer(
            $db: $db,
            $table: $db.latestValueGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementsTableAnnotationComposer
    extends Composer<_$GoalDatabase, $MeasurementsTable> {
  $$MeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get recordedAtMicros => $composableBuilder(
    column: $table.recordedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  $$LatestValueGoalsTableAnnotationComposer get goalId {
    final $$LatestValueGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.latestValueGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LatestValueGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.latestValueGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementsTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $MeasurementsTable,
          StoredMeasurement,
          $$MeasurementsTableFilterComposer,
          $$MeasurementsTableOrderingComposer,
          $$MeasurementsTableAnnotationComposer,
          $$MeasurementsTableCreateCompanionBuilder,
          $$MeasurementsTableUpdateCompanionBuilder,
          (StoredMeasurement, $$MeasurementsTableReferences),
          StoredMeasurement,
          PrefetchHooks Function({bool goalId})
        > {
  $$MeasurementsTableTableManager(_$GoalDatabase db, $MeasurementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> goalId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> recordedAtMicros = const Value.absent(),
                Value<int> value = const Value.absent(),
              }) => MeasurementsCompanion(
                id: id,
                goalId: goalId,
                day: day,
                recordedAtMicros: recordedAtMicros,
                value: value,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int goalId,
                required String day,
                required int recordedAtMicros,
                required int value,
              }) => MeasurementsCompanion.insert(
                id: id,
                goalId: goalId,
                day: day,
                recordedAtMicros: recordedAtMicros,
                value: value,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MeasurementsTable, StoredMeasurement>(table),
                  $$MeasurementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (goalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.goalId,
                        referencedTable: $$MeasurementsTableReferences
                            ._goalIdTable(db),
                        referencedColumn: $$MeasurementsTableReferences
                            ._goalIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $MeasurementsTable,
      StoredMeasurement,
      $$MeasurementsTableFilterComposer,
      $$MeasurementsTableOrderingComposer,
      $$MeasurementsTableAnnotationComposer,
      $$MeasurementsTableCreateCompanionBuilder,
      $$MeasurementsTableUpdateCompanionBuilder,
      (StoredMeasurement, $$MeasurementsTableReferences),
      StoredMeasurement,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$GoalProfilesTableCreateCompanionBuilder =
    GoalProfilesCompanion Function({
      required String kind,
      required int goalId,
      Value<String?> description,
      Value<String?> reason,
      Value<String?> closedOn,
      Value<int> rowid,
    });
typedef $$GoalProfilesTableUpdateCompanionBuilder =
    GoalProfilesCompanion Function({
      Value<String> kind,
      Value<int> goalId,
      Value<String?> description,
      Value<String?> reason,
      Value<String?> closedOn,
      Value<int> rowid,
    });

class $$GoalProfilesTableFilterComposer
    extends Composer<_$GoalDatabase, $GoalProfilesTable> {
  $$GoalProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goalId => $composableBuilder(
    column: $table.goalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closedOn => $composableBuilder(
    column: $table.closedOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GoalProfilesTableOrderingComposer
    extends Composer<_$GoalDatabase, $GoalProfilesTable> {
  $$GoalProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goalId => $composableBuilder(
    column: $table.goalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closedOn => $composableBuilder(
    column: $table.closedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalProfilesTableAnnotationComposer
    extends Composer<_$GoalDatabase, $GoalProfilesTable> {
  $$GoalProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get goalId =>
      $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get closedOn =>
      $composableBuilder(column: $table.closedOn, builder: (column) => column);
}

class $$GoalProfilesTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $GoalProfilesTable,
          StoredGoalProfile,
          $$GoalProfilesTableFilterComposer,
          $$GoalProfilesTableOrderingComposer,
          $$GoalProfilesTableAnnotationComposer,
          $$GoalProfilesTableCreateCompanionBuilder,
          $$GoalProfilesTableUpdateCompanionBuilder,
          (
            StoredGoalProfile,
            BaseReferences<
              _$GoalDatabase,
              $GoalProfilesTable,
              StoredGoalProfile
            >,
          ),
          StoredGoalProfile,
          PrefetchHooks Function()
        > {
  $$GoalProfilesTableTableManager(_$GoalDatabase db, $GoalProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<int> goalId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> closedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalProfilesCompanion(
                kind: kind,
                goalId: goalId,
                description: description,
                reason: reason,
                closedOn: closedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required int goalId,
                Value<String?> description = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> closedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalProfilesCompanion.insert(
                kind: kind,
                goalId: goalId,
                description: description,
                reason: reason,
                closedOn: closedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalProfilesTable, StoredGoalProfile>(table),
                  BaseReferences<
                    _$GoalDatabase,
                    $GoalProfilesTable,
                    StoredGoalProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GoalProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $GoalProfilesTable,
      StoredGoalProfile,
      $$GoalProfilesTableFilterComposer,
      $$GoalProfilesTableOrderingComposer,
      $$GoalProfilesTableAnnotationComposer,
      $$GoalProfilesTableCreateCompanionBuilder,
      $$GoalProfilesTableUpdateCompanionBuilder,
      (
        StoredGoalProfile,
        BaseReferences<_$GoalDatabase, $GoalProfilesTable, StoredGoalProfile>,
      ),
      StoredGoalProfile,
      PrefetchHooks Function()
    >;
typedef $$JournalFieldsTableCreateCompanionBuilder =
    JournalFieldsCompanion Function({
      Value<int> id,
      required String kind,
      required int goalId,
      required String fieldKind,
      required String label,
      Value<String?> unit,
      Value<String?> retiredOn,
    });
typedef $$JournalFieldsTableUpdateCompanionBuilder =
    JournalFieldsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<int> goalId,
      Value<String> fieldKind,
      Value<String> label,
      Value<String?> unit,
      Value<String?> retiredOn,
    });

class $$JournalFieldsTableFilterComposer
    extends Composer<_$GoalDatabase, $JournalFieldsTable> {
  $$JournalFieldsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goalId => $composableBuilder(
    column: $table.goalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldKind => $composableBuilder(
    column: $table.fieldKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get retiredOn => $composableBuilder(
    column: $table.retiredOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JournalFieldsTableOrderingComposer
    extends Composer<_$GoalDatabase, $JournalFieldsTable> {
  $$JournalFieldsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goalId => $composableBuilder(
    column: $table.goalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldKind => $composableBuilder(
    column: $table.fieldKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get retiredOn => $composableBuilder(
    column: $table.retiredOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalFieldsTableAnnotationComposer
    extends Composer<_$GoalDatabase, $JournalFieldsTable> {
  $$JournalFieldsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get goalId =>
      $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<String> get fieldKind =>
      $composableBuilder(column: $table.fieldKind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get retiredOn =>
      $composableBuilder(column: $table.retiredOn, builder: (column) => column);
}

class $$JournalFieldsTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $JournalFieldsTable,
          StoredJournalField,
          $$JournalFieldsTableFilterComposer,
          $$JournalFieldsTableOrderingComposer,
          $$JournalFieldsTableAnnotationComposer,
          $$JournalFieldsTableCreateCompanionBuilder,
          $$JournalFieldsTableUpdateCompanionBuilder,
          (
            StoredJournalField,
            BaseReferences<
              _$GoalDatabase,
              $JournalFieldsTable,
              StoredJournalField
            >,
          ),
          StoredJournalField,
          PrefetchHooks Function()
        > {
  $$JournalFieldsTableTableManager(_$GoalDatabase db, $JournalFieldsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalFieldsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalFieldsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalFieldsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> goalId = const Value.absent(),
                Value<String> fieldKind = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> retiredOn = const Value.absent(),
              }) => JournalFieldsCompanion(
                id: id,
                kind: kind,
                goalId: goalId,
                fieldKind: fieldKind,
                label: label,
                unit: unit,
                retiredOn: retiredOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required int goalId,
                required String fieldKind,
                required String label,
                Value<String?> unit = const Value.absent(),
                Value<String?> retiredOn = const Value.absent(),
              }) => JournalFieldsCompanion.insert(
                id: id,
                kind: kind,
                goalId: goalId,
                fieldKind: fieldKind,
                label: label,
                unit: unit,
                retiredOn: retiredOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JournalFieldsTable, StoredJournalField>(table),
                  BaseReferences<
                    _$GoalDatabase,
                    $JournalFieldsTable,
                    StoredJournalField
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JournalFieldsTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $JournalFieldsTable,
      StoredJournalField,
      $$JournalFieldsTableFilterComposer,
      $$JournalFieldsTableOrderingComposer,
      $$JournalFieldsTableAnnotationComposer,
      $$JournalFieldsTableCreateCompanionBuilder,
      $$JournalFieldsTableUpdateCompanionBuilder,
      (
        StoredJournalField,
        BaseReferences<_$GoalDatabase, $JournalFieldsTable, StoredJournalField>,
      ),
      StoredJournalField,
      PrefetchHooks Function()
    >;
typedef $$JournalEntriesTableCreateCompanionBuilder =
    JournalEntriesCompanion Function({
      Value<int> id,
      required String kind,
      required int goalId,
      required String day,
      required int recordedAtMicros,
      required int updatedAtMicros,
      Value<String?> note,
    });
typedef $$JournalEntriesTableUpdateCompanionBuilder =
    JournalEntriesCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<int> goalId,
      Value<String> day,
      Value<int> recordedAtMicros,
      Value<int> updatedAtMicros,
      Value<String?> note,
    });

class $$JournalEntriesTableFilterComposer
    extends Composer<_$GoalDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goalId => $composableBuilder(
    column: $table.goalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAtMicros => $composableBuilder(
    column: $table.recordedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JournalEntriesTableOrderingComposer
    extends Composer<_$GoalDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goalId => $composableBuilder(
    column: $table.goalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAtMicros => $composableBuilder(
    column: $table.recordedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalEntriesTableAnnotationComposer
    extends Composer<_$GoalDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get goalId =>
      $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get recordedAtMicros => $composableBuilder(
    column: $table.recordedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$JournalEntriesTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $JournalEntriesTable,
          StoredJournalEntry,
          $$JournalEntriesTableFilterComposer,
          $$JournalEntriesTableOrderingComposer,
          $$JournalEntriesTableAnnotationComposer,
          $$JournalEntriesTableCreateCompanionBuilder,
          $$JournalEntriesTableUpdateCompanionBuilder,
          (
            StoredJournalEntry,
            BaseReferences<
              _$GoalDatabase,
              $JournalEntriesTable,
              StoredJournalEntry
            >,
          ),
          StoredJournalEntry,
          PrefetchHooks Function()
        > {
  $$JournalEntriesTableTableManager(
    _$GoalDatabase db,
    $JournalEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> goalId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> recordedAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => JournalEntriesCompanion(
                id: id,
                kind: kind,
                goalId: goalId,
                day: day,
                recordedAtMicros: recordedAtMicros,
                updatedAtMicros: updatedAtMicros,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required int goalId,
                required String day,
                required int recordedAtMicros,
                required int updatedAtMicros,
                Value<String?> note = const Value.absent(),
              }) => JournalEntriesCompanion.insert(
                id: id,
                kind: kind,
                goalId: goalId,
                day: day,
                recordedAtMicros: recordedAtMicros,
                updatedAtMicros: updatedAtMicros,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JournalEntriesTable, StoredJournalEntry>(table),
                  BaseReferences<
                    _$GoalDatabase,
                    $JournalEntriesTable,
                    StoredJournalEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JournalEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $JournalEntriesTable,
      StoredJournalEntry,
      $$JournalEntriesTableFilterComposer,
      $$JournalEntriesTableOrderingComposer,
      $$JournalEntriesTableAnnotationComposer,
      $$JournalEntriesTableCreateCompanionBuilder,
      $$JournalEntriesTableUpdateCompanionBuilder,
      (
        StoredJournalEntry,
        BaseReferences<
          _$GoalDatabase,
          $JournalEntriesTable,
          StoredJournalEntry
        >,
      ),
      StoredJournalEntry,
      PrefetchHooks Function()
    >;
typedef $$JournalValuesTableCreateCompanionBuilder =
    JournalValuesCompanion Function({
      required String kind,
      required int goalId,
      required int entryId,
      required int fieldId,
      Value<int?> amount,
      Value<bool?> checked,
      Value<String?> body,
      Value<int> rowid,
    });
typedef $$JournalValuesTableUpdateCompanionBuilder =
    JournalValuesCompanion Function({
      Value<String> kind,
      Value<int> goalId,
      Value<int> entryId,
      Value<int> fieldId,
      Value<int?> amount,
      Value<bool?> checked,
      Value<String?> body,
      Value<int> rowid,
    });

class $$JournalValuesTableFilterComposer
    extends Composer<_$GoalDatabase, $JournalValuesTable> {
  $$JournalValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goalId => $composableBuilder(
    column: $table.goalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fieldId => $composableBuilder(
    column: $table.fieldId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JournalValuesTableOrderingComposer
    extends Composer<_$GoalDatabase, $JournalValuesTable> {
  $$JournalValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goalId => $composableBuilder(
    column: $table.goalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fieldId => $composableBuilder(
    column: $table.fieldId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalValuesTableAnnotationComposer
    extends Composer<_$GoalDatabase, $JournalValuesTable> {
  $$JournalValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get goalId =>
      $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<int> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<int> get fieldId =>
      $composableBuilder(column: $table.fieldId, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<bool> get checked =>
      $composableBuilder(column: $table.checked, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);
}

class $$JournalValuesTableTableManager
    extends
        RootTableManager<
          _$GoalDatabase,
          $JournalValuesTable,
          StoredJournalValue,
          $$JournalValuesTableFilterComposer,
          $$JournalValuesTableOrderingComposer,
          $$JournalValuesTableAnnotationComposer,
          $$JournalValuesTableCreateCompanionBuilder,
          $$JournalValuesTableUpdateCompanionBuilder,
          (
            StoredJournalValue,
            BaseReferences<
              _$GoalDatabase,
              $JournalValuesTable,
              StoredJournalValue
            >,
          ),
          StoredJournalValue,
          PrefetchHooks Function()
        > {
  $$JournalValuesTableTableManager(_$GoalDatabase db, $JournalValuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<int> goalId = const Value.absent(),
                Value<int> entryId = const Value.absent(),
                Value<int> fieldId = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<bool?> checked = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalValuesCompanion(
                kind: kind,
                goalId: goalId,
                entryId: entryId,
                fieldId: fieldId,
                amount: amount,
                checked: checked,
                body: body,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required int goalId,
                required int entryId,
                required int fieldId,
                Value<int?> amount = const Value.absent(),
                Value<bool?> checked = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalValuesCompanion.insert(
                kind: kind,
                goalId: goalId,
                entryId: entryId,
                fieldId: fieldId,
                amount: amount,
                checked: checked,
                body: body,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JournalValuesTable, StoredJournalValue>(table),
                  BaseReferences<
                    _$GoalDatabase,
                    $JournalValuesTable,
                    StoredJournalValue
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JournalValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$GoalDatabase,
      $JournalValuesTable,
      StoredJournalValue,
      $$JournalValuesTableFilterComposer,
      $$JournalValuesTableOrderingComposer,
      $$JournalValuesTableAnnotationComposer,
      $$JournalValuesTableCreateCompanionBuilder,
      $$JournalValuesTableUpdateCompanionBuilder,
      (
        StoredJournalValue,
        BaseReferences<_$GoalDatabase, $JournalValuesTable, StoredJournalValue>,
      ),
      StoredJournalValue,
      PrefetchHooks Function()
    >;

class $GoalDatabaseManager {
  final _$GoalDatabase _db;
  $GoalDatabaseManager(this._db);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$ContributionsTableTableManager get contributions =>
      $$ContributionsTableTableManager(_db, _db.contributions);
  $$GoalRevisionsTableTableManager get goalRevisions =>
      $$GoalRevisionsTableTableManager(_db, _db.goalRevisions);
  $$DailyHabitsTableTableManager get dailyHabits =>
      $$DailyHabitsTableTableManager(_db, _db.dailyHabits);
  $$DailyHabitChecksTableTableManager get dailyHabitChecks =>
      $$DailyHabitChecksTableTableManager(_db, _db.dailyHabitChecks);
  $$ManualGoalsTableTableManager get manualGoals =>
      $$ManualGoalsTableTableManager(_db, _db.manualGoals);
  $$ManualActivitiesTableTableManager get manualActivities =>
      $$ManualActivitiesTableTableManager(_db, _db.manualActivities);
  $$LatestValueGoalsTableTableManager get latestValueGoals =>
      $$LatestValueGoalsTableTableManager(_db, _db.latestValueGoals);
  $$MeasurementsTableTableManager get measurements =>
      $$MeasurementsTableTableManager(_db, _db.measurements);
  $$GoalProfilesTableTableManager get goalProfiles =>
      $$GoalProfilesTableTableManager(_db, _db.goalProfiles);
  $$JournalFieldsTableTableManager get journalFields =>
      $$JournalFieldsTableTableManager(_db, _db.journalFields);
  $$JournalEntriesTableTableManager get journalEntries =>
      $$JournalEntriesTableTableManager(_db, _db.journalEntries);
  $$JournalValuesTableTableManager get journalValues =>
      $$JournalValuesTableTableManager(_db, _db.journalValues);
}
