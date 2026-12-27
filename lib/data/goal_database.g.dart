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
}
