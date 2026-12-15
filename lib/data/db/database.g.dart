// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ProfilesTblTable extends ProfilesTbl
    with TableInfo<$ProfilesTblTable, Profil> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTblTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noHpMeta = const VerificationMeta('noHp');
  @override
  late final GeneratedColumn<String> noHp = GeneratedColumn<String>(
    'no_hp',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _peranMeta = const VerificationMeta('peran');
  @override
  late final GeneratedColumn<String> peran = GeneratedColumn<String>(
    'peran',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kecamatanMeta = const VerificationMeta(
    'kecamatan',
  );
  @override
  late final GeneratedColumn<String> kecamatan = GeneratedColumn<String>(
    'kecamatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aktifMeta = const VerificationMeta('aktif');
  @override
  late final GeneratedColumn<bool> aktif = GeneratedColumn<bool>(
    'aktif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aktif" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tampilDirektoriMeta = const VerificationMeta(
    'tampilDirektori',
  );
  @override
  late final GeneratedColumn<bool> tampilDirektori = GeneratedColumn<bool>(
    'tampil_direktori',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tampil_direktori" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    nama,
    noHp,
    peran,
    kecamatan,
    aktif,
    tampilDirektori,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profil> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('no_hp')) {
      context.handle(
        _noHpMeta,
        noHp.isAcceptableOrUnknown(data['no_hp']!, _noHpMeta),
      );
    }
    if (data.containsKey('peran')) {
      context.handle(
        _peranMeta,
        peran.isAcceptableOrUnknown(data['peran']!, _peranMeta),
      );
    } else if (isInserting) {
      context.missing(_peranMeta);
    }
    if (data.containsKey('kecamatan')) {
      context.handle(
        _kecamatanMeta,
        kecamatan.isAcceptableOrUnknown(data['kecamatan']!, _kecamatanMeta),
      );
    }
    if (data.containsKey('aktif')) {
      context.handle(
        _aktifMeta,
        aktif.isAcceptableOrUnknown(data['aktif']!, _aktifMeta),
      );
    }
    if (data.containsKey('tampil_direktori')) {
      context.handle(
        _tampilDirektoriMeta,
        tampilDirektori.isAcceptableOrUnknown(
          data['tampil_direktori']!,
          _tampilDirektoriMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profil map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profil(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      noHp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}no_hp'],
      ),
      peran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peran'],
      )!,
      kecamatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kecamatan'],
      ),
      aktif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aktif'],
      )!,
      tampilDirektori: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tampil_direktori'],
      )!,
    );
  }

  @override
  $ProfilesTblTable createAlias(String alias) {
    return $ProfilesTblTable(attachedDatabase, alias);
  }
}

class Profil extends DataClass implements Insertable<Profil> {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String nama;
  final String? noHp;
  final String peran;
  final String? kecamatan;
  final bool aktif;
  final bool tampilDirektori;
  const Profil({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.nama,
    this.noHp,
    required this.peran,
    this.kecamatan,
    required this.aktif,
    required this.tampilDirektori,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || noHp != null) {
      map['no_hp'] = Variable<String>(noHp);
    }
    map['peran'] = Variable<String>(peran);
    if (!nullToAbsent || kecamatan != null) {
      map['kecamatan'] = Variable<String>(kecamatan);
    }
    map['aktif'] = Variable<bool>(aktif);
    map['tampil_direktori'] = Variable<bool>(tampilDirektori);
    return map;
  }

  ProfilesTblCompanion toCompanion(bool nullToAbsent) {
    return ProfilesTblCompanion(
      id: Value(id),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      nama: Value(nama),
      noHp: noHp == null && nullToAbsent ? const Value.absent() : Value(noHp),
      peran: Value(peran),
      kecamatan: kecamatan == null && nullToAbsent
          ? const Value.absent()
          : Value(kecamatan),
      aktif: Value(aktif),
      tampilDirektori: Value(tampilDirektori),
    );
  }

  factory Profil.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profil(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      nama: serializer.fromJson<String>(json['nama']),
      noHp: serializer.fromJson<String?>(json['noHp']),
      peran: serializer.fromJson<String>(json['peran']),
      kecamatan: serializer.fromJson<String?>(json['kecamatan']),
      aktif: serializer.fromJson<bool>(json['aktif']),
      tampilDirektori: serializer.fromJson<bool>(json['tampilDirektori']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'nama': serializer.toJson<String>(nama),
      'noHp': serializer.toJson<String?>(noHp),
      'peran': serializer.toJson<String>(peran),
      'kecamatan': serializer.toJson<String?>(kecamatan),
      'aktif': serializer.toJson<bool>(aktif),
      'tampilDirektori': serializer.toJson<bool>(tampilDirektori),
    };
  }

  Profil copyWith({
    String? id,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? nama,
    Value<String?> noHp = const Value.absent(),
    String? peran,
    Value<String?> kecamatan = const Value.absent(),
    bool? aktif,
    bool? tampilDirektori,
  }) => Profil(
    id: id ?? this.id,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    nama: nama ?? this.nama,
    noHp: noHp.present ? noHp.value : this.noHp,
    peran: peran ?? this.peran,
    kecamatan: kecamatan.present ? kecamatan.value : this.kecamatan,
    aktif: aktif ?? this.aktif,
    tampilDirektori: tampilDirektori ?? this.tampilDirektori,
  );
  Profil copyWithCompanion(ProfilesTblCompanion data) {
    return Profil(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      nama: data.nama.present ? data.nama.value : this.nama,
      noHp: data.noHp.present ? data.noHp.value : this.noHp,
      peran: data.peran.present ? data.peran.value : this.peran,
      kecamatan: data.kecamatan.present ? data.kecamatan.value : this.kecamatan,
      aktif: data.aktif.present ? data.aktif.value : this.aktif,
      tampilDirektori: data.tampilDirektori.present
          ? data.tampilDirektori.value
          : this.tampilDirektori,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profil(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('nama: $nama, ')
          ..write('noHp: $noHp, ')
          ..write('peran: $peran, ')
          ..write('kecamatan: $kecamatan, ')
          ..write('aktif: $aktif, ')
          ..write('tampilDirektori: $tampilDirektori')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    nama,
    noHp,
    peran,
    kecamatan,
    aktif,
    tampilDirektori,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profil &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.nama == this.nama &&
          other.noHp == this.noHp &&
          other.peran == this.peran &&
          other.kecamatan == this.kecamatan &&
          other.aktif == this.aktif &&
          other.tampilDirektori == this.tampilDirektori);
}

class ProfilesTblCompanion extends UpdateCompanion<Profil> {
  final Value<String> id;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> nama;
  final Value<String?> noHp;
  final Value<String> peran;
  final Value<String?> kecamatan;
  final Value<bool> aktif;
  final Value<bool> tampilDirektori;
  final Value<int> rowid;
  const ProfilesTblCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.nama = const Value.absent(),
    this.noHp = const Value.absent(),
    this.peran = const Value.absent(),
    this.kecamatan = const Value.absent(),
    this.aktif = const Value.absent(),
    this.tampilDirektori = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesTblCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String nama,
    this.noHp = const Value.absent(),
    required String peran,
    this.kecamatan = const Value.absent(),
    this.aktif = const Value.absent(),
    this.tampilDirektori = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nama = Value(nama),
       peran = Value(peran);
  static Insertable<Profil> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? nama,
    Expression<String>? noHp,
    Expression<String>? peran,
    Expression<String>? kecamatan,
    Expression<bool>? aktif,
    Expression<bool>? tampilDirektori,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (nama != null) 'nama': nama,
      if (noHp != null) 'no_hp': noHp,
      if (peran != null) 'peran': peran,
      if (kecamatan != null) 'kecamatan': kecamatan,
      if (aktif != null) 'aktif': aktif,
      if (tampilDirektori != null) 'tampil_direktori': tampilDirektori,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesTblCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? nama,
    Value<String?>? noHp,
    Value<String>? peran,
    Value<String?>? kecamatan,
    Value<bool>? aktif,
    Value<bool>? tampilDirektori,
    Value<int>? rowid,
  }) {
    return ProfilesTblCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      nama: nama ?? this.nama,
      noHp: noHp ?? this.noHp,
      peran: peran ?? this.peran,
      kecamatan: kecamatan ?? this.kecamatan,
      aktif: aktif ?? this.aktif,
      tampilDirektori: tampilDirektori ?? this.tampilDirektori,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (noHp.present) {
      map['no_hp'] = Variable<String>(noHp.value);
    }
    if (peran.present) {
      map['peran'] = Variable<String>(peran.value);
    }
    if (kecamatan.present) {
      map['kecamatan'] = Variable<String>(kecamatan.value);
    }
    if (aktif.present) {
      map['aktif'] = Variable<bool>(aktif.value);
    }
    if (tampilDirektori.present) {
      map['tampil_direktori'] = Variable<bool>(tampilDirektori.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesTblCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('nama: $nama, ')
          ..write('noHp: $noHp, ')
          ..write('peran: $peran, ')
          ..write('kecamatan: $kecamatan, ')
          ..write('aktif: $aktif, ')
          ..write('tampilDirektori: $tampilDirektori, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendampingAssignmentTblTable extends PendampingAssignmentTbl
    with TableInfo<$PendampingAssignmentTblTable, Penugasan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendampingAssignmentTblTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendampingIdMeta = const VerificationMeta(
    'pendampingId',
  );
  @override
  late final GeneratedColumn<String> pendampingId = GeneratedColumn<String>(
    'pendamping_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pengelolaIdMeta = const VerificationMeta(
    'pengelolaId',
  );
  @override
  late final GeneratedColumn<String> pengelolaId = GeneratedColumn<String>(
    'pengelola_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    pendampingId,
    pengelolaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pendamping_assignment';
  @override
  VerificationContext validateIntegrity(
    Insertable<Penugasan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('pendamping_id')) {
      context.handle(
        _pendampingIdMeta,
        pendampingId.isAcceptableOrUnknown(
          data['pendamping_id']!,
          _pendampingIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pendampingIdMeta);
    }
    if (data.containsKey('pengelola_id')) {
      context.handle(
        _pengelolaIdMeta,
        pengelolaId.isAcceptableOrUnknown(
          data['pengelola_id']!,
          _pengelolaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pengelolaIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Penugasan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Penugasan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      pendampingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pendamping_id'],
      )!,
      pengelolaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pengelola_id'],
      )!,
    );
  }

  @override
  $PendampingAssignmentTblTable createAlias(String alias) {
    return $PendampingAssignmentTblTable(attachedDatabase, alias);
  }
}

class Penugasan extends DataClass implements Insertable<Penugasan> {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String pendampingId;
  final String pengelolaId;
  const Penugasan({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.pendampingId,
    required this.pengelolaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['pendamping_id'] = Variable<String>(pendampingId);
    map['pengelola_id'] = Variable<String>(pengelolaId);
    return map;
  }

  PendampingAssignmentTblCompanion toCompanion(bool nullToAbsent) {
    return PendampingAssignmentTblCompanion(
      id: Value(id),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      pendampingId: Value(pendampingId),
      pengelolaId: Value(pengelolaId),
    );
  }

  factory Penugasan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Penugasan(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      pendampingId: serializer.fromJson<String>(json['pendampingId']),
      pengelolaId: serializer.fromJson<String>(json['pengelolaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'pendampingId': serializer.toJson<String>(pendampingId),
      'pengelolaId': serializer.toJson<String>(pengelolaId),
    };
  }

  Penugasan copyWith({
    String? id,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? pendampingId,
    String? pengelolaId,
  }) => Penugasan(
    id: id ?? this.id,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    pendampingId: pendampingId ?? this.pendampingId,
    pengelolaId: pengelolaId ?? this.pengelolaId,
  );
  Penugasan copyWithCompanion(PendampingAssignmentTblCompanion data) {
    return Penugasan(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      pendampingId: data.pendampingId.present
          ? data.pendampingId.value
          : this.pendampingId,
      pengelolaId: data.pengelolaId.present
          ? data.pengelolaId.value
          : this.pengelolaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Penugasan(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('pendampingId: $pendampingId, ')
          ..write('pengelolaId: $pengelolaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, pendampingId, pengelolaId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Penugasan &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.pendampingId == this.pendampingId &&
          other.pengelolaId == this.pengelolaId);
}

class PendampingAssignmentTblCompanion extends UpdateCompanion<Penugasan> {
  final Value<String> id;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> pendampingId;
  final Value<String> pengelolaId;
  final Value<int> rowid;
  const PendampingAssignmentTblCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.pendampingId = const Value.absent(),
    this.pengelolaId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendampingAssignmentTblCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String pendampingId,
    required String pengelolaId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       pendampingId = Value(pendampingId),
       pengelolaId = Value(pengelolaId);
  static Insertable<Penugasan> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? pendampingId,
    Expression<String>? pengelolaId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (pendampingId != null) 'pendamping_id': pendampingId,
      if (pengelolaId != null) 'pengelola_id': pengelolaId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendampingAssignmentTblCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? pendampingId,
    Value<String>? pengelolaId,
    Value<int>? rowid,
  }) {
    return PendampingAssignmentTblCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pendampingId: pendampingId ?? this.pendampingId,
      pengelolaId: pengelolaId ?? this.pengelolaId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (pendampingId.present) {
      map['pendamping_id'] = Variable<String>(pendampingId.value);
    }
    if (pengelolaId.present) {
      map['pengelola_id'] = Variable<String>(pengelolaId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendampingAssignmentTblCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('pendampingId: $pendampingId, ')
          ..write('pengelolaId: $pengelolaId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HomestaysTblTable extends HomestaysTbl
    with TableInfo<$HomestaysTblTable, Homestay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HomestaysTblTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kodeMeta = const VerificationMeta('kode');
  @override
  late final GeneratedColumn<String> kode = GeneratedColumn<String>(
    'kode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pengelolaIdMeta = const VerificationMeta(
    'pengelolaId',
  );
  @override
  late final GeneratedColumn<String> pengelolaId = GeneratedColumn<String>(
    'pengelola_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _desaMeta = const VerificationMeta('desa');
  @override
  late final GeneratedColumn<String> desa = GeneratedColumn<String>(
    'desa',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kecamatanMeta = const VerificationMeta(
    'kecamatan',
  );
  @override
  late final GeneratedColumn<String> kecamatan = GeneratedColumn<String>(
    'kecamatan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _provinsiMeta = const VerificationMeta(
    'provinsi',
  );
  @override
  late final GeneratedColumn<String> provinsi = GeneratedColumn<String>(
    'provinsi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jumlahKamarMeta = const VerificationMeta(
    'jumlahKamar',
  );
  @override
  late final GeneratedColumn<int> jumlahKamar = GeneratedColumn<int>(
    'jumlah_kamar',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kapasitasMaksMeta = const VerificationMeta(
    'kapasitasMaks',
  );
  @override
  late final GeneratedColumn<int> kapasitasMaks = GeneratedColumn<int>(
    'kapasitas_maks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tarifDasarMeta = const VerificationMeta(
    'tarifDasar',
  );
  @override
  late final GeneratedColumn<double> tarifDasar = GeneratedColumn<double>(
    'tarif_dasar',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    kode,
    nama,
    pengelolaId,
    desa,
    kecamatan,
    provinsi,
    lat,
    lng,
    jumlahKamar,
    kapasitasMaks,
    tarifDasar,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'homestays';
  @override
  VerificationContext validateIntegrity(
    Insertable<Homestay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('kode')) {
      context.handle(
        _kodeMeta,
        kode.isAcceptableOrUnknown(data['kode']!, _kodeMeta),
      );
    } else if (isInserting) {
      context.missing(_kodeMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('pengelola_id')) {
      context.handle(
        _pengelolaIdMeta,
        pengelolaId.isAcceptableOrUnknown(
          data['pengelola_id']!,
          _pengelolaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pengelolaIdMeta);
    }
    if (data.containsKey('desa')) {
      context.handle(
        _desaMeta,
        desa.isAcceptableOrUnknown(data['desa']!, _desaMeta),
      );
    } else if (isInserting) {
      context.missing(_desaMeta);
    }
    if (data.containsKey('kecamatan')) {
      context.handle(
        _kecamatanMeta,
        kecamatan.isAcceptableOrUnknown(data['kecamatan']!, _kecamatanMeta),
      );
    } else if (isInserting) {
      context.missing(_kecamatanMeta);
    }
    if (data.containsKey('provinsi')) {
      context.handle(
        _provinsiMeta,
        provinsi.isAcceptableOrUnknown(data['provinsi']!, _provinsiMeta),
      );
    } else if (isInserting) {
      context.missing(_provinsiMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    if (data.containsKey('jumlah_kamar')) {
      context.handle(
        _jumlahKamarMeta,
        jumlahKamar.isAcceptableOrUnknown(
          data['jumlah_kamar']!,
          _jumlahKamarMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_jumlahKamarMeta);
    }
    if (data.containsKey('kapasitas_maks')) {
      context.handle(
        _kapasitasMaksMeta,
        kapasitasMaks.isAcceptableOrUnknown(
          data['kapasitas_maks']!,
          _kapasitasMaksMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_kapasitasMaksMeta);
    }
    if (data.containsKey('tarif_dasar')) {
      context.handle(
        _tarifDasarMeta,
        tarifDasar.isAcceptableOrUnknown(data['tarif_dasar']!, _tarifDasarMeta),
      );
    } else if (isInserting) {
      context.missing(_tarifDasarMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Homestay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Homestay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      kode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kode'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      pengelolaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pengelola_id'],
      )!,
      desa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desa'],
      )!,
      kecamatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kecamatan'],
      )!,
      provinsi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provinsi'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
      jumlahKamar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah_kamar'],
      )!,
      kapasitasMaks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kapasitas_maks'],
      )!,
      tarifDasar: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tarif_dasar'],
      )!,
    );
  }

  @override
  $HomestaysTblTable createAlias(String alias) {
    return $HomestaysTblTable(attachedDatabase, alias);
  }
}

class Homestay extends DataClass implements Insertable<Homestay> {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String kode;
  final String nama;
  final String pengelolaId;
  final String desa;
  final String kecamatan;
  final String provinsi;
  final double? lat;
  final double? lng;
  final int jumlahKamar;
  final int kapasitasMaks;
  final double tarifDasar;
  const Homestay({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.kode,
    required this.nama,
    required this.pengelolaId,
    required this.desa,
    required this.kecamatan,
    required this.provinsi,
    this.lat,
    this.lng,
    required this.jumlahKamar,
    required this.kapasitasMaks,
    required this.tarifDasar,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['kode'] = Variable<String>(kode);
    map['nama'] = Variable<String>(nama);
    map['pengelola_id'] = Variable<String>(pengelolaId);
    map['desa'] = Variable<String>(desa);
    map['kecamatan'] = Variable<String>(kecamatan);
    map['provinsi'] = Variable<String>(provinsi);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    map['jumlah_kamar'] = Variable<int>(jumlahKamar);
    map['kapasitas_maks'] = Variable<int>(kapasitasMaks);
    map['tarif_dasar'] = Variable<double>(tarifDasar);
    return map;
  }

  HomestaysTblCompanion toCompanion(bool nullToAbsent) {
    return HomestaysTblCompanion(
      id: Value(id),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      kode: Value(kode),
      nama: Value(nama),
      pengelolaId: Value(pengelolaId),
      desa: Value(desa),
      kecamatan: Value(kecamatan),
      provinsi: Value(provinsi),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      jumlahKamar: Value(jumlahKamar),
      kapasitasMaks: Value(kapasitasMaks),
      tarifDasar: Value(tarifDasar),
    );
  }

  factory Homestay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Homestay(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      kode: serializer.fromJson<String>(json['kode']),
      nama: serializer.fromJson<String>(json['nama']),
      pengelolaId: serializer.fromJson<String>(json['pengelolaId']),
      desa: serializer.fromJson<String>(json['desa']),
      kecamatan: serializer.fromJson<String>(json['kecamatan']),
      provinsi: serializer.fromJson<String>(json['provinsi']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      jumlahKamar: serializer.fromJson<int>(json['jumlahKamar']),
      kapasitasMaks: serializer.fromJson<int>(json['kapasitasMaks']),
      tarifDasar: serializer.fromJson<double>(json['tarifDasar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'kode': serializer.toJson<String>(kode),
      'nama': serializer.toJson<String>(nama),
      'pengelolaId': serializer.toJson<String>(pengelolaId),
      'desa': serializer.toJson<String>(desa),
      'kecamatan': serializer.toJson<String>(kecamatan),
      'provinsi': serializer.toJson<String>(provinsi),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'jumlahKamar': serializer.toJson<int>(jumlahKamar),
      'kapasitasMaks': serializer.toJson<int>(kapasitasMaks),
      'tarifDasar': serializer.toJson<double>(tarifDasar),
    };
  }

  Homestay copyWith({
    String? id,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? kode,
    String? nama,
    String? pengelolaId,
    String? desa,
    String? kecamatan,
    String? provinsi,
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
    int? jumlahKamar,
    int? kapasitasMaks,
    double? tarifDasar,
  }) => Homestay(
    id: id ?? this.id,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    kode: kode ?? this.kode,
    nama: nama ?? this.nama,
    pengelolaId: pengelolaId ?? this.pengelolaId,
    desa: desa ?? this.desa,
    kecamatan: kecamatan ?? this.kecamatan,
    provinsi: provinsi ?? this.provinsi,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
    jumlahKamar: jumlahKamar ?? this.jumlahKamar,
    kapasitasMaks: kapasitasMaks ?? this.kapasitasMaks,
    tarifDasar: tarifDasar ?? this.tarifDasar,
  );
  Homestay copyWithCompanion(HomestaysTblCompanion data) {
    return Homestay(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      kode: data.kode.present ? data.kode.value : this.kode,
      nama: data.nama.present ? data.nama.value : this.nama,
      pengelolaId: data.pengelolaId.present
          ? data.pengelolaId.value
          : this.pengelolaId,
      desa: data.desa.present ? data.desa.value : this.desa,
      kecamatan: data.kecamatan.present ? data.kecamatan.value : this.kecamatan,
      provinsi: data.provinsi.present ? data.provinsi.value : this.provinsi,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      jumlahKamar: data.jumlahKamar.present
          ? data.jumlahKamar.value
          : this.jumlahKamar,
      kapasitasMaks: data.kapasitasMaks.present
          ? data.kapasitasMaks.value
          : this.kapasitasMaks,
      tarifDasar: data.tarifDasar.present
          ? data.tarifDasar.value
          : this.tarifDasar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Homestay(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('kode: $kode, ')
          ..write('nama: $nama, ')
          ..write('pengelolaId: $pengelolaId, ')
          ..write('desa: $desa, ')
          ..write('kecamatan: $kecamatan, ')
          ..write('provinsi: $provinsi, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('jumlahKamar: $jumlahKamar, ')
          ..write('kapasitasMaks: $kapasitasMaks, ')
          ..write('tarifDasar: $tarifDasar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    kode,
    nama,
    pengelolaId,
    desa,
    kecamatan,
    provinsi,
    lat,
    lng,
    jumlahKamar,
    kapasitasMaks,
    tarifDasar,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Homestay &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.kode == this.kode &&
          other.nama == this.nama &&
          other.pengelolaId == this.pengelolaId &&
          other.desa == this.desa &&
          other.kecamatan == this.kecamatan &&
          other.provinsi == this.provinsi &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.jumlahKamar == this.jumlahKamar &&
          other.kapasitasMaks == this.kapasitasMaks &&
          other.tarifDasar == this.tarifDasar);
}

class HomestaysTblCompanion extends UpdateCompanion<Homestay> {
  final Value<String> id;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> kode;
  final Value<String> nama;
  final Value<String> pengelolaId;
  final Value<String> desa;
  final Value<String> kecamatan;
  final Value<String> provinsi;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<int> jumlahKamar;
  final Value<int> kapasitasMaks;
  final Value<double> tarifDasar;
  final Value<int> rowid;
  const HomestaysTblCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.kode = const Value.absent(),
    this.nama = const Value.absent(),
    this.pengelolaId = const Value.absent(),
    this.desa = const Value.absent(),
    this.kecamatan = const Value.absent(),
    this.provinsi = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.jumlahKamar = const Value.absent(),
    this.kapasitasMaks = const Value.absent(),
    this.tarifDasar = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HomestaysTblCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String kode,
    required String nama,
    required String pengelolaId,
    required String desa,
    required String kecamatan,
    required String provinsi,
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    required int jumlahKamar,
    required int kapasitasMaks,
    required double tarifDasar,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kode = Value(kode),
       nama = Value(nama),
       pengelolaId = Value(pengelolaId),
       desa = Value(desa),
       kecamatan = Value(kecamatan),
       provinsi = Value(provinsi),
       jumlahKamar = Value(jumlahKamar),
       kapasitasMaks = Value(kapasitasMaks),
       tarifDasar = Value(tarifDasar);
  static Insertable<Homestay> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? kode,
    Expression<String>? nama,
    Expression<String>? pengelolaId,
    Expression<String>? desa,
    Expression<String>? kecamatan,
    Expression<String>? provinsi,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? jumlahKamar,
    Expression<int>? kapasitasMaks,
    Expression<double>? tarifDasar,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (kode != null) 'kode': kode,
      if (nama != null) 'nama': nama,
      if (pengelolaId != null) 'pengelola_id': pengelolaId,
      if (desa != null) 'desa': desa,
      if (kecamatan != null) 'kecamatan': kecamatan,
      if (provinsi != null) 'provinsi': provinsi,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (jumlahKamar != null) 'jumlah_kamar': jumlahKamar,
      if (kapasitasMaks != null) 'kapasitas_maks': kapasitasMaks,
      if (tarifDasar != null) 'tarif_dasar': tarifDasar,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HomestaysTblCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? kode,
    Value<String>? nama,
    Value<String>? pengelolaId,
    Value<String>? desa,
    Value<String>? kecamatan,
    Value<String>? provinsi,
    Value<double?>? lat,
    Value<double?>? lng,
    Value<int>? jumlahKamar,
    Value<int>? kapasitasMaks,
    Value<double>? tarifDasar,
    Value<int>? rowid,
  }) {
    return HomestaysTblCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      kode: kode ?? this.kode,
      nama: nama ?? this.nama,
      pengelolaId: pengelolaId ?? this.pengelolaId,
      desa: desa ?? this.desa,
      kecamatan: kecamatan ?? this.kecamatan,
      provinsi: provinsi ?? this.provinsi,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      jumlahKamar: jumlahKamar ?? this.jumlahKamar,
      kapasitasMaks: kapasitasMaks ?? this.kapasitasMaks,
      tarifDasar: tarifDasar ?? this.tarifDasar,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (kode.present) {
      map['kode'] = Variable<String>(kode.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (pengelolaId.present) {
      map['pengelola_id'] = Variable<String>(pengelolaId.value);
    }
    if (desa.present) {
      map['desa'] = Variable<String>(desa.value);
    }
    if (kecamatan.present) {
      map['kecamatan'] = Variable<String>(kecamatan.value);
    }
    if (provinsi.present) {
      map['provinsi'] = Variable<String>(provinsi.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (jumlahKamar.present) {
      map['jumlah_kamar'] = Variable<int>(jumlahKamar.value);
    }
    if (kapasitasMaks.present) {
      map['kapasitas_maks'] = Variable<int>(kapasitasMaks.value);
    }
    if (tarifDasar.present) {
      map['tarif_dasar'] = Variable<double>(tarifDasar.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HomestaysTblCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('kode: $kode, ')
          ..write('nama: $nama, ')
          ..write('pengelolaId: $pengelolaId, ')
          ..write('desa: $desa, ')
          ..write('kecamatan: $kecamatan, ')
          ..write('provinsi: $provinsi, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('jumlahKamar: $jumlahKamar, ')
          ..write('kapasitasMaks: $kapasitasMaks, ')
          ..write('tarifDasar: $tarifDasar, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MusimTblTable extends MusimTbl with TableInfo<$MusimTblTable, Musim> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MusimTblTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMulaiMeta = const VerificationMeta(
    'tanggalMulai',
  );
  @override
  late final GeneratedColumn<String> tanggalMulai = GeneratedColumn<String>(
    'tanggal_mulai',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalSelesaiMeta = const VerificationMeta(
    'tanggalSelesai',
  );
  @override
  late final GeneratedColumn<String> tanggalSelesai = GeneratedColumn<String>(
    'tanggal_selesai',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _faktorMeta = const VerificationMeta('faktor');
  @override
  late final GeneratedColumn<double> faktor = GeneratedColumn<double>(
    'faktor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    nama,
    tanggalMulai,
    tanggalSelesai,
    faktor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'musim';
  @override
  VerificationContext validateIntegrity(
    Insertable<Musim> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('tanggal_mulai')) {
      context.handle(
        _tanggalMulaiMeta,
        tanggalMulai.isAcceptableOrUnknown(
          data['tanggal_mulai']!,
          _tanggalMulaiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tanggalMulaiMeta);
    }
    if (data.containsKey('tanggal_selesai')) {
      context.handle(
        _tanggalSelesaiMeta,
        tanggalSelesai.isAcceptableOrUnknown(
          data['tanggal_selesai']!,
          _tanggalSelesaiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tanggalSelesaiMeta);
    }
    if (data.containsKey('faktor')) {
      context.handle(
        _faktorMeta,
        faktor.isAcceptableOrUnknown(data['faktor']!, _faktorMeta),
      );
    } else if (isInserting) {
      context.missing(_faktorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Musim map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Musim(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      tanggalMulai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal_mulai'],
      )!,
      tanggalSelesai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal_selesai'],
      )!,
      faktor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}faktor'],
      )!,
    );
  }

  @override
  $MusimTblTable createAlias(String alias) {
    return $MusimTblTable(attachedDatabase, alias);
  }
}

class Musim extends DataClass implements Insertable<Musim> {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String nama;
  final String tanggalMulai;
  final String tanggalSelesai;
  final double faktor;
  const Musim({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.nama,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.faktor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['nama'] = Variable<String>(nama);
    map['tanggal_mulai'] = Variable<String>(tanggalMulai);
    map['tanggal_selesai'] = Variable<String>(tanggalSelesai);
    map['faktor'] = Variable<double>(faktor);
    return map;
  }

  MusimTblCompanion toCompanion(bool nullToAbsent) {
    return MusimTblCompanion(
      id: Value(id),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      nama: Value(nama),
      tanggalMulai: Value(tanggalMulai),
      tanggalSelesai: Value(tanggalSelesai),
      faktor: Value(faktor),
    );
  }

  factory Musim.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Musim(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      nama: serializer.fromJson<String>(json['nama']),
      tanggalMulai: serializer.fromJson<String>(json['tanggalMulai']),
      tanggalSelesai: serializer.fromJson<String>(json['tanggalSelesai']),
      faktor: serializer.fromJson<double>(json['faktor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'nama': serializer.toJson<String>(nama),
      'tanggalMulai': serializer.toJson<String>(tanggalMulai),
      'tanggalSelesai': serializer.toJson<String>(tanggalSelesai),
      'faktor': serializer.toJson<double>(faktor),
    };
  }

  Musim copyWith({
    String? id,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? nama,
    String? tanggalMulai,
    String? tanggalSelesai,
    double? faktor,
  }) => Musim(
    id: id ?? this.id,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    nama: nama ?? this.nama,
    tanggalMulai: tanggalMulai ?? this.tanggalMulai,
    tanggalSelesai: tanggalSelesai ?? this.tanggalSelesai,
    faktor: faktor ?? this.faktor,
  );
  Musim copyWithCompanion(MusimTblCompanion data) {
    return Musim(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      nama: data.nama.present ? data.nama.value : this.nama,
      tanggalMulai: data.tanggalMulai.present
          ? data.tanggalMulai.value
          : this.tanggalMulai,
      tanggalSelesai: data.tanggalSelesai.present
          ? data.tanggalSelesai.value
          : this.tanggalSelesai,
      faktor: data.faktor.present ? data.faktor.value : this.faktor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Musim(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('nama: $nama, ')
          ..write('tanggalMulai: $tanggalMulai, ')
          ..write('tanggalSelesai: $tanggalSelesai, ')
          ..write('faktor: $faktor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    nama,
    tanggalMulai,
    tanggalSelesai,
    faktor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Musim &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.nama == this.nama &&
          other.tanggalMulai == this.tanggalMulai &&
          other.tanggalSelesai == this.tanggalSelesai &&
          other.faktor == this.faktor);
}

class MusimTblCompanion extends UpdateCompanion<Musim> {
  final Value<String> id;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> nama;
  final Value<String> tanggalMulai;
  final Value<String> tanggalSelesai;
  final Value<double> faktor;
  final Value<int> rowid;
  const MusimTblCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.nama = const Value.absent(),
    this.tanggalMulai = const Value.absent(),
    this.tanggalSelesai = const Value.absent(),
    this.faktor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MusimTblCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String nama,
    required String tanggalMulai,
    required String tanggalSelesai,
    required double faktor,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nama = Value(nama),
       tanggalMulai = Value(tanggalMulai),
       tanggalSelesai = Value(tanggalSelesai),
       faktor = Value(faktor);
  static Insertable<Musim> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? nama,
    Expression<String>? tanggalMulai,
    Expression<String>? tanggalSelesai,
    Expression<double>? faktor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (nama != null) 'nama': nama,
      if (tanggalMulai != null) 'tanggal_mulai': tanggalMulai,
      if (tanggalSelesai != null) 'tanggal_selesai': tanggalSelesai,
      if (faktor != null) 'faktor': faktor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MusimTblCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? nama,
    Value<String>? tanggalMulai,
    Value<String>? tanggalSelesai,
    Value<double>? faktor,
    Value<int>? rowid,
  }) {
    return MusimTblCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      nama: nama ?? this.nama,
      tanggalMulai: tanggalMulai ?? this.tanggalMulai,
      tanggalSelesai: tanggalSelesai ?? this.tanggalSelesai,
      faktor: faktor ?? this.faktor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (tanggalMulai.present) {
      map['tanggal_mulai'] = Variable<String>(tanggalMulai.value);
    }
    if (tanggalSelesai.present) {
      map['tanggal_selesai'] = Variable<String>(tanggalSelesai.value);
    }
    if (faktor.present) {
      map['faktor'] = Variable<double>(faktor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MusimTblCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('nama: $nama, ')
          ..write('tanggalMulai: $tanggalMulai, ')
          ..write('tanggalSelesai: $tanggalSelesai, ')
          ..write('faktor: $faktor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PengaturanTblTable extends PengaturanTbl
    with TableInfo<$PengaturanTblTable, Pengaturan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PengaturanTblTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _persenKomisiDefaultMeta =
      const VerificationMeta('persenKomisiDefault');
  @override
  late final GeneratedColumn<double> persenKomisiDefault =
      GeneratedColumn<double>(
        'persen_komisi_default',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(10),
      );
  static const VerificationMeta _batasHariApprovalMeta = const VerificationMeta(
    'batasHariApproval',
  );
  @override
  late final GeneratedColumn<int> batasHariApproval = GeneratedColumn<int>(
    'batas_hari_approval',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    persenKomisiDefault,
    batasHariApproval,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pengaturan';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pengaturan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('persen_komisi_default')) {
      context.handle(
        _persenKomisiDefaultMeta,
        persenKomisiDefault.isAcceptableOrUnknown(
          data['persen_komisi_default']!,
          _persenKomisiDefaultMeta,
        ),
      );
    }
    if (data.containsKey('batas_hari_approval')) {
      context.handle(
        _batasHariApprovalMeta,
        batasHariApproval.isAcceptableOrUnknown(
          data['batas_hari_approval']!,
          _batasHariApprovalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pengaturan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pengaturan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      persenKomisiDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}persen_komisi_default'],
      )!,
      batasHariApproval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}batas_hari_approval'],
      )!,
    );
  }

  @override
  $PengaturanTblTable createAlias(String alias) {
    return $PengaturanTblTable(attachedDatabase, alias);
  }
}

class Pengaturan extends DataClass implements Insertable<Pengaturan> {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double persenKomisiDefault;
  final int batasHariApproval;
  const Pengaturan({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.persenKomisiDefault,
    required this.batasHariApproval,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['persen_komisi_default'] = Variable<double>(persenKomisiDefault);
    map['batas_hari_approval'] = Variable<int>(batasHariApproval);
    return map;
  }

  PengaturanTblCompanion toCompanion(bool nullToAbsent) {
    return PengaturanTblCompanion(
      id: Value(id),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      persenKomisiDefault: Value(persenKomisiDefault),
      batasHariApproval: Value(batasHariApproval),
    );
  }

  factory Pengaturan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pengaturan(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      persenKomisiDefault: serializer.fromJson<double>(
        json['persenKomisiDefault'],
      ),
      batasHariApproval: serializer.fromJson<int>(json['batasHariApproval']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'persenKomisiDefault': serializer.toJson<double>(persenKomisiDefault),
      'batasHariApproval': serializer.toJson<int>(batasHariApproval),
    };
  }

  Pengaturan copyWith({
    String? id,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    double? persenKomisiDefault,
    int? batasHariApproval,
  }) => Pengaturan(
    id: id ?? this.id,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    persenKomisiDefault: persenKomisiDefault ?? this.persenKomisiDefault,
    batasHariApproval: batasHariApproval ?? this.batasHariApproval,
  );
  Pengaturan copyWithCompanion(PengaturanTblCompanion data) {
    return Pengaturan(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      persenKomisiDefault: data.persenKomisiDefault.present
          ? data.persenKomisiDefault.value
          : this.persenKomisiDefault,
      batasHariApproval: data.batasHariApproval.present
          ? data.batasHariApproval.value
          : this.batasHariApproval,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pengaturan(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('persenKomisiDefault: $persenKomisiDefault, ')
          ..write('batasHariApproval: $batasHariApproval')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    persenKomisiDefault,
    batasHariApproval,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pengaturan &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.persenKomisiDefault == this.persenKomisiDefault &&
          other.batasHariApproval == this.batasHariApproval);
}

class PengaturanTblCompanion extends UpdateCompanion<Pengaturan> {
  final Value<String> id;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<double> persenKomisiDefault;
  final Value<int> batasHariApproval;
  final Value<int> rowid;
  const PengaturanTblCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.persenKomisiDefault = const Value.absent(),
    this.batasHariApproval = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PengaturanTblCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.persenKomisiDefault = const Value.absent(),
    this.batasHariApproval = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Pengaturan> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<double>? persenKomisiDefault,
    Expression<int>? batasHariApproval,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (persenKomisiDefault != null)
        'persen_komisi_default': persenKomisiDefault,
      if (batasHariApproval != null) 'batas_hari_approval': batasHariApproval,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PengaturanTblCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<double>? persenKomisiDefault,
    Value<int>? batasHariApproval,
    Value<int>? rowid,
  }) {
    return PengaturanTblCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      persenKomisiDefault: persenKomisiDefault ?? this.persenKomisiDefault,
      batasHariApproval: batasHariApproval ?? this.batasHariApproval,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (persenKomisiDefault.present) {
      map['persen_komisi_default'] = Variable<double>(
        persenKomisiDefault.value,
      );
    }
    if (batasHariApproval.present) {
      map['batas_hari_approval'] = Variable<int>(batasHariApproval.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PengaturanTblCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('persenKomisiDefault: $persenKomisiDefault, ')
          ..write('batasHariApproval: $batasHariApproval, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReservasiTblTable extends ReservasiTbl
    with TableInfo<$ReservasiTblTable, Reservasi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReservasiTblTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kodeMeta = const VerificationMeta('kode');
  @override
  late final GeneratedColumn<String> kode = GeneratedColumn<String>(
    'kode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _homestayIdMeta = const VerificationMeta(
    'homestayId',
  );
  @override
  late final GeneratedColumn<String> homestayId = GeneratedColumn<String>(
    'homestay_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _agenIdMeta = const VerificationMeta('agenId');
  @override
  late final GeneratedColumn<String> agenId = GeneratedColumn<String>(
    'agen_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tglCheckinMeta = const VerificationMeta(
    'tglCheckin',
  );
  @override
  late final GeneratedColumn<String> tglCheckin = GeneratedColumn<String>(
    'tgl_checkin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tglCheckoutMeta = const VerificationMeta(
    'tglCheckout',
  );
  @override
  late final GeneratedColumn<String> tglCheckout = GeneratedColumn<String>(
    'tgl_checkout',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahTamuDipesanMeta = const VerificationMeta(
    'jumlahTamuDipesan',
  );
  @override
  late final GeneratedColumn<int> jumlahTamuDipesan = GeneratedColumn<int>(
    'jumlah_tamu_dipesan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahTamuDatangMeta = const VerificationMeta(
    'jumlahTamuDatang',
  );
  @override
  late final GeneratedColumn<int> jumlahTamuDatang = GeneratedColumn<int>(
    'jumlah_tamu_datang',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaPemesanMeta = const VerificationMeta(
    'namaPemesan',
  );
  @override
  late final GeneratedColumn<String> namaPemesan = GeneratedColumn<String>(
    'nama_pemesan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hpPemesanMeta = const VerificationMeta(
    'hpPemesan',
  );
  @override
  late final GeneratedColumn<String> hpPemesan = GeneratedColumn<String>(
    'hp_pemesan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<double> total = GeneratedColumn<double>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _komisiMeta = const VerificationMeta('komisi');
  @override
  late final GeneratedColumn<double> komisi = GeneratedColumn<double>(
    'komisi',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bagianPengelolaMeta = const VerificationMeta(
    'bagianPengelola',
  );
  @override
  late final GeneratedColumn<double> bagianPengelola = GeneratedColumn<double>(
    'bagian_pengelola',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dipesan'),
  );
  static const VerificationMeta _qrTokenMeta = const VerificationMeta(
    'qrToken',
  );
  @override
  late final GeneratedColumn<String> qrToken = GeneratedColumn<String>(
    'qr_token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dibuatOlehMeta = const VerificationMeta(
    'dibuatOleh',
  );
  @override
  late final GeneratedColumn<String> dibuatOleh = GeneratedColumn<String>(
    'dibuat_oleh',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atasNamaMeta = const VerificationMeta(
    'atasNama',
  );
  @override
  late final GeneratedColumn<String> atasNama = GeneratedColumn<String>(
    'atas_nama',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    kode,
    homestayId,
    agenId,
    tglCheckin,
    tglCheckout,
    jumlahTamuDipesan,
    jumlahTamuDatang,
    namaPemesan,
    hpPemesan,
    total,
    komisi,
    bagianPengelola,
    status,
    qrToken,
    dibuatOleh,
    atasNama,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reservasi';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reservasi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('kode')) {
      context.handle(
        _kodeMeta,
        kode.isAcceptableOrUnknown(data['kode']!, _kodeMeta),
      );
    } else if (isInserting) {
      context.missing(_kodeMeta);
    }
    if (data.containsKey('homestay_id')) {
      context.handle(
        _homestayIdMeta,
        homestayId.isAcceptableOrUnknown(data['homestay_id']!, _homestayIdMeta),
      );
    } else if (isInserting) {
      context.missing(_homestayIdMeta);
    }
    if (data.containsKey('agen_id')) {
      context.handle(
        _agenIdMeta,
        agenId.isAcceptableOrUnknown(data['agen_id']!, _agenIdMeta),
      );
    }
    if (data.containsKey('tgl_checkin')) {
      context.handle(
        _tglCheckinMeta,
        tglCheckin.isAcceptableOrUnknown(data['tgl_checkin']!, _tglCheckinMeta),
      );
    } else if (isInserting) {
      context.missing(_tglCheckinMeta);
    }
    if (data.containsKey('tgl_checkout')) {
      context.handle(
        _tglCheckoutMeta,
        tglCheckout.isAcceptableOrUnknown(
          data['tgl_checkout']!,
          _tglCheckoutMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tglCheckoutMeta);
    }
    if (data.containsKey('jumlah_tamu_dipesan')) {
      context.handle(
        _jumlahTamuDipesanMeta,
        jumlahTamuDipesan.isAcceptableOrUnknown(
          data['jumlah_tamu_dipesan']!,
          _jumlahTamuDipesanMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_jumlahTamuDipesanMeta);
    }
    if (data.containsKey('jumlah_tamu_datang')) {
      context.handle(
        _jumlahTamuDatangMeta,
        jumlahTamuDatang.isAcceptableOrUnknown(
          data['jumlah_tamu_datang']!,
          _jumlahTamuDatangMeta,
        ),
      );
    }
    if (data.containsKey('nama_pemesan')) {
      context.handle(
        _namaPemesanMeta,
        namaPemesan.isAcceptableOrUnknown(
          data['nama_pemesan']!,
          _namaPemesanMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaPemesanMeta);
    }
    if (data.containsKey('hp_pemesan')) {
      context.handle(
        _hpPemesanMeta,
        hpPemesan.isAcceptableOrUnknown(data['hp_pemesan']!, _hpPemesanMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    if (data.containsKey('komisi')) {
      context.handle(
        _komisiMeta,
        komisi.isAcceptableOrUnknown(data['komisi']!, _komisiMeta),
      );
    }
    if (data.containsKey('bagian_pengelola')) {
      context.handle(
        _bagianPengelolaMeta,
        bagianPengelola.isAcceptableOrUnknown(
          data['bagian_pengelola']!,
          _bagianPengelolaMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('qr_token')) {
      context.handle(
        _qrTokenMeta,
        qrToken.isAcceptableOrUnknown(data['qr_token']!, _qrTokenMeta),
      );
    } else if (isInserting) {
      context.missing(_qrTokenMeta);
    }
    if (data.containsKey('dibuat_oleh')) {
      context.handle(
        _dibuatOlehMeta,
        dibuatOleh.isAcceptableOrUnknown(data['dibuat_oleh']!, _dibuatOlehMeta),
      );
    }
    if (data.containsKey('atas_nama')) {
      context.handle(
        _atasNamaMeta,
        atasNama.isAcceptableOrUnknown(data['atas_nama']!, _atasNamaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reservasi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reservasi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      kode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kode'],
      )!,
      homestayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}homestay_id'],
      )!,
      agenId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}agen_id'],
      ),
      tglCheckin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tgl_checkin'],
      )!,
      tglCheckout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tgl_checkout'],
      )!,
      jumlahTamuDipesan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah_tamu_dipesan'],
      )!,
      jumlahTamuDatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah_tamu_datang'],
      ),
      namaPemesan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_pemesan'],
      )!,
      hpPemesan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hp_pemesan'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total'],
      )!,
      komisi: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}komisi'],
      )!,
      bagianPengelola: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bagian_pengelola'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      qrToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qr_token'],
      )!,
      dibuatOleh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dibuat_oleh'],
      ),
      atasNama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}atas_nama'],
      ),
    );
  }

  @override
  $ReservasiTblTable createAlias(String alias) {
    return $ReservasiTblTable(attachedDatabase, alias);
  }
}

class Reservasi extends DataClass implements Insertable<Reservasi> {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String kode;
  final String homestayId;
  final String? agenId;
  final String tglCheckin;
  final String tglCheckout;
  final int jumlahTamuDipesan;
  final int? jumlahTamuDatang;
  final String namaPemesan;
  final String? hpPemesan;
  final double total;
  final double komisi;
  final double bagianPengelola;
  final String status;
  final String qrToken;
  final String? dibuatOleh;
  final String? atasNama;
  const Reservasi({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.kode,
    required this.homestayId,
    this.agenId,
    required this.tglCheckin,
    required this.tglCheckout,
    required this.jumlahTamuDipesan,
    this.jumlahTamuDatang,
    required this.namaPemesan,
    this.hpPemesan,
    required this.total,
    required this.komisi,
    required this.bagianPengelola,
    required this.status,
    required this.qrToken,
    this.dibuatOleh,
    this.atasNama,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['kode'] = Variable<String>(kode);
    map['homestay_id'] = Variable<String>(homestayId);
    if (!nullToAbsent || agenId != null) {
      map['agen_id'] = Variable<String>(agenId);
    }
    map['tgl_checkin'] = Variable<String>(tglCheckin);
    map['tgl_checkout'] = Variable<String>(tglCheckout);
    map['jumlah_tamu_dipesan'] = Variable<int>(jumlahTamuDipesan);
    if (!nullToAbsent || jumlahTamuDatang != null) {
      map['jumlah_tamu_datang'] = Variable<int>(jumlahTamuDatang);
    }
    map['nama_pemesan'] = Variable<String>(namaPemesan);
    if (!nullToAbsent || hpPemesan != null) {
      map['hp_pemesan'] = Variable<String>(hpPemesan);
    }
    map['total'] = Variable<double>(total);
    map['komisi'] = Variable<double>(komisi);
    map['bagian_pengelola'] = Variable<double>(bagianPengelola);
    map['status'] = Variable<String>(status);
    map['qr_token'] = Variable<String>(qrToken);
    if (!nullToAbsent || dibuatOleh != null) {
      map['dibuat_oleh'] = Variable<String>(dibuatOleh);
    }
    if (!nullToAbsent || atasNama != null) {
      map['atas_nama'] = Variable<String>(atasNama);
    }
    return map;
  }

  ReservasiTblCompanion toCompanion(bool nullToAbsent) {
    return ReservasiTblCompanion(
      id: Value(id),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      kode: Value(kode),
      homestayId: Value(homestayId),
      agenId: agenId == null && nullToAbsent
          ? const Value.absent()
          : Value(agenId),
      tglCheckin: Value(tglCheckin),
      tglCheckout: Value(tglCheckout),
      jumlahTamuDipesan: Value(jumlahTamuDipesan),
      jumlahTamuDatang: jumlahTamuDatang == null && nullToAbsent
          ? const Value.absent()
          : Value(jumlahTamuDatang),
      namaPemesan: Value(namaPemesan),
      hpPemesan: hpPemesan == null && nullToAbsent
          ? const Value.absent()
          : Value(hpPemesan),
      total: Value(total),
      komisi: Value(komisi),
      bagianPengelola: Value(bagianPengelola),
      status: Value(status),
      qrToken: Value(qrToken),
      dibuatOleh: dibuatOleh == null && nullToAbsent
          ? const Value.absent()
          : Value(dibuatOleh),
      atasNama: atasNama == null && nullToAbsent
          ? const Value.absent()
          : Value(atasNama),
    );
  }

  factory Reservasi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reservasi(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      kode: serializer.fromJson<String>(json['kode']),
      homestayId: serializer.fromJson<String>(json['homestayId']),
      agenId: serializer.fromJson<String?>(json['agenId']),
      tglCheckin: serializer.fromJson<String>(json['tglCheckin']),
      tglCheckout: serializer.fromJson<String>(json['tglCheckout']),
      jumlahTamuDipesan: serializer.fromJson<int>(json['jumlahTamuDipesan']),
      jumlahTamuDatang: serializer.fromJson<int?>(json['jumlahTamuDatang']),
      namaPemesan: serializer.fromJson<String>(json['namaPemesan']),
      hpPemesan: serializer.fromJson<String?>(json['hpPemesan']),
      total: serializer.fromJson<double>(json['total']),
      komisi: serializer.fromJson<double>(json['komisi']),
      bagianPengelola: serializer.fromJson<double>(json['bagianPengelola']),
      status: serializer.fromJson<String>(json['status']),
      qrToken: serializer.fromJson<String>(json['qrToken']),
      dibuatOleh: serializer.fromJson<String?>(json['dibuatOleh']),
      atasNama: serializer.fromJson<String?>(json['atasNama']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'kode': serializer.toJson<String>(kode),
      'homestayId': serializer.toJson<String>(homestayId),
      'agenId': serializer.toJson<String?>(agenId),
      'tglCheckin': serializer.toJson<String>(tglCheckin),
      'tglCheckout': serializer.toJson<String>(tglCheckout),
      'jumlahTamuDipesan': serializer.toJson<int>(jumlahTamuDipesan),
      'jumlahTamuDatang': serializer.toJson<int?>(jumlahTamuDatang),
      'namaPemesan': serializer.toJson<String>(namaPemesan),
      'hpPemesan': serializer.toJson<String?>(hpPemesan),
      'total': serializer.toJson<double>(total),
      'komisi': serializer.toJson<double>(komisi),
      'bagianPengelola': serializer.toJson<double>(bagianPengelola),
      'status': serializer.toJson<String>(status),
      'qrToken': serializer.toJson<String>(qrToken),
      'dibuatOleh': serializer.toJson<String?>(dibuatOleh),
      'atasNama': serializer.toJson<String?>(atasNama),
    };
  }

  Reservasi copyWith({
    String? id,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? kode,
    String? homestayId,
    Value<String?> agenId = const Value.absent(),
    String? tglCheckin,
    String? tglCheckout,
    int? jumlahTamuDipesan,
    Value<int?> jumlahTamuDatang = const Value.absent(),
    String? namaPemesan,
    Value<String?> hpPemesan = const Value.absent(),
    double? total,
    double? komisi,
    double? bagianPengelola,
    String? status,
    String? qrToken,
    Value<String?> dibuatOleh = const Value.absent(),
    Value<String?> atasNama = const Value.absent(),
  }) => Reservasi(
    id: id ?? this.id,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    kode: kode ?? this.kode,
    homestayId: homestayId ?? this.homestayId,
    agenId: agenId.present ? agenId.value : this.agenId,
    tglCheckin: tglCheckin ?? this.tglCheckin,
    tglCheckout: tglCheckout ?? this.tglCheckout,
    jumlahTamuDipesan: jumlahTamuDipesan ?? this.jumlahTamuDipesan,
    jumlahTamuDatang: jumlahTamuDatang.present
        ? jumlahTamuDatang.value
        : this.jumlahTamuDatang,
    namaPemesan: namaPemesan ?? this.namaPemesan,
    hpPemesan: hpPemesan.present ? hpPemesan.value : this.hpPemesan,
    total: total ?? this.total,
    komisi: komisi ?? this.komisi,
    bagianPengelola: bagianPengelola ?? this.bagianPengelola,
    status: status ?? this.status,
    qrToken: qrToken ?? this.qrToken,
    dibuatOleh: dibuatOleh.present ? dibuatOleh.value : this.dibuatOleh,
    atasNama: atasNama.present ? atasNama.value : this.atasNama,
  );
  Reservasi copyWithCompanion(ReservasiTblCompanion data) {
    return Reservasi(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      kode: data.kode.present ? data.kode.value : this.kode,
      homestayId: data.homestayId.present
          ? data.homestayId.value
          : this.homestayId,
      agenId: data.agenId.present ? data.agenId.value : this.agenId,
      tglCheckin: data.tglCheckin.present
          ? data.tglCheckin.value
          : this.tglCheckin,
      tglCheckout: data.tglCheckout.present
          ? data.tglCheckout.value
          : this.tglCheckout,
      jumlahTamuDipesan: data.jumlahTamuDipesan.present
          ? data.jumlahTamuDipesan.value
          : this.jumlahTamuDipesan,
      jumlahTamuDatang: data.jumlahTamuDatang.present
          ? data.jumlahTamuDatang.value
          : this.jumlahTamuDatang,
      namaPemesan: data.namaPemesan.present
          ? data.namaPemesan.value
          : this.namaPemesan,
      hpPemesan: data.hpPemesan.present ? data.hpPemesan.value : this.hpPemesan,
      total: data.total.present ? data.total.value : this.total,
      komisi: data.komisi.present ? data.komisi.value : this.komisi,
      bagianPengelola: data.bagianPengelola.present
          ? data.bagianPengelola.value
          : this.bagianPengelola,
      status: data.status.present ? data.status.value : this.status,
      qrToken: data.qrToken.present ? data.qrToken.value : this.qrToken,
      dibuatOleh: data.dibuatOleh.present
          ? data.dibuatOleh.value
          : this.dibuatOleh,
      atasNama: data.atasNama.present ? data.atasNama.value : this.atasNama,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reservasi(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('kode: $kode, ')
          ..write('homestayId: $homestayId, ')
          ..write('agenId: $agenId, ')
          ..write('tglCheckin: $tglCheckin, ')
          ..write('tglCheckout: $tglCheckout, ')
          ..write('jumlahTamuDipesan: $jumlahTamuDipesan, ')
          ..write('jumlahTamuDatang: $jumlahTamuDatang, ')
          ..write('namaPemesan: $namaPemesan, ')
          ..write('hpPemesan: $hpPemesan, ')
          ..write('total: $total, ')
          ..write('komisi: $komisi, ')
          ..write('bagianPengelola: $bagianPengelola, ')
          ..write('status: $status, ')
          ..write('qrToken: $qrToken, ')
          ..write('dibuatOleh: $dibuatOleh, ')
          ..write('atasNama: $atasNama')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    kode,
    homestayId,
    agenId,
    tglCheckin,
    tglCheckout,
    jumlahTamuDipesan,
    jumlahTamuDatang,
    namaPemesan,
    hpPemesan,
    total,
    komisi,
    bagianPengelola,
    status,
    qrToken,
    dibuatOleh,
    atasNama,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reservasi &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.kode == this.kode &&
          other.homestayId == this.homestayId &&
          other.agenId == this.agenId &&
          other.tglCheckin == this.tglCheckin &&
          other.tglCheckout == this.tglCheckout &&
          other.jumlahTamuDipesan == this.jumlahTamuDipesan &&
          other.jumlahTamuDatang == this.jumlahTamuDatang &&
          other.namaPemesan == this.namaPemesan &&
          other.hpPemesan == this.hpPemesan &&
          other.total == this.total &&
          other.komisi == this.komisi &&
          other.bagianPengelola == this.bagianPengelola &&
          other.status == this.status &&
          other.qrToken == this.qrToken &&
          other.dibuatOleh == this.dibuatOleh &&
          other.atasNama == this.atasNama);
}

class ReservasiTblCompanion extends UpdateCompanion<Reservasi> {
  final Value<String> id;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> kode;
  final Value<String> homestayId;
  final Value<String?> agenId;
  final Value<String> tglCheckin;
  final Value<String> tglCheckout;
  final Value<int> jumlahTamuDipesan;
  final Value<int?> jumlahTamuDatang;
  final Value<String> namaPemesan;
  final Value<String?> hpPemesan;
  final Value<double> total;
  final Value<double> komisi;
  final Value<double> bagianPengelola;
  final Value<String> status;
  final Value<String> qrToken;
  final Value<String?> dibuatOleh;
  final Value<String?> atasNama;
  final Value<int> rowid;
  const ReservasiTblCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.kode = const Value.absent(),
    this.homestayId = const Value.absent(),
    this.agenId = const Value.absent(),
    this.tglCheckin = const Value.absent(),
    this.tglCheckout = const Value.absent(),
    this.jumlahTamuDipesan = const Value.absent(),
    this.jumlahTamuDatang = const Value.absent(),
    this.namaPemesan = const Value.absent(),
    this.hpPemesan = const Value.absent(),
    this.total = const Value.absent(),
    this.komisi = const Value.absent(),
    this.bagianPengelola = const Value.absent(),
    this.status = const Value.absent(),
    this.qrToken = const Value.absent(),
    this.dibuatOleh = const Value.absent(),
    this.atasNama = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReservasiTblCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String kode,
    required String homestayId,
    this.agenId = const Value.absent(),
    required String tglCheckin,
    required String tglCheckout,
    required int jumlahTamuDipesan,
    this.jumlahTamuDatang = const Value.absent(),
    required String namaPemesan,
    this.hpPemesan = const Value.absent(),
    this.total = const Value.absent(),
    this.komisi = const Value.absent(),
    this.bagianPengelola = const Value.absent(),
    this.status = const Value.absent(),
    required String qrToken,
    this.dibuatOleh = const Value.absent(),
    this.atasNama = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kode = Value(kode),
       homestayId = Value(homestayId),
       tglCheckin = Value(tglCheckin),
       tglCheckout = Value(tglCheckout),
       jumlahTamuDipesan = Value(jumlahTamuDipesan),
       namaPemesan = Value(namaPemesan),
       qrToken = Value(qrToken);
  static Insertable<Reservasi> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? kode,
    Expression<String>? homestayId,
    Expression<String>? agenId,
    Expression<String>? tglCheckin,
    Expression<String>? tglCheckout,
    Expression<int>? jumlahTamuDipesan,
    Expression<int>? jumlahTamuDatang,
    Expression<String>? namaPemesan,
    Expression<String>? hpPemesan,
    Expression<double>? total,
    Expression<double>? komisi,
    Expression<double>? bagianPengelola,
    Expression<String>? status,
    Expression<String>? qrToken,
    Expression<String>? dibuatOleh,
    Expression<String>? atasNama,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (kode != null) 'kode': kode,
      if (homestayId != null) 'homestay_id': homestayId,
      if (agenId != null) 'agen_id': agenId,
      if (tglCheckin != null) 'tgl_checkin': tglCheckin,
      if (tglCheckout != null) 'tgl_checkout': tglCheckout,
      if (jumlahTamuDipesan != null) 'jumlah_tamu_dipesan': jumlahTamuDipesan,
      if (jumlahTamuDatang != null) 'jumlah_tamu_datang': jumlahTamuDatang,
      if (namaPemesan != null) 'nama_pemesan': namaPemesan,
      if (hpPemesan != null) 'hp_pemesan': hpPemesan,
      if (total != null) 'total': total,
      if (komisi != null) 'komisi': komisi,
      if (bagianPengelola != null) 'bagian_pengelola': bagianPengelola,
      if (status != null) 'status': status,
      if (qrToken != null) 'qr_token': qrToken,
      if (dibuatOleh != null) 'dibuat_oleh': dibuatOleh,
      if (atasNama != null) 'atas_nama': atasNama,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReservasiTblCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? kode,
    Value<String>? homestayId,
    Value<String?>? agenId,
    Value<String>? tglCheckin,
    Value<String>? tglCheckout,
    Value<int>? jumlahTamuDipesan,
    Value<int?>? jumlahTamuDatang,
    Value<String>? namaPemesan,
    Value<String?>? hpPemesan,
    Value<double>? total,
    Value<double>? komisi,
    Value<double>? bagianPengelola,
    Value<String>? status,
    Value<String>? qrToken,
    Value<String?>? dibuatOleh,
    Value<String?>? atasNama,
    Value<int>? rowid,
  }) {
    return ReservasiTblCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      kode: kode ?? this.kode,
      homestayId: homestayId ?? this.homestayId,
      agenId: agenId ?? this.agenId,
      tglCheckin: tglCheckin ?? this.tglCheckin,
      tglCheckout: tglCheckout ?? this.tglCheckout,
      jumlahTamuDipesan: jumlahTamuDipesan ?? this.jumlahTamuDipesan,
      jumlahTamuDatang: jumlahTamuDatang ?? this.jumlahTamuDatang,
      namaPemesan: namaPemesan ?? this.namaPemesan,
      hpPemesan: hpPemesan ?? this.hpPemesan,
      total: total ?? this.total,
      komisi: komisi ?? this.komisi,
      bagianPengelola: bagianPengelola ?? this.bagianPengelola,
      status: status ?? this.status,
      qrToken: qrToken ?? this.qrToken,
      dibuatOleh: dibuatOleh ?? this.dibuatOleh,
      atasNama: atasNama ?? this.atasNama,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (kode.present) {
      map['kode'] = Variable<String>(kode.value);
    }
    if (homestayId.present) {
      map['homestay_id'] = Variable<String>(homestayId.value);
    }
    if (agenId.present) {
      map['agen_id'] = Variable<String>(agenId.value);
    }
    if (tglCheckin.present) {
      map['tgl_checkin'] = Variable<String>(tglCheckin.value);
    }
    if (tglCheckout.present) {
      map['tgl_checkout'] = Variable<String>(tglCheckout.value);
    }
    if (jumlahTamuDipesan.present) {
      map['jumlah_tamu_dipesan'] = Variable<int>(jumlahTamuDipesan.value);
    }
    if (jumlahTamuDatang.present) {
      map['jumlah_tamu_datang'] = Variable<int>(jumlahTamuDatang.value);
    }
    if (namaPemesan.present) {
      map['nama_pemesan'] = Variable<String>(namaPemesan.value);
    }
    if (hpPemesan.present) {
      map['hp_pemesan'] = Variable<String>(hpPemesan.value);
    }
    if (total.present) {
      map['total'] = Variable<double>(total.value);
    }
    if (komisi.present) {
      map['komisi'] = Variable<double>(komisi.value);
    }
    if (bagianPengelola.present) {
      map['bagian_pengelola'] = Variable<double>(bagianPengelola.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (qrToken.present) {
      map['qr_token'] = Variable<String>(qrToken.value);
    }
    if (dibuatOleh.present) {
      map['dibuat_oleh'] = Variable<String>(dibuatOleh.value);
    }
    if (atasNama.present) {
      map['atas_nama'] = Variable<String>(atasNama.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReservasiTblCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('kode: $kode, ')
          ..write('homestayId: $homestayId, ')
          ..write('agenId: $agenId, ')
          ..write('tglCheckin: $tglCheckin, ')
          ..write('tglCheckout: $tglCheckout, ')
          ..write('jumlahTamuDipesan: $jumlahTamuDipesan, ')
          ..write('jumlahTamuDatang: $jumlahTamuDatang, ')
          ..write('namaPemesan: $namaPemesan, ')
          ..write('hpPemesan: $hpPemesan, ')
          ..write('total: $total, ')
          ..write('komisi: $komisi, ')
          ..write('bagianPengelola: $bagianPengelola, ')
          ..write('status: $status, ')
          ..write('qrToken: $qrToken, ')
          ..write('dibuatOleh: $dibuatOleh, ')
          ..write('atasNama: $atasNama, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PembayaranTblTable extends PembayaranTbl
    with TableInfo<$PembayaranTblTable, Pembayaran> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PembayaranTblTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reservasiIdMeta = const VerificationMeta(
    'reservasiId',
  );
  @override
  late final GeneratedColumn<String> reservasiId = GeneratedColumn<String>(
    'reservasi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<double> jumlah = GeneratedColumn<double>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('diajukan'),
  );
  static const VerificationMeta _diajukanAtMeta = const VerificationMeta(
    'diajukanAt',
  );
  @override
  late final GeneratedColumn<DateTime> diajukanAt = GeneratedColumn<DateTime>(
    'diajukan_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _disetujuiAtMeta = const VerificationMeta(
    'disetujuiAt',
  );
  @override
  late final GeneratedColumn<DateTime> disetujuiAt = GeneratedColumn<DateTime>(
    'disetujui_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dibayarAtMeta = const VerificationMeta(
    'dibayarAt',
  );
  @override
  late final GeneratedColumn<DateTime> dibayarAt = GeneratedColumn<DateTime>(
    'dibayar_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _disetujuiOlehMeta = const VerificationMeta(
    'disetujuiOleh',
  );
  @override
  late final GeneratedColumn<String> disetujuiOleh = GeneratedColumn<String>(
    'disetujui_oleh',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alasanTolakMeta = const VerificationMeta(
    'alasanTolak',
  );
  @override
  late final GeneratedColumn<String> alasanTolak = GeneratedColumn<String>(
    'alasan_tolak',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    reservasiId,
    jumlah,
    status,
    diajukanAt,
    disetujuiAt,
    dibayarAt,
    disetujuiOleh,
    alasanTolak,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pembayaran';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pembayaran> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('reservasi_id')) {
      context.handle(
        _reservasiIdMeta,
        reservasiId.isAcceptableOrUnknown(
          data['reservasi_id']!,
          _reservasiIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reservasiIdMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('diajukan_at')) {
      context.handle(
        _diajukanAtMeta,
        diajukanAt.isAcceptableOrUnknown(data['diajukan_at']!, _diajukanAtMeta),
      );
    }
    if (data.containsKey('disetujui_at')) {
      context.handle(
        _disetujuiAtMeta,
        disetujuiAt.isAcceptableOrUnknown(
          data['disetujui_at']!,
          _disetujuiAtMeta,
        ),
      );
    }
    if (data.containsKey('dibayar_at')) {
      context.handle(
        _dibayarAtMeta,
        dibayarAt.isAcceptableOrUnknown(data['dibayar_at']!, _dibayarAtMeta),
      );
    }
    if (data.containsKey('disetujui_oleh')) {
      context.handle(
        _disetujuiOlehMeta,
        disetujuiOleh.isAcceptableOrUnknown(
          data['disetujui_oleh']!,
          _disetujuiOlehMeta,
        ),
      );
    }
    if (data.containsKey('alasan_tolak')) {
      context.handle(
        _alasanTolakMeta,
        alasanTolak.isAcceptableOrUnknown(
          data['alasan_tolak']!,
          _alasanTolakMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pembayaran map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pembayaran(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      reservasiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reservasi_id'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}jumlah'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      diajukanAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}diajukan_at'],
      ),
      disetujuiAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}disetujui_at'],
      ),
      dibayarAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dibayar_at'],
      ),
      disetujuiOleh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disetujui_oleh'],
      ),
      alasanTolak: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alasan_tolak'],
      ),
    );
  }

  @override
  $PembayaranTblTable createAlias(String alias) {
    return $PembayaranTblTable(attachedDatabase, alias);
  }
}

class Pembayaran extends DataClass implements Insertable<Pembayaran> {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String reservasiId;
  final double jumlah;
  final String status;
  final DateTime? diajukanAt;
  final DateTime? disetujuiAt;
  final DateTime? dibayarAt;
  final String? disetujuiOleh;
  final String? alasanTolak;
  const Pembayaran({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.reservasiId,
    required this.jumlah,
    required this.status,
    this.diajukanAt,
    this.disetujuiAt,
    this.dibayarAt,
    this.disetujuiOleh,
    this.alasanTolak,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['reservasi_id'] = Variable<String>(reservasiId);
    map['jumlah'] = Variable<double>(jumlah);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || diajukanAt != null) {
      map['diajukan_at'] = Variable<DateTime>(diajukanAt);
    }
    if (!nullToAbsent || disetujuiAt != null) {
      map['disetujui_at'] = Variable<DateTime>(disetujuiAt);
    }
    if (!nullToAbsent || dibayarAt != null) {
      map['dibayar_at'] = Variable<DateTime>(dibayarAt);
    }
    if (!nullToAbsent || disetujuiOleh != null) {
      map['disetujui_oleh'] = Variable<String>(disetujuiOleh);
    }
    if (!nullToAbsent || alasanTolak != null) {
      map['alasan_tolak'] = Variable<String>(alasanTolak);
    }
    return map;
  }

  PembayaranTblCompanion toCompanion(bool nullToAbsent) {
    return PembayaranTblCompanion(
      id: Value(id),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      reservasiId: Value(reservasiId),
      jumlah: Value(jumlah),
      status: Value(status),
      diajukanAt: diajukanAt == null && nullToAbsent
          ? const Value.absent()
          : Value(diajukanAt),
      disetujuiAt: disetujuiAt == null && nullToAbsent
          ? const Value.absent()
          : Value(disetujuiAt),
      dibayarAt: dibayarAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dibayarAt),
      disetujuiOleh: disetujuiOleh == null && nullToAbsent
          ? const Value.absent()
          : Value(disetujuiOleh),
      alasanTolak: alasanTolak == null && nullToAbsent
          ? const Value.absent()
          : Value(alasanTolak),
    );
  }

  factory Pembayaran.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pembayaran(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      reservasiId: serializer.fromJson<String>(json['reservasiId']),
      jumlah: serializer.fromJson<double>(json['jumlah']),
      status: serializer.fromJson<String>(json['status']),
      diajukanAt: serializer.fromJson<DateTime?>(json['diajukanAt']),
      disetujuiAt: serializer.fromJson<DateTime?>(json['disetujuiAt']),
      dibayarAt: serializer.fromJson<DateTime?>(json['dibayarAt']),
      disetujuiOleh: serializer.fromJson<String?>(json['disetujuiOleh']),
      alasanTolak: serializer.fromJson<String?>(json['alasanTolak']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'reservasiId': serializer.toJson<String>(reservasiId),
      'jumlah': serializer.toJson<double>(jumlah),
      'status': serializer.toJson<String>(status),
      'diajukanAt': serializer.toJson<DateTime?>(diajukanAt),
      'disetujuiAt': serializer.toJson<DateTime?>(disetujuiAt),
      'dibayarAt': serializer.toJson<DateTime?>(dibayarAt),
      'disetujuiOleh': serializer.toJson<String?>(disetujuiOleh),
      'alasanTolak': serializer.toJson<String?>(alasanTolak),
    };
  }

  Pembayaran copyWith({
    String? id,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? reservasiId,
    double? jumlah,
    String? status,
    Value<DateTime?> diajukanAt = const Value.absent(),
    Value<DateTime?> disetujuiAt = const Value.absent(),
    Value<DateTime?> dibayarAt = const Value.absent(),
    Value<String?> disetujuiOleh = const Value.absent(),
    Value<String?> alasanTolak = const Value.absent(),
  }) => Pembayaran(
    id: id ?? this.id,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    reservasiId: reservasiId ?? this.reservasiId,
    jumlah: jumlah ?? this.jumlah,
    status: status ?? this.status,
    diajukanAt: diajukanAt.present ? diajukanAt.value : this.diajukanAt,
    disetujuiAt: disetujuiAt.present ? disetujuiAt.value : this.disetujuiAt,
    dibayarAt: dibayarAt.present ? dibayarAt.value : this.dibayarAt,
    disetujuiOleh: disetujuiOleh.present
        ? disetujuiOleh.value
        : this.disetujuiOleh,
    alasanTolak: alasanTolak.present ? alasanTolak.value : this.alasanTolak,
  );
  Pembayaran copyWithCompanion(PembayaranTblCompanion data) {
    return Pembayaran(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      reservasiId: data.reservasiId.present
          ? data.reservasiId.value
          : this.reservasiId,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      status: data.status.present ? data.status.value : this.status,
      diajukanAt: data.diajukanAt.present
          ? data.diajukanAt.value
          : this.diajukanAt,
      disetujuiAt: data.disetujuiAt.present
          ? data.disetujuiAt.value
          : this.disetujuiAt,
      dibayarAt: data.dibayarAt.present ? data.dibayarAt.value : this.dibayarAt,
      disetujuiOleh: data.disetujuiOleh.present
          ? data.disetujuiOleh.value
          : this.disetujuiOleh,
      alasanTolak: data.alasanTolak.present
          ? data.alasanTolak.value
          : this.alasanTolak,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pembayaran(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('reservasiId: $reservasiId, ')
          ..write('jumlah: $jumlah, ')
          ..write('status: $status, ')
          ..write('diajukanAt: $diajukanAt, ')
          ..write('disetujuiAt: $disetujuiAt, ')
          ..write('dibayarAt: $dibayarAt, ')
          ..write('disetujuiOleh: $disetujuiOleh, ')
          ..write('alasanTolak: $alasanTolak')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    reservasiId,
    jumlah,
    status,
    diajukanAt,
    disetujuiAt,
    dibayarAt,
    disetujuiOleh,
    alasanTolak,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pembayaran &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.reservasiId == this.reservasiId &&
          other.jumlah == this.jumlah &&
          other.status == this.status &&
          other.diajukanAt == this.diajukanAt &&
          other.disetujuiAt == this.disetujuiAt &&
          other.dibayarAt == this.dibayarAt &&
          other.disetujuiOleh == this.disetujuiOleh &&
          other.alasanTolak == this.alasanTolak);
}

class PembayaranTblCompanion extends UpdateCompanion<Pembayaran> {
  final Value<String> id;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> reservasiId;
  final Value<double> jumlah;
  final Value<String> status;
  final Value<DateTime?> diajukanAt;
  final Value<DateTime?> disetujuiAt;
  final Value<DateTime?> dibayarAt;
  final Value<String?> disetujuiOleh;
  final Value<String?> alasanTolak;
  final Value<int> rowid;
  const PembayaranTblCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.reservasiId = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.status = const Value.absent(),
    this.diajukanAt = const Value.absent(),
    this.disetujuiAt = const Value.absent(),
    this.dibayarAt = const Value.absent(),
    this.disetujuiOleh = const Value.absent(),
    this.alasanTolak = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PembayaranTblCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String reservasiId,
    this.jumlah = const Value.absent(),
    this.status = const Value.absent(),
    this.diajukanAt = const Value.absent(),
    this.disetujuiAt = const Value.absent(),
    this.dibayarAt = const Value.absent(),
    this.disetujuiOleh = const Value.absent(),
    this.alasanTolak = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       reservasiId = Value(reservasiId);
  static Insertable<Pembayaran> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? reservasiId,
    Expression<double>? jumlah,
    Expression<String>? status,
    Expression<DateTime>? diajukanAt,
    Expression<DateTime>? disetujuiAt,
    Expression<DateTime>? dibayarAt,
    Expression<String>? disetujuiOleh,
    Expression<String>? alasanTolak,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (reservasiId != null) 'reservasi_id': reservasiId,
      if (jumlah != null) 'jumlah': jumlah,
      if (status != null) 'status': status,
      if (diajukanAt != null) 'diajukan_at': diajukanAt,
      if (disetujuiAt != null) 'disetujui_at': disetujuiAt,
      if (dibayarAt != null) 'dibayar_at': dibayarAt,
      if (disetujuiOleh != null) 'disetujui_oleh': disetujuiOleh,
      if (alasanTolak != null) 'alasan_tolak': alasanTolak,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PembayaranTblCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? reservasiId,
    Value<double>? jumlah,
    Value<String>? status,
    Value<DateTime?>? diajukanAt,
    Value<DateTime?>? disetujuiAt,
    Value<DateTime?>? dibayarAt,
    Value<String?>? disetujuiOleh,
    Value<String?>? alasanTolak,
    Value<int>? rowid,
  }) {
    return PembayaranTblCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reservasiId: reservasiId ?? this.reservasiId,
      jumlah: jumlah ?? this.jumlah,
      status: status ?? this.status,
      diajukanAt: diajukanAt ?? this.diajukanAt,
      disetujuiAt: disetujuiAt ?? this.disetujuiAt,
      dibayarAt: dibayarAt ?? this.dibayarAt,
      disetujuiOleh: disetujuiOleh ?? this.disetujuiOleh,
      alasanTolak: alasanTolak ?? this.alasanTolak,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (reservasiId.present) {
      map['reservasi_id'] = Variable<String>(reservasiId.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<double>(jumlah.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (diajukanAt.present) {
      map['diajukan_at'] = Variable<DateTime>(diajukanAt.value);
    }
    if (disetujuiAt.present) {
      map['disetujui_at'] = Variable<DateTime>(disetujuiAt.value);
    }
    if (dibayarAt.present) {
      map['dibayar_at'] = Variable<DateTime>(dibayarAt.value);
    }
    if (disetujuiOleh.present) {
      map['disetujui_oleh'] = Variable<String>(disetujuiOleh.value);
    }
    if (alasanTolak.present) {
      map['alasan_tolak'] = Variable<String>(alasanTolak.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PembayaranTblCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('reservasiId: $reservasiId, ')
          ..write('jumlah: $jumlah, ')
          ..write('status: $status, ')
          ..write('diajukanAt: $diajukanAt, ')
          ..write('disetujuiAt: $disetujuiAt, ')
          ..write('dibayarAt: $dibayarAt, ')
          ..write('disetujuiOleh: $disetujuiOleh, ')
          ..write('alasanTolak: $alasanTolak, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InspeksiTblTable extends InspeksiTbl
    with TableInfo<$InspeksiTblTable, Inspeksi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InspeksiTblTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _homestayIdMeta = const VerificationMeta(
    'homestayId',
  );
  @override
  late final GeneratedColumn<String> homestayId = GeneratedColumn<String>(
    'homestay_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petugasIdMeta = const VerificationMeta(
    'petugasId',
  );
  @override
  late final GeneratedColumn<String> petugasId = GeneratedColumn<String>(
    'petugas_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hasilMeta = const VerificationMeta('hasil');
  @override
  late final GeneratedColumn<String> hasil = GeneratedColumn<String>(
    'hasil',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahTamuSaatInspeksiMeta =
      const VerificationMeta('jumlahTamuSaatInspeksi');
  @override
  late final GeneratedColumn<int> jumlahTamuSaatInspeksi = GeneratedColumn<int>(
    'jumlah_tamu_saat_inspeksi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fotoPathMeta = const VerificationMeta(
    'fotoPath',
  );
  @override
  late final GeneratedColumn<String> fotoPath = GeneratedColumn<String>(
    'foto_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    homestayId,
    petugasId,
    tanggal,
    hasil,
    jumlahTamuSaatInspeksi,
    catatan,
    fotoPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inspeksi';
  @override
  VerificationContext validateIntegrity(
    Insertable<Inspeksi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('homestay_id')) {
      context.handle(
        _homestayIdMeta,
        homestayId.isAcceptableOrUnknown(data['homestay_id']!, _homestayIdMeta),
      );
    } else if (isInserting) {
      context.missing(_homestayIdMeta);
    }
    if (data.containsKey('petugas_id')) {
      context.handle(
        _petugasIdMeta,
        petugasId.isAcceptableOrUnknown(data['petugas_id']!, _petugasIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petugasIdMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('hasil')) {
      context.handle(
        _hasilMeta,
        hasil.isAcceptableOrUnknown(data['hasil']!, _hasilMeta),
      );
    } else if (isInserting) {
      context.missing(_hasilMeta);
    }
    if (data.containsKey('jumlah_tamu_saat_inspeksi')) {
      context.handle(
        _jumlahTamuSaatInspeksiMeta,
        jumlahTamuSaatInspeksi.isAcceptableOrUnknown(
          data['jumlah_tamu_saat_inspeksi']!,
          _jumlahTamuSaatInspeksiMeta,
        ),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('foto_path')) {
      context.handle(
        _fotoPathMeta,
        fotoPath.isAcceptableOrUnknown(data['foto_path']!, _fotoPathMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Inspeksi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Inspeksi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      homestayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}homestay_id'],
      )!,
      petugasId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}petugas_id'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal'],
      )!,
      hasil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hasil'],
      )!,
      jumlahTamuSaatInspeksi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah_tamu_saat_inspeksi'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
      fotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto_path'],
      ),
    );
  }

  @override
  $InspeksiTblTable createAlias(String alias) {
    return $InspeksiTblTable(attachedDatabase, alias);
  }
}

class Inspeksi extends DataClass implements Insertable<Inspeksi> {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String homestayId;
  final String petugasId;
  final String tanggal;
  final String hasil;
  final int? jumlahTamuSaatInspeksi;
  final String? catatan;
  final String? fotoPath;
  const Inspeksi({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.homestayId,
    required this.petugasId,
    required this.tanggal,
    required this.hasil,
    this.jumlahTamuSaatInspeksi,
    this.catatan,
    this.fotoPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['homestay_id'] = Variable<String>(homestayId);
    map['petugas_id'] = Variable<String>(petugasId);
    map['tanggal'] = Variable<String>(tanggal);
    map['hasil'] = Variable<String>(hasil);
    if (!nullToAbsent || jumlahTamuSaatInspeksi != null) {
      map['jumlah_tamu_saat_inspeksi'] = Variable<int>(jumlahTamuSaatInspeksi);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    if (!nullToAbsent || fotoPath != null) {
      map['foto_path'] = Variable<String>(fotoPath);
    }
    return map;
  }

  InspeksiTblCompanion toCompanion(bool nullToAbsent) {
    return InspeksiTblCompanion(
      id: Value(id),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      homestayId: Value(homestayId),
      petugasId: Value(petugasId),
      tanggal: Value(tanggal),
      hasil: Value(hasil),
      jumlahTamuSaatInspeksi: jumlahTamuSaatInspeksi == null && nullToAbsent
          ? const Value.absent()
          : Value(jumlahTamuSaatInspeksi),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
      fotoPath: fotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoPath),
    );
  }

  factory Inspeksi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Inspeksi(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      homestayId: serializer.fromJson<String>(json['homestayId']),
      petugasId: serializer.fromJson<String>(json['petugasId']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      hasil: serializer.fromJson<String>(json['hasil']),
      jumlahTamuSaatInspeksi: serializer.fromJson<int?>(
        json['jumlahTamuSaatInspeksi'],
      ),
      catatan: serializer.fromJson<String?>(json['catatan']),
      fotoPath: serializer.fromJson<String?>(json['fotoPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'homestayId': serializer.toJson<String>(homestayId),
      'petugasId': serializer.toJson<String>(petugasId),
      'tanggal': serializer.toJson<String>(tanggal),
      'hasil': serializer.toJson<String>(hasil),
      'jumlahTamuSaatInspeksi': serializer.toJson<int?>(jumlahTamuSaatInspeksi),
      'catatan': serializer.toJson<String?>(catatan),
      'fotoPath': serializer.toJson<String?>(fotoPath),
    };
  }

  Inspeksi copyWith({
    String? id,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? homestayId,
    String? petugasId,
    String? tanggal,
    String? hasil,
    Value<int?> jumlahTamuSaatInspeksi = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
    Value<String?> fotoPath = const Value.absent(),
  }) => Inspeksi(
    id: id ?? this.id,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    homestayId: homestayId ?? this.homestayId,
    petugasId: petugasId ?? this.petugasId,
    tanggal: tanggal ?? this.tanggal,
    hasil: hasil ?? this.hasil,
    jumlahTamuSaatInspeksi: jumlahTamuSaatInspeksi.present
        ? jumlahTamuSaatInspeksi.value
        : this.jumlahTamuSaatInspeksi,
    catatan: catatan.present ? catatan.value : this.catatan,
    fotoPath: fotoPath.present ? fotoPath.value : this.fotoPath,
  );
  Inspeksi copyWithCompanion(InspeksiTblCompanion data) {
    return Inspeksi(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      homestayId: data.homestayId.present
          ? data.homestayId.value
          : this.homestayId,
      petugasId: data.petugasId.present ? data.petugasId.value : this.petugasId,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      hasil: data.hasil.present ? data.hasil.value : this.hasil,
      jumlahTamuSaatInspeksi: data.jumlahTamuSaatInspeksi.present
          ? data.jumlahTamuSaatInspeksi.value
          : this.jumlahTamuSaatInspeksi,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      fotoPath: data.fotoPath.present ? data.fotoPath.value : this.fotoPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Inspeksi(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('homestayId: $homestayId, ')
          ..write('petugasId: $petugasId, ')
          ..write('tanggal: $tanggal, ')
          ..write('hasil: $hasil, ')
          ..write('jumlahTamuSaatInspeksi: $jumlahTamuSaatInspeksi, ')
          ..write('catatan: $catatan, ')
          ..write('fotoPath: $fotoPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    homestayId,
    petugasId,
    tanggal,
    hasil,
    jumlahTamuSaatInspeksi,
    catatan,
    fotoPath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Inspeksi &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.homestayId == this.homestayId &&
          other.petugasId == this.petugasId &&
          other.tanggal == this.tanggal &&
          other.hasil == this.hasil &&
          other.jumlahTamuSaatInspeksi == this.jumlahTamuSaatInspeksi &&
          other.catatan == this.catatan &&
          other.fotoPath == this.fotoPath);
}

class InspeksiTblCompanion extends UpdateCompanion<Inspeksi> {
  final Value<String> id;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> homestayId;
  final Value<String> petugasId;
  final Value<String> tanggal;
  final Value<String> hasil;
  final Value<int?> jumlahTamuSaatInspeksi;
  final Value<String?> catatan;
  final Value<String?> fotoPath;
  final Value<int> rowid;
  const InspeksiTblCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.homestayId = const Value.absent(),
    this.petugasId = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.hasil = const Value.absent(),
    this.jumlahTamuSaatInspeksi = const Value.absent(),
    this.catatan = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InspeksiTblCompanion.insert({
    required String id,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String homestayId,
    required String petugasId,
    required String tanggal,
    required String hasil,
    this.jumlahTamuSaatInspeksi = const Value.absent(),
    this.catatan = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       homestayId = Value(homestayId),
       petugasId = Value(petugasId),
       tanggal = Value(tanggal),
       hasil = Value(hasil);
  static Insertable<Inspeksi> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? homestayId,
    Expression<String>? petugasId,
    Expression<String>? tanggal,
    Expression<String>? hasil,
    Expression<int>? jumlahTamuSaatInspeksi,
    Expression<String>? catatan,
    Expression<String>? fotoPath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (homestayId != null) 'homestay_id': homestayId,
      if (petugasId != null) 'petugas_id': petugasId,
      if (tanggal != null) 'tanggal': tanggal,
      if (hasil != null) 'hasil': hasil,
      if (jumlahTamuSaatInspeksi != null)
        'jumlah_tamu_saat_inspeksi': jumlahTamuSaatInspeksi,
      if (catatan != null) 'catatan': catatan,
      if (fotoPath != null) 'foto_path': fotoPath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InspeksiTblCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? homestayId,
    Value<String>? petugasId,
    Value<String>? tanggal,
    Value<String>? hasil,
    Value<int?>? jumlahTamuSaatInspeksi,
    Value<String?>? catatan,
    Value<String?>? fotoPath,
    Value<int>? rowid,
  }) {
    return InspeksiTblCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      homestayId: homestayId ?? this.homestayId,
      petugasId: petugasId ?? this.petugasId,
      tanggal: tanggal ?? this.tanggal,
      hasil: hasil ?? this.hasil,
      jumlahTamuSaatInspeksi:
          jumlahTamuSaatInspeksi ?? this.jumlahTamuSaatInspeksi,
      catatan: catatan ?? this.catatan,
      fotoPath: fotoPath ?? this.fotoPath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (homestayId.present) {
      map['homestay_id'] = Variable<String>(homestayId.value);
    }
    if (petugasId.present) {
      map['petugas_id'] = Variable<String>(petugasId.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<String>(tanggal.value);
    }
    if (hasil.present) {
      map['hasil'] = Variable<String>(hasil.value);
    }
    if (jumlahTamuSaatInspeksi.present) {
      map['jumlah_tamu_saat_inspeksi'] = Variable<int>(
        jumlahTamuSaatInspeksi.value,
      );
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (fotoPath.present) {
      map['foto_path'] = Variable<String>(fotoPath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InspeksiTblCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('homestayId: $homestayId, ')
          ..write('petugasId: $petugasId, ')
          ..write('tanggal: $tanggal, ')
          ..write('hasil: $hasil, ')
          ..write('jumlahTamuSaatInspeksi: $jumlahTamuSaatInspeksi, ')
          ..write('catatan: $catatan, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTblTable extends OutboxTbl
    with TableInfo<$OutboxTblTable, OutboxItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTblTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _tabelMeta = const VerificationMeta('tabel');
  @override
  late final GeneratedColumn<String> tabel = GeneratedColumn<String>(
    'tabel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operasiMeta = const VerificationMeta(
    'operasi',
  );
  @override
  late final GeneratedColumn<String> operasi = GeneratedColumn<String>(
    'operasi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('menunggu'),
  );
  static const VerificationMeta _pesanErrorMeta = const VerificationMeta(
    'pesanError',
  );
  @override
  late final GeneratedColumn<String> pesanError = GeneratedColumn<String>(
    'pesan_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tabel,
    operasi,
    recordId,
    payload,
    createdAt,
    status,
    pesanError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tabel')) {
      context.handle(
        _tabelMeta,
        tabel.isAcceptableOrUnknown(data['tabel']!, _tabelMeta),
      );
    } else if (isInserting) {
      context.missing(_tabelMeta);
    }
    if (data.containsKey('operasi')) {
      context.handle(
        _operasiMeta,
        operasi.isAcceptableOrUnknown(data['operasi']!, _operasiMeta),
      );
    } else if (isInserting) {
      context.missing(_operasiMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('pesan_error')) {
      context.handle(
        _pesanErrorMeta,
        pesanError.isAcceptableOrUnknown(data['pesan_error']!, _pesanErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabel'],
      )!,
      operasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operasi'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      pesanError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pesan_error'],
      ),
    );
  }

  @override
  $OutboxTblTable createAlias(String alias) {
    return $OutboxTblTable(attachedDatabase, alias);
  }
}

class OutboxItem extends DataClass implements Insertable<OutboxItem> {
  final int id;
  final String tabel;

  /// 'insert' | 'update' | 'delete' | 'upload'
  final String operasi;
  final String recordId;

  /// JSON snake_case persis seperti dikirim ke Supabase.
  final String payload;
  final DateTime createdAt;

  /// 'menunggu' | 'gagal'
  final String status;
  final String? pesanError;
  const OutboxItem({
    required this.id,
    required this.tabel,
    required this.operasi,
    required this.recordId,
    required this.payload,
    required this.createdAt,
    required this.status,
    this.pesanError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tabel'] = Variable<String>(tabel);
    map['operasi'] = Variable<String>(operasi);
    map['record_id'] = Variable<String>(recordId);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || pesanError != null) {
      map['pesan_error'] = Variable<String>(pesanError);
    }
    return map;
  }

  OutboxTblCompanion toCompanion(bool nullToAbsent) {
    return OutboxTblCompanion(
      id: Value(id),
      tabel: Value(tabel),
      operasi: Value(operasi),
      recordId: Value(recordId),
      payload: Value(payload),
      createdAt: Value(createdAt),
      status: Value(status),
      pesanError: pesanError == null && nullToAbsent
          ? const Value.absent()
          : Value(pesanError),
    );
  }

  factory OutboxItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxItem(
      id: serializer.fromJson<int>(json['id']),
      tabel: serializer.fromJson<String>(json['tabel']),
      operasi: serializer.fromJson<String>(json['operasi']),
      recordId: serializer.fromJson<String>(json['recordId']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      status: serializer.fromJson<String>(json['status']),
      pesanError: serializer.fromJson<String?>(json['pesanError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tabel': serializer.toJson<String>(tabel),
      'operasi': serializer.toJson<String>(operasi),
      'recordId': serializer.toJson<String>(recordId),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'status': serializer.toJson<String>(status),
      'pesanError': serializer.toJson<String?>(pesanError),
    };
  }

  OutboxItem copyWith({
    int? id,
    String? tabel,
    String? operasi,
    String? recordId,
    String? payload,
    DateTime? createdAt,
    String? status,
    Value<String?> pesanError = const Value.absent(),
  }) => OutboxItem(
    id: id ?? this.id,
    tabel: tabel ?? this.tabel,
    operasi: operasi ?? this.operasi,
    recordId: recordId ?? this.recordId,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
    pesanError: pesanError.present ? pesanError.value : this.pesanError,
  );
  OutboxItem copyWithCompanion(OutboxTblCompanion data) {
    return OutboxItem(
      id: data.id.present ? data.id.value : this.id,
      tabel: data.tabel.present ? data.tabel.value : this.tabel,
      operasi: data.operasi.present ? data.operasi.value : this.operasi,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
      pesanError: data.pesanError.present
          ? data.pesanError.value
          : this.pesanError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxItem(')
          ..write('id: $id, ')
          ..write('tabel: $tabel, ')
          ..write('operasi: $operasi, ')
          ..write('recordId: $recordId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('pesanError: $pesanError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tabel,
    operasi,
    recordId,
    payload,
    createdAt,
    status,
    pesanError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxItem &&
          other.id == this.id &&
          other.tabel == this.tabel &&
          other.operasi == this.operasi &&
          other.recordId == this.recordId &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.status == this.status &&
          other.pesanError == this.pesanError);
}

class OutboxTblCompanion extends UpdateCompanion<OutboxItem> {
  final Value<int> id;
  final Value<String> tabel;
  final Value<String> operasi;
  final Value<String> recordId;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<String> status;
  final Value<String?> pesanError;
  const OutboxTblCompanion({
    this.id = const Value.absent(),
    this.tabel = const Value.absent(),
    this.operasi = const Value.absent(),
    this.recordId = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.pesanError = const Value.absent(),
  });
  OutboxTblCompanion.insert({
    this.id = const Value.absent(),
    required String tabel,
    required String operasi,
    required String recordId,
    required String payload,
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.pesanError = const Value.absent(),
  }) : tabel = Value(tabel),
       operasi = Value(operasi),
       recordId = Value(recordId),
       payload = Value(payload);
  static Insertable<OutboxItem> custom({
    Expression<int>? id,
    Expression<String>? tabel,
    Expression<String>? operasi,
    Expression<String>? recordId,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<String>? status,
    Expression<String>? pesanError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tabel != null) 'tabel': tabel,
      if (operasi != null) 'operasi': operasi,
      if (recordId != null) 'record_id': recordId,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
      if (pesanError != null) 'pesan_error': pesanError,
    });
  }

  OutboxTblCompanion copyWith({
    Value<int>? id,
    Value<String>? tabel,
    Value<String>? operasi,
    Value<String>? recordId,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<String>? status,
    Value<String?>? pesanError,
  }) {
    return OutboxTblCompanion(
      id: id ?? this.id,
      tabel: tabel ?? this.tabel,
      operasi: operasi ?? this.operasi,
      recordId: recordId ?? this.recordId,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      pesanError: pesanError ?? this.pesanError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tabel.present) {
      map['tabel'] = Variable<String>(tabel.value);
    }
    if (operasi.present) {
      map['operasi'] = Variable<String>(operasi.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (pesanError.present) {
      map['pesan_error'] = Variable<String>(pesanError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxTblCompanion(')
          ..write('id: $id, ')
          ..write('tabel: $tabel, ')
          ..write('operasi: $operasi, ')
          ..write('recordId: $recordId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('pesanError: $pesanError')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTblTable extends SyncStateTbl
    with TableInfo<$SyncStateTblTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTblTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tabelMeta = const VerificationMeta('tabel');
  @override
  late final GeneratedColumn<String> tabel = GeneratedColumn<String>(
    'tabel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<String> lastSyncedAt = GeneratedColumn<String>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [tabel, lastSyncedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tabel')) {
      context.handle(
        _tabelMeta,
        tabel.isAcceptableOrUnknown(data['tabel']!, _tabelMeta),
      );
    } else if (isInserting) {
      context.missing(_tabelMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tabel};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      tabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabel'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_synced_at'],
      ),
    );
  }

  @override
  $SyncStateTblTable createAlias(String alias) {
    return $SyncStateTblTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final String tabel;
  final String? lastSyncedAt;
  const SyncStateRow({required this.tabel, this.lastSyncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tabel'] = Variable<String>(tabel);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt);
    }
    return map;
  }

  SyncStateTblCompanion toCompanion(bool nullToAbsent) {
    return SyncStateTblCompanion(
      tabel: Value(tabel),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
    );
  }

  factory SyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      tabel: serializer.fromJson<String>(json['tabel']),
      lastSyncedAt: serializer.fromJson<String?>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tabel': serializer.toJson<String>(tabel),
      'lastSyncedAt': serializer.toJson<String?>(lastSyncedAt),
    };
  }

  SyncStateRow copyWith({
    String? tabel,
    Value<String?> lastSyncedAt = const Value.absent(),
  }) => SyncStateRow(
    tabel: tabel ?? this.tabel,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
  );
  SyncStateRow copyWithCompanion(SyncStateTblCompanion data) {
    return SyncStateRow(
      tabel: data.tabel.present ? data.tabel.value : this.tabel,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('tabel: $tabel, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tabel, lastSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.tabel == this.tabel &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class SyncStateTblCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<String> tabel;
  final Value<String?> lastSyncedAt;
  final Value<int> rowid;
  const SyncStateTblCompanion({
    this.tabel = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateTblCompanion.insert({
    required String tabel,
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tabel = Value(tabel);
  static Insertable<SyncStateRow> custom({
    Expression<String>? tabel,
    Expression<String>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tabel != null) 'tabel': tabel,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateTblCompanion copyWith({
    Value<String>? tabel,
    Value<String?>? lastSyncedAt,
    Value<int>? rowid,
  }) {
    return SyncStateTblCompanion(
      tabel: tabel ?? this.tabel,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tabel.present) {
      map['tabel'] = Variable<String>(tabel.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateTblCompanion(')
          ..write('tabel: $tabel, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OkupansiTblTable extends OkupansiTbl
    with TableInfo<$OkupansiTblTable, Okupansi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OkupansiTblTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _homestayIdMeta = const VerificationMeta(
    'homestayId',
  );
  @override
  late final GeneratedColumn<String> homestayId = GeneratedColumn<String>(
    'homestay_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tglCheckinMeta = const VerificationMeta(
    'tglCheckin',
  );
  @override
  late final GeneratedColumn<String> tglCheckin = GeneratedColumn<String>(
    'tgl_checkin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tglCheckoutMeta = const VerificationMeta(
    'tglCheckout',
  );
  @override
  late final GeneratedColumn<String> tglCheckout = GeneratedColumn<String>(
    'tgl_checkout',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahTamuDipesanMeta = const VerificationMeta(
    'jumlahTamuDipesan',
  );
  @override
  late final GeneratedColumn<int> jumlahTamuDipesan = GeneratedColumn<int>(
    'jumlah_tamu_dipesan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    homestayId,
    tglCheckin,
    tglCheckout,
    jumlahTamuDipesan,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'okupansi';
  @override
  VerificationContext validateIntegrity(
    Insertable<Okupansi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('homestay_id')) {
      context.handle(
        _homestayIdMeta,
        homestayId.isAcceptableOrUnknown(data['homestay_id']!, _homestayIdMeta),
      );
    } else if (isInserting) {
      context.missing(_homestayIdMeta);
    }
    if (data.containsKey('tgl_checkin')) {
      context.handle(
        _tglCheckinMeta,
        tglCheckin.isAcceptableOrUnknown(data['tgl_checkin']!, _tglCheckinMeta),
      );
    } else if (isInserting) {
      context.missing(_tglCheckinMeta);
    }
    if (data.containsKey('tgl_checkout')) {
      context.handle(
        _tglCheckoutMeta,
        tglCheckout.isAcceptableOrUnknown(
          data['tgl_checkout']!,
          _tglCheckoutMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tglCheckoutMeta);
    }
    if (data.containsKey('jumlah_tamu_dipesan')) {
      context.handle(
        _jumlahTamuDipesanMeta,
        jumlahTamuDipesan.isAcceptableOrUnknown(
          data['jumlah_tamu_dipesan']!,
          _jumlahTamuDipesanMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_jumlahTamuDipesanMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Okupansi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Okupansi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      homestayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}homestay_id'],
      )!,
      tglCheckin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tgl_checkin'],
      )!,
      tglCheckout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tgl_checkout'],
      )!,
      jumlahTamuDipesan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah_tamu_dipesan'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $OkupansiTblTable createAlias(String alias) {
    return $OkupansiTblTable(attachedDatabase, alias);
  }
}

class Okupansi extends DataClass implements Insertable<Okupansi> {
  final String id;
  final String homestayId;
  final String tglCheckin;
  final String tglCheckout;
  final int jumlahTamuDipesan;
  final String status;
  const Okupansi({
    required this.id,
    required this.homestayId,
    required this.tglCheckin,
    required this.tglCheckout,
    required this.jumlahTamuDipesan,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['homestay_id'] = Variable<String>(homestayId);
    map['tgl_checkin'] = Variable<String>(tglCheckin);
    map['tgl_checkout'] = Variable<String>(tglCheckout);
    map['jumlah_tamu_dipesan'] = Variable<int>(jumlahTamuDipesan);
    map['status'] = Variable<String>(status);
    return map;
  }

  OkupansiTblCompanion toCompanion(bool nullToAbsent) {
    return OkupansiTblCompanion(
      id: Value(id),
      homestayId: Value(homestayId),
      tglCheckin: Value(tglCheckin),
      tglCheckout: Value(tglCheckout),
      jumlahTamuDipesan: Value(jumlahTamuDipesan),
      status: Value(status),
    );
  }

  factory Okupansi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Okupansi(
      id: serializer.fromJson<String>(json['id']),
      homestayId: serializer.fromJson<String>(json['homestayId']),
      tglCheckin: serializer.fromJson<String>(json['tglCheckin']),
      tglCheckout: serializer.fromJson<String>(json['tglCheckout']),
      jumlahTamuDipesan: serializer.fromJson<int>(json['jumlahTamuDipesan']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'homestayId': serializer.toJson<String>(homestayId),
      'tglCheckin': serializer.toJson<String>(tglCheckin),
      'tglCheckout': serializer.toJson<String>(tglCheckout),
      'jumlahTamuDipesan': serializer.toJson<int>(jumlahTamuDipesan),
      'status': serializer.toJson<String>(status),
    };
  }

  Okupansi copyWith({
    String? id,
    String? homestayId,
    String? tglCheckin,
    String? tglCheckout,
    int? jumlahTamuDipesan,
    String? status,
  }) => Okupansi(
    id: id ?? this.id,
    homestayId: homestayId ?? this.homestayId,
    tglCheckin: tglCheckin ?? this.tglCheckin,
    tglCheckout: tglCheckout ?? this.tglCheckout,
    jumlahTamuDipesan: jumlahTamuDipesan ?? this.jumlahTamuDipesan,
    status: status ?? this.status,
  );
  Okupansi copyWithCompanion(OkupansiTblCompanion data) {
    return Okupansi(
      id: data.id.present ? data.id.value : this.id,
      homestayId: data.homestayId.present
          ? data.homestayId.value
          : this.homestayId,
      tglCheckin: data.tglCheckin.present
          ? data.tglCheckin.value
          : this.tglCheckin,
      tglCheckout: data.tglCheckout.present
          ? data.tglCheckout.value
          : this.tglCheckout,
      jumlahTamuDipesan: data.jumlahTamuDipesan.present
          ? data.jumlahTamuDipesan.value
          : this.jumlahTamuDipesan,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Okupansi(')
          ..write('id: $id, ')
          ..write('homestayId: $homestayId, ')
          ..write('tglCheckin: $tglCheckin, ')
          ..write('tglCheckout: $tglCheckout, ')
          ..write('jumlahTamuDipesan: $jumlahTamuDipesan, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    homestayId,
    tglCheckin,
    tglCheckout,
    jumlahTamuDipesan,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Okupansi &&
          other.id == this.id &&
          other.homestayId == this.homestayId &&
          other.tglCheckin == this.tglCheckin &&
          other.tglCheckout == this.tglCheckout &&
          other.jumlahTamuDipesan == this.jumlahTamuDipesan &&
          other.status == this.status);
}

class OkupansiTblCompanion extends UpdateCompanion<Okupansi> {
  final Value<String> id;
  final Value<String> homestayId;
  final Value<String> tglCheckin;
  final Value<String> tglCheckout;
  final Value<int> jumlahTamuDipesan;
  final Value<String> status;
  final Value<int> rowid;
  const OkupansiTblCompanion({
    this.id = const Value.absent(),
    this.homestayId = const Value.absent(),
    this.tglCheckin = const Value.absent(),
    this.tglCheckout = const Value.absent(),
    this.jumlahTamuDipesan = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OkupansiTblCompanion.insert({
    required String id,
    required String homestayId,
    required String tglCheckin,
    required String tglCheckout,
    required int jumlahTamuDipesan,
    required String status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       homestayId = Value(homestayId),
       tglCheckin = Value(tglCheckin),
       tglCheckout = Value(tglCheckout),
       jumlahTamuDipesan = Value(jumlahTamuDipesan),
       status = Value(status);
  static Insertable<Okupansi> custom({
    Expression<String>? id,
    Expression<String>? homestayId,
    Expression<String>? tglCheckin,
    Expression<String>? tglCheckout,
    Expression<int>? jumlahTamuDipesan,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (homestayId != null) 'homestay_id': homestayId,
      if (tglCheckin != null) 'tgl_checkin': tglCheckin,
      if (tglCheckout != null) 'tgl_checkout': tglCheckout,
      if (jumlahTamuDipesan != null) 'jumlah_tamu_dipesan': jumlahTamuDipesan,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OkupansiTblCompanion copyWith({
    Value<String>? id,
    Value<String>? homestayId,
    Value<String>? tglCheckin,
    Value<String>? tglCheckout,
    Value<int>? jumlahTamuDipesan,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return OkupansiTblCompanion(
      id: id ?? this.id,
      homestayId: homestayId ?? this.homestayId,
      tglCheckin: tglCheckin ?? this.tglCheckin,
      tglCheckout: tglCheckout ?? this.tglCheckout,
      jumlahTamuDipesan: jumlahTamuDipesan ?? this.jumlahTamuDipesan,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (homestayId.present) {
      map['homestay_id'] = Variable<String>(homestayId.value);
    }
    if (tglCheckin.present) {
      map['tgl_checkin'] = Variable<String>(tglCheckin.value);
    }
    if (tglCheckout.present) {
      map['tgl_checkout'] = Variable<String>(tglCheckout.value);
    }
    if (jumlahTamuDipesan.present) {
      map['jumlah_tamu_dipesan'] = Variable<int>(jumlahTamuDipesan.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OkupansiTblCompanion(')
          ..write('id: $id, ')
          ..write('homestayId: $homestayId, ')
          ..write('tglCheckin: $tglCheckin, ')
          ..write('tglCheckout: $tglCheckout, ')
          ..write('jumlahTamuDipesan: $jumlahTamuDipesan, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTblTable profilesTbl = $ProfilesTblTable(this);
  late final $PendampingAssignmentTblTable pendampingAssignmentTbl =
      $PendampingAssignmentTblTable(this);
  late final $HomestaysTblTable homestaysTbl = $HomestaysTblTable(this);
  late final $MusimTblTable musimTbl = $MusimTblTable(this);
  late final $PengaturanTblTable pengaturanTbl = $PengaturanTblTable(this);
  late final $ReservasiTblTable reservasiTbl = $ReservasiTblTable(this);
  late final $PembayaranTblTable pembayaranTbl = $PembayaranTblTable(this);
  late final $InspeksiTblTable inspeksiTbl = $InspeksiTblTable(this);
  late final $OutboxTblTable outboxTbl = $OutboxTblTable(this);
  late final $SyncStateTblTable syncStateTbl = $SyncStateTblTable(this);
  late final $OkupansiTblTable okupansiTbl = $OkupansiTblTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profilesTbl,
    pendampingAssignmentTbl,
    homestaysTbl,
    musimTbl,
    pengaturanTbl,
    reservasiTbl,
    pembayaranTbl,
    inspeksiTbl,
    outboxTbl,
    syncStateTbl,
    okupansiTbl,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ProfilesTblTableCreateCompanionBuilder =
    ProfilesTblCompanion Function({
      required String id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      required String nama,
      Value<String?> noHp,
      required String peran,
      Value<String?> kecamatan,
      Value<bool> aktif,
      Value<bool> tampilDirektori,
      Value<int> rowid,
    });
typedef $$ProfilesTblTableUpdateCompanionBuilder =
    ProfilesTblCompanion Function({
      Value<String> id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> nama,
      Value<String?> noHp,
      Value<String> peran,
      Value<String?> kecamatan,
      Value<bool> aktif,
      Value<bool> tampilDirektori,
      Value<int> rowid,
    });

class $$ProfilesTblTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTblTable> {
  $$ProfilesTblTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noHp => $composableBuilder(
    column: $table.noHp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peran => $composableBuilder(
    column: $table.peran,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kecamatan => $composableBuilder(
    column: $table.kecamatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aktif => $composableBuilder(
    column: $table.aktif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tampilDirektori => $composableBuilder(
    column: $table.tampilDirektori,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTblTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTblTable> {
  $$ProfilesTblTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noHp => $composableBuilder(
    column: $table.noHp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peran => $composableBuilder(
    column: $table.peran,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kecamatan => $composableBuilder(
    column: $table.kecamatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aktif => $composableBuilder(
    column: $table.aktif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tampilDirektori => $composableBuilder(
    column: $table.tampilDirektori,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTblTable> {
  $$ProfilesTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get noHp =>
      $composableBuilder(column: $table.noHp, builder: (column) => column);

  GeneratedColumn<String> get peran =>
      $composableBuilder(column: $table.peran, builder: (column) => column);

  GeneratedColumn<String> get kecamatan =>
      $composableBuilder(column: $table.kecamatan, builder: (column) => column);

  GeneratedColumn<bool> get aktif =>
      $composableBuilder(column: $table.aktif, builder: (column) => column);

  GeneratedColumn<bool> get tampilDirektori => $composableBuilder(
    column: $table.tampilDirektori,
    builder: (column) => column,
  );
}

class $$ProfilesTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTblTable,
          Profil,
          $$ProfilesTblTableFilterComposer,
          $$ProfilesTblTableOrderingComposer,
          $$ProfilesTblTableAnnotationComposer,
          $$ProfilesTblTableCreateCompanionBuilder,
          $$ProfilesTblTableUpdateCompanionBuilder,
          (Profil, BaseReferences<_$AppDatabase, $ProfilesTblTable, Profil>),
          Profil,
          PrefetchHooks Function()
        > {
  $$ProfilesTblTableTableManager(_$AppDatabase db, $ProfilesTblTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTblTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTblTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTblTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String?> noHp = const Value.absent(),
                Value<String> peran = const Value.absent(),
                Value<String?> kecamatan = const Value.absent(),
                Value<bool> aktif = const Value.absent(),
                Value<bool> tampilDirektori = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesTblCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                nama: nama,
                noHp: noHp,
                peran: peran,
                kecamatan: kecamatan,
                aktif: aktif,
                tampilDirektori: tampilDirektori,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String nama,
                Value<String?> noHp = const Value.absent(),
                required String peran,
                Value<String?> kecamatan = const Value.absent(),
                Value<bool> aktif = const Value.absent(),
                Value<bool> tampilDirektori = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesTblCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                nama: nama,
                noHp: noHp,
                peran: peran,
                kecamatan: kecamatan,
                aktif: aktif,
                tampilDirektori: tampilDirektori,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTblTable, Profil>(table),
                  BaseReferences<_$AppDatabase, $ProfilesTblTable, Profil>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilesTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTblTable,
      Profil,
      $$ProfilesTblTableFilterComposer,
      $$ProfilesTblTableOrderingComposer,
      $$ProfilesTblTableAnnotationComposer,
      $$ProfilesTblTableCreateCompanionBuilder,
      $$ProfilesTblTableUpdateCompanionBuilder,
      (Profil, BaseReferences<_$AppDatabase, $ProfilesTblTable, Profil>),
      Profil,
      PrefetchHooks Function()
    >;
typedef $$PendampingAssignmentTblTableCreateCompanionBuilder =
    PendampingAssignmentTblCompanion Function({
      required String id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      required String pendampingId,
      required String pengelolaId,
      Value<int> rowid,
    });
typedef $$PendampingAssignmentTblTableUpdateCompanionBuilder =
    PendampingAssignmentTblCompanion Function({
      Value<String> id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> pendampingId,
      Value<String> pengelolaId,
      Value<int> rowid,
    });

class $$PendampingAssignmentTblTableFilterComposer
    extends Composer<_$AppDatabase, $PendampingAssignmentTblTable> {
  $$PendampingAssignmentTblTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pendampingId => $composableBuilder(
    column: $table.pendampingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pengelolaId => $composableBuilder(
    column: $table.pengelolaId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendampingAssignmentTblTableOrderingComposer
    extends Composer<_$AppDatabase, $PendampingAssignmentTblTable> {
  $$PendampingAssignmentTblTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pendampingId => $composableBuilder(
    column: $table.pendampingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pengelolaId => $composableBuilder(
    column: $table.pengelolaId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendampingAssignmentTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendampingAssignmentTblTable> {
  $$PendampingAssignmentTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get pendampingId => $composableBuilder(
    column: $table.pendampingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pengelolaId => $composableBuilder(
    column: $table.pengelolaId,
    builder: (column) => column,
  );
}

class $$PendampingAssignmentTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendampingAssignmentTblTable,
          Penugasan,
          $$PendampingAssignmentTblTableFilterComposer,
          $$PendampingAssignmentTblTableOrderingComposer,
          $$PendampingAssignmentTblTableAnnotationComposer,
          $$PendampingAssignmentTblTableCreateCompanionBuilder,
          $$PendampingAssignmentTblTableUpdateCompanionBuilder,
          (
            Penugasan,
            BaseReferences<
              _$AppDatabase,
              $PendampingAssignmentTblTable,
              Penugasan
            >,
          ),
          Penugasan,
          PrefetchHooks Function()
        > {
  $$PendampingAssignmentTblTableTableManager(
    _$AppDatabase db,
    $PendampingAssignmentTblTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendampingAssignmentTblTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PendampingAssignmentTblTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PendampingAssignmentTblTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> pendampingId = const Value.absent(),
                Value<String> pengelolaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendampingAssignmentTblCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                pendampingId: pendampingId,
                pengelolaId: pengelolaId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String pendampingId,
                required String pengelolaId,
                Value<int> rowid = const Value.absent(),
              }) => PendampingAssignmentTblCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                pendampingId: pendampingId,
                pengelolaId: pengelolaId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendampingAssignmentTblTable, Penugasan>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PendampingAssignmentTblTable,
                    Penugasan
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendampingAssignmentTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendampingAssignmentTblTable,
      Penugasan,
      $$PendampingAssignmentTblTableFilterComposer,
      $$PendampingAssignmentTblTableOrderingComposer,
      $$PendampingAssignmentTblTableAnnotationComposer,
      $$PendampingAssignmentTblTableCreateCompanionBuilder,
      $$PendampingAssignmentTblTableUpdateCompanionBuilder,
      (
        Penugasan,
        BaseReferences<_$AppDatabase, $PendampingAssignmentTblTable, Penugasan>,
      ),
      Penugasan,
      PrefetchHooks Function()
    >;
typedef $$HomestaysTblTableCreateCompanionBuilder =
    HomestaysTblCompanion Function({
      required String id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      required String kode,
      required String nama,
      required String pengelolaId,
      required String desa,
      required String kecamatan,
      required String provinsi,
      Value<double?> lat,
      Value<double?> lng,
      required int jumlahKamar,
      required int kapasitasMaks,
      required double tarifDasar,
      Value<int> rowid,
    });
typedef $$HomestaysTblTableUpdateCompanionBuilder =
    HomestaysTblCompanion Function({
      Value<String> id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> kode,
      Value<String> nama,
      Value<String> pengelolaId,
      Value<String> desa,
      Value<String> kecamatan,
      Value<String> provinsi,
      Value<double?> lat,
      Value<double?> lng,
      Value<int> jumlahKamar,
      Value<int> kapasitasMaks,
      Value<double> tarifDasar,
      Value<int> rowid,
    });

class $$HomestaysTblTableFilterComposer
    extends Composer<_$AppDatabase, $HomestaysTblTable> {
  $$HomestaysTblTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pengelolaId => $composableBuilder(
    column: $table.pengelolaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desa => $composableBuilder(
    column: $table.desa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kecamatan => $composableBuilder(
    column: $table.kecamatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provinsi => $composableBuilder(
    column: $table.provinsi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlahKamar => $composableBuilder(
    column: $table.jumlahKamar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kapasitasMaks => $composableBuilder(
    column: $table.kapasitasMaks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tarifDasar => $composableBuilder(
    column: $table.tarifDasar,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HomestaysTblTableOrderingComposer
    extends Composer<_$AppDatabase, $HomestaysTblTable> {
  $$HomestaysTblTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pengelolaId => $composableBuilder(
    column: $table.pengelolaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desa => $composableBuilder(
    column: $table.desa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kecamatan => $composableBuilder(
    column: $table.kecamatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provinsi => $composableBuilder(
    column: $table.provinsi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlahKamar => $composableBuilder(
    column: $table.jumlahKamar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kapasitasMaks => $composableBuilder(
    column: $table.kapasitasMaks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tarifDasar => $composableBuilder(
    column: $table.tarifDasar,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HomestaysTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $HomestaysTblTable> {
  $$HomestaysTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get kode =>
      $composableBuilder(column: $table.kode, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get pengelolaId => $composableBuilder(
    column: $table.pengelolaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get desa =>
      $composableBuilder(column: $table.desa, builder: (column) => column);

  GeneratedColumn<String> get kecamatan =>
      $composableBuilder(column: $table.kecamatan, builder: (column) => column);

  GeneratedColumn<String> get provinsi =>
      $composableBuilder(column: $table.provinsi, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<int> get jumlahKamar => $composableBuilder(
    column: $table.jumlahKamar,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kapasitasMaks => $composableBuilder(
    column: $table.kapasitasMaks,
    builder: (column) => column,
  );

  GeneratedColumn<double> get tarifDasar => $composableBuilder(
    column: $table.tarifDasar,
    builder: (column) => column,
  );
}

class $$HomestaysTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HomestaysTblTable,
          Homestay,
          $$HomestaysTblTableFilterComposer,
          $$HomestaysTblTableOrderingComposer,
          $$HomestaysTblTableAnnotationComposer,
          $$HomestaysTblTableCreateCompanionBuilder,
          $$HomestaysTblTableUpdateCompanionBuilder,
          (
            Homestay,
            BaseReferences<_$AppDatabase, $HomestaysTblTable, Homestay>,
          ),
          Homestay,
          PrefetchHooks Function()
        > {
  $$HomestaysTblTableTableManager(_$AppDatabase db, $HomestaysTblTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HomestaysTblTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HomestaysTblTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HomestaysTblTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> kode = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> pengelolaId = const Value.absent(),
                Value<String> desa = const Value.absent(),
                Value<String> kecamatan = const Value.absent(),
                Value<String> provinsi = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<int> jumlahKamar = const Value.absent(),
                Value<int> kapasitasMaks = const Value.absent(),
                Value<double> tarifDasar = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HomestaysTblCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                kode: kode,
                nama: nama,
                pengelolaId: pengelolaId,
                desa: desa,
                kecamatan: kecamatan,
                provinsi: provinsi,
                lat: lat,
                lng: lng,
                jumlahKamar: jumlahKamar,
                kapasitasMaks: kapasitasMaks,
                tarifDasar: tarifDasar,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String kode,
                required String nama,
                required String pengelolaId,
                required String desa,
                required String kecamatan,
                required String provinsi,
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                required int jumlahKamar,
                required int kapasitasMaks,
                required double tarifDasar,
                Value<int> rowid = const Value.absent(),
              }) => HomestaysTblCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                kode: kode,
                nama: nama,
                pengelolaId: pengelolaId,
                desa: desa,
                kecamatan: kecamatan,
                provinsi: provinsi,
                lat: lat,
                lng: lng,
                jumlahKamar: jumlahKamar,
                kapasitasMaks: kapasitasMaks,
                tarifDasar: tarifDasar,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HomestaysTblTable, Homestay>(table),
                  BaseReferences<_$AppDatabase, $HomestaysTblTable, Homestay>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HomestaysTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HomestaysTblTable,
      Homestay,
      $$HomestaysTblTableFilterComposer,
      $$HomestaysTblTableOrderingComposer,
      $$HomestaysTblTableAnnotationComposer,
      $$HomestaysTblTableCreateCompanionBuilder,
      $$HomestaysTblTableUpdateCompanionBuilder,
      (Homestay, BaseReferences<_$AppDatabase, $HomestaysTblTable, Homestay>),
      Homestay,
      PrefetchHooks Function()
    >;
typedef $$MusimTblTableCreateCompanionBuilder =
    MusimTblCompanion Function({
      required String id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      required String nama,
      required String tanggalMulai,
      required String tanggalSelesai,
      required double faktor,
      Value<int> rowid,
    });
typedef $$MusimTblTableUpdateCompanionBuilder =
    MusimTblCompanion Function({
      Value<String> id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> nama,
      Value<String> tanggalMulai,
      Value<String> tanggalSelesai,
      Value<double> faktor,
      Value<int> rowid,
    });

class $$MusimTblTableFilterComposer
    extends Composer<_$AppDatabase, $MusimTblTable> {
  $$MusimTblTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggalMulai => $composableBuilder(
    column: $table.tanggalMulai,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggalSelesai => $composableBuilder(
    column: $table.tanggalSelesai,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get faktor => $composableBuilder(
    column: $table.faktor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MusimTblTableOrderingComposer
    extends Composer<_$AppDatabase, $MusimTblTable> {
  $$MusimTblTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggalMulai => $composableBuilder(
    column: $table.tanggalMulai,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggalSelesai => $composableBuilder(
    column: $table.tanggalSelesai,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get faktor => $composableBuilder(
    column: $table.faktor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MusimTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $MusimTblTable> {
  $$MusimTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get tanggalMulai => $composableBuilder(
    column: $table.tanggalMulai,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tanggalSelesai => $composableBuilder(
    column: $table.tanggalSelesai,
    builder: (column) => column,
  );

  GeneratedColumn<double> get faktor =>
      $composableBuilder(column: $table.faktor, builder: (column) => column);
}

class $$MusimTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MusimTblTable,
          Musim,
          $$MusimTblTableFilterComposer,
          $$MusimTblTableOrderingComposer,
          $$MusimTblTableAnnotationComposer,
          $$MusimTblTableCreateCompanionBuilder,
          $$MusimTblTableUpdateCompanionBuilder,
          (Musim, BaseReferences<_$AppDatabase, $MusimTblTable, Musim>),
          Musim,
          PrefetchHooks Function()
        > {
  $$MusimTblTableTableManager(_$AppDatabase db, $MusimTblTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MusimTblTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MusimTblTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MusimTblTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> tanggalMulai = const Value.absent(),
                Value<String> tanggalSelesai = const Value.absent(),
                Value<double> faktor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MusimTblCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                nama: nama,
                tanggalMulai: tanggalMulai,
                tanggalSelesai: tanggalSelesai,
                faktor: faktor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String nama,
                required String tanggalMulai,
                required String tanggalSelesai,
                required double faktor,
                Value<int> rowid = const Value.absent(),
              }) => MusimTblCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                nama: nama,
                tanggalMulai: tanggalMulai,
                tanggalSelesai: tanggalSelesai,
                faktor: faktor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MusimTblTable, Musim>(table),
                  BaseReferences<_$AppDatabase, $MusimTblTable, Musim>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MusimTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MusimTblTable,
      Musim,
      $$MusimTblTableFilterComposer,
      $$MusimTblTableOrderingComposer,
      $$MusimTblTableAnnotationComposer,
      $$MusimTblTableCreateCompanionBuilder,
      $$MusimTblTableUpdateCompanionBuilder,
      (Musim, BaseReferences<_$AppDatabase, $MusimTblTable, Musim>),
      Musim,
      PrefetchHooks Function()
    >;
typedef $$PengaturanTblTableCreateCompanionBuilder =
    PengaturanTblCompanion Function({
      required String id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<double> persenKomisiDefault,
      Value<int> batasHariApproval,
      Value<int> rowid,
    });
typedef $$PengaturanTblTableUpdateCompanionBuilder =
    PengaturanTblCompanion Function({
      Value<String> id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<double> persenKomisiDefault,
      Value<int> batasHariApproval,
      Value<int> rowid,
    });

class $$PengaturanTblTableFilterComposer
    extends Composer<_$AppDatabase, $PengaturanTblTable> {
  $$PengaturanTblTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get persenKomisiDefault => $composableBuilder(
    column: $table.persenKomisiDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batasHariApproval => $composableBuilder(
    column: $table.batasHariApproval,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PengaturanTblTableOrderingComposer
    extends Composer<_$AppDatabase, $PengaturanTblTable> {
  $$PengaturanTblTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get persenKomisiDefault => $composableBuilder(
    column: $table.persenKomisiDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batasHariApproval => $composableBuilder(
    column: $table.batasHariApproval,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PengaturanTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $PengaturanTblTable> {
  $$PengaturanTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<double> get persenKomisiDefault => $composableBuilder(
    column: $table.persenKomisiDefault,
    builder: (column) => column,
  );

  GeneratedColumn<int> get batasHariApproval => $composableBuilder(
    column: $table.batasHariApproval,
    builder: (column) => column,
  );
}

class $$PengaturanTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PengaturanTblTable,
          Pengaturan,
          $$PengaturanTblTableFilterComposer,
          $$PengaturanTblTableOrderingComposer,
          $$PengaturanTblTableAnnotationComposer,
          $$PengaturanTblTableCreateCompanionBuilder,
          $$PengaturanTblTableUpdateCompanionBuilder,
          (
            Pengaturan,
            BaseReferences<_$AppDatabase, $PengaturanTblTable, Pengaturan>,
          ),
          Pengaturan,
          PrefetchHooks Function()
        > {
  $$PengaturanTblTableTableManager(_$AppDatabase db, $PengaturanTblTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PengaturanTblTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PengaturanTblTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PengaturanTblTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<double> persenKomisiDefault = const Value.absent(),
                Value<int> batasHariApproval = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PengaturanTblCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                persenKomisiDefault: persenKomisiDefault,
                batasHariApproval: batasHariApproval,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<double> persenKomisiDefault = const Value.absent(),
                Value<int> batasHariApproval = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PengaturanTblCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                persenKomisiDefault: persenKomisiDefault,
                batasHariApproval: batasHariApproval,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PengaturanTblTable, Pengaturan>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PengaturanTblTable,
                    Pengaturan
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PengaturanTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PengaturanTblTable,
      Pengaturan,
      $$PengaturanTblTableFilterComposer,
      $$PengaturanTblTableOrderingComposer,
      $$PengaturanTblTableAnnotationComposer,
      $$PengaturanTblTableCreateCompanionBuilder,
      $$PengaturanTblTableUpdateCompanionBuilder,
      (
        Pengaturan,
        BaseReferences<_$AppDatabase, $PengaturanTblTable, Pengaturan>,
      ),
      Pengaturan,
      PrefetchHooks Function()
    >;
typedef $$ReservasiTblTableCreateCompanionBuilder =
    ReservasiTblCompanion Function({
      required String id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      required String kode,
      required String homestayId,
      Value<String?> agenId,
      required String tglCheckin,
      required String tglCheckout,
      required int jumlahTamuDipesan,
      Value<int?> jumlahTamuDatang,
      required String namaPemesan,
      Value<String?> hpPemesan,
      Value<double> total,
      Value<double> komisi,
      Value<double> bagianPengelola,
      Value<String> status,
      required String qrToken,
      Value<String?> dibuatOleh,
      Value<String?> atasNama,
      Value<int> rowid,
    });
typedef $$ReservasiTblTableUpdateCompanionBuilder =
    ReservasiTblCompanion Function({
      Value<String> id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> kode,
      Value<String> homestayId,
      Value<String?> agenId,
      Value<String> tglCheckin,
      Value<String> tglCheckout,
      Value<int> jumlahTamuDipesan,
      Value<int?> jumlahTamuDatang,
      Value<String> namaPemesan,
      Value<String?> hpPemesan,
      Value<double> total,
      Value<double> komisi,
      Value<double> bagianPengelola,
      Value<String> status,
      Value<String> qrToken,
      Value<String?> dibuatOleh,
      Value<String?> atasNama,
      Value<int> rowid,
    });

class $$ReservasiTblTableFilterComposer
    extends Composer<_$AppDatabase, $ReservasiTblTable> {
  $$ReservasiTblTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get homestayId => $composableBuilder(
    column: $table.homestayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get agenId => $composableBuilder(
    column: $table.agenId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tglCheckin => $composableBuilder(
    column: $table.tglCheckin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tglCheckout => $composableBuilder(
    column: $table.tglCheckout,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlahTamuDipesan => $composableBuilder(
    column: $table.jumlahTamuDipesan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlahTamuDatang => $composableBuilder(
    column: $table.jumlahTamuDatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaPemesan => $composableBuilder(
    column: $table.namaPemesan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hpPemesan => $composableBuilder(
    column: $table.hpPemesan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get komisi => $composableBuilder(
    column: $table.komisi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bagianPengelola => $composableBuilder(
    column: $table.bagianPengelola,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qrToken => $composableBuilder(
    column: $table.qrToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dibuatOleh => $composableBuilder(
    column: $table.dibuatOleh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get atasNama => $composableBuilder(
    column: $table.atasNama,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReservasiTblTableOrderingComposer
    extends Composer<_$AppDatabase, $ReservasiTblTable> {
  $$ReservasiTblTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get homestayId => $composableBuilder(
    column: $table.homestayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get agenId => $composableBuilder(
    column: $table.agenId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tglCheckin => $composableBuilder(
    column: $table.tglCheckin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tglCheckout => $composableBuilder(
    column: $table.tglCheckout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlahTamuDipesan => $composableBuilder(
    column: $table.jumlahTamuDipesan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlahTamuDatang => $composableBuilder(
    column: $table.jumlahTamuDatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaPemesan => $composableBuilder(
    column: $table.namaPemesan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hpPemesan => $composableBuilder(
    column: $table.hpPemesan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get komisi => $composableBuilder(
    column: $table.komisi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bagianPengelola => $composableBuilder(
    column: $table.bagianPengelola,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qrToken => $composableBuilder(
    column: $table.qrToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dibuatOleh => $composableBuilder(
    column: $table.dibuatOleh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get atasNama => $composableBuilder(
    column: $table.atasNama,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReservasiTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReservasiTblTable> {
  $$ReservasiTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get kode =>
      $composableBuilder(column: $table.kode, builder: (column) => column);

  GeneratedColumn<String> get homestayId => $composableBuilder(
    column: $table.homestayId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get agenId =>
      $composableBuilder(column: $table.agenId, builder: (column) => column);

  GeneratedColumn<String> get tglCheckin => $composableBuilder(
    column: $table.tglCheckin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tglCheckout => $composableBuilder(
    column: $table.tglCheckout,
    builder: (column) => column,
  );

  GeneratedColumn<int> get jumlahTamuDipesan => $composableBuilder(
    column: $table.jumlahTamuDipesan,
    builder: (column) => column,
  );

  GeneratedColumn<int> get jumlahTamuDatang => $composableBuilder(
    column: $table.jumlahTamuDatang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get namaPemesan => $composableBuilder(
    column: $table.namaPemesan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hpPemesan =>
      $composableBuilder(column: $table.hpPemesan, builder: (column) => column);

  GeneratedColumn<double> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<double> get komisi =>
      $composableBuilder(column: $table.komisi, builder: (column) => column);

  GeneratedColumn<double> get bagianPengelola => $composableBuilder(
    column: $table.bagianPengelola,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get qrToken =>
      $composableBuilder(column: $table.qrToken, builder: (column) => column);

  GeneratedColumn<String> get dibuatOleh => $composableBuilder(
    column: $table.dibuatOleh,
    builder: (column) => column,
  );

  GeneratedColumn<String> get atasNama =>
      $composableBuilder(column: $table.atasNama, builder: (column) => column);
}

class $$ReservasiTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReservasiTblTable,
          Reservasi,
          $$ReservasiTblTableFilterComposer,
          $$ReservasiTblTableOrderingComposer,
          $$ReservasiTblTableAnnotationComposer,
          $$ReservasiTblTableCreateCompanionBuilder,
          $$ReservasiTblTableUpdateCompanionBuilder,
          (
            Reservasi,
            BaseReferences<_$AppDatabase, $ReservasiTblTable, Reservasi>,
          ),
          Reservasi,
          PrefetchHooks Function()
        > {
  $$ReservasiTblTableTableManager(_$AppDatabase db, $ReservasiTblTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReservasiTblTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReservasiTblTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReservasiTblTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> kode = const Value.absent(),
                Value<String> homestayId = const Value.absent(),
                Value<String?> agenId = const Value.absent(),
                Value<String> tglCheckin = const Value.absent(),
                Value<String> tglCheckout = const Value.absent(),
                Value<int> jumlahTamuDipesan = const Value.absent(),
                Value<int?> jumlahTamuDatang = const Value.absent(),
                Value<String> namaPemesan = const Value.absent(),
                Value<String?> hpPemesan = const Value.absent(),
                Value<double> total = const Value.absent(),
                Value<double> komisi = const Value.absent(),
                Value<double> bagianPengelola = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> qrToken = const Value.absent(),
                Value<String?> dibuatOleh = const Value.absent(),
                Value<String?> atasNama = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReservasiTblCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                kode: kode,
                homestayId: homestayId,
                agenId: agenId,
                tglCheckin: tglCheckin,
                tglCheckout: tglCheckout,
                jumlahTamuDipesan: jumlahTamuDipesan,
                jumlahTamuDatang: jumlahTamuDatang,
                namaPemesan: namaPemesan,
                hpPemesan: hpPemesan,
                total: total,
                komisi: komisi,
                bagianPengelola: bagianPengelola,
                status: status,
                qrToken: qrToken,
                dibuatOleh: dibuatOleh,
                atasNama: atasNama,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String kode,
                required String homestayId,
                Value<String?> agenId = const Value.absent(),
                required String tglCheckin,
                required String tglCheckout,
                required int jumlahTamuDipesan,
                Value<int?> jumlahTamuDatang = const Value.absent(),
                required String namaPemesan,
                Value<String?> hpPemesan = const Value.absent(),
                Value<double> total = const Value.absent(),
                Value<double> komisi = const Value.absent(),
                Value<double> bagianPengelola = const Value.absent(),
                Value<String> status = const Value.absent(),
                required String qrToken,
                Value<String?> dibuatOleh = const Value.absent(),
                Value<String?> atasNama = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReservasiTblCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                kode: kode,
                homestayId: homestayId,
                agenId: agenId,
                tglCheckin: tglCheckin,
                tglCheckout: tglCheckout,
                jumlahTamuDipesan: jumlahTamuDipesan,
                jumlahTamuDatang: jumlahTamuDatang,
                namaPemesan: namaPemesan,
                hpPemesan: hpPemesan,
                total: total,
                komisi: komisi,
                bagianPengelola: bagianPengelola,
                status: status,
                qrToken: qrToken,
                dibuatOleh: dibuatOleh,
                atasNama: atasNama,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReservasiTblTable, Reservasi>(table),
                  BaseReferences<_$AppDatabase, $ReservasiTblTable, Reservasi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReservasiTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReservasiTblTable,
      Reservasi,
      $$ReservasiTblTableFilterComposer,
      $$ReservasiTblTableOrderingComposer,
      $$ReservasiTblTableAnnotationComposer,
      $$ReservasiTblTableCreateCompanionBuilder,
      $$ReservasiTblTableUpdateCompanionBuilder,
      (Reservasi, BaseReferences<_$AppDatabase, $ReservasiTblTable, Reservasi>),
      Reservasi,
      PrefetchHooks Function()
    >;
typedef $$PembayaranTblTableCreateCompanionBuilder =
    PembayaranTblCompanion Function({
      required String id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      required String reservasiId,
      Value<double> jumlah,
      Value<String> status,
      Value<DateTime?> diajukanAt,
      Value<DateTime?> disetujuiAt,
      Value<DateTime?> dibayarAt,
      Value<String?> disetujuiOleh,
      Value<String?> alasanTolak,
      Value<int> rowid,
    });
typedef $$PembayaranTblTableUpdateCompanionBuilder =
    PembayaranTblCompanion Function({
      Value<String> id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> reservasiId,
      Value<double> jumlah,
      Value<String> status,
      Value<DateTime?> diajukanAt,
      Value<DateTime?> disetujuiAt,
      Value<DateTime?> dibayarAt,
      Value<String?> disetujuiOleh,
      Value<String?> alasanTolak,
      Value<int> rowid,
    });

class $$PembayaranTblTableFilterComposer
    extends Composer<_$AppDatabase, $PembayaranTblTable> {
  $$PembayaranTblTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reservasiId => $composableBuilder(
    column: $table.reservasiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get diajukanAt => $composableBuilder(
    column: $table.diajukanAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get disetujuiAt => $composableBuilder(
    column: $table.disetujuiAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dibayarAt => $composableBuilder(
    column: $table.dibayarAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disetujuiOleh => $composableBuilder(
    column: $table.disetujuiOleh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alasanTolak => $composableBuilder(
    column: $table.alasanTolak,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PembayaranTblTableOrderingComposer
    extends Composer<_$AppDatabase, $PembayaranTblTable> {
  $$PembayaranTblTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reservasiId => $composableBuilder(
    column: $table.reservasiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get diajukanAt => $composableBuilder(
    column: $table.diajukanAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get disetujuiAt => $composableBuilder(
    column: $table.disetujuiAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dibayarAt => $composableBuilder(
    column: $table.dibayarAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disetujuiOleh => $composableBuilder(
    column: $table.disetujuiOleh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alasanTolak => $composableBuilder(
    column: $table.alasanTolak,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PembayaranTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $PembayaranTblTable> {
  $$PembayaranTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get reservasiId => $composableBuilder(
    column: $table.reservasiId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get diajukanAt => $composableBuilder(
    column: $table.diajukanAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get disetujuiAt => $composableBuilder(
    column: $table.disetujuiAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dibayarAt =>
      $composableBuilder(column: $table.dibayarAt, builder: (column) => column);

  GeneratedColumn<String> get disetujuiOleh => $composableBuilder(
    column: $table.disetujuiOleh,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alasanTolak => $composableBuilder(
    column: $table.alasanTolak,
    builder: (column) => column,
  );
}

class $$PembayaranTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PembayaranTblTable,
          Pembayaran,
          $$PembayaranTblTableFilterComposer,
          $$PembayaranTblTableOrderingComposer,
          $$PembayaranTblTableAnnotationComposer,
          $$PembayaranTblTableCreateCompanionBuilder,
          $$PembayaranTblTableUpdateCompanionBuilder,
          (
            Pembayaran,
            BaseReferences<_$AppDatabase, $PembayaranTblTable, Pembayaran>,
          ),
          Pembayaran,
          PrefetchHooks Function()
        > {
  $$PembayaranTblTableTableManager(_$AppDatabase db, $PembayaranTblTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PembayaranTblTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PembayaranTblTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PembayaranTblTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> reservasiId = const Value.absent(),
                Value<double> jumlah = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> diajukanAt = const Value.absent(),
                Value<DateTime?> disetujuiAt = const Value.absent(),
                Value<DateTime?> dibayarAt = const Value.absent(),
                Value<String?> disetujuiOleh = const Value.absent(),
                Value<String?> alasanTolak = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PembayaranTblCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                reservasiId: reservasiId,
                jumlah: jumlah,
                status: status,
                diajukanAt: diajukanAt,
                disetujuiAt: disetujuiAt,
                dibayarAt: dibayarAt,
                disetujuiOleh: disetujuiOleh,
                alasanTolak: alasanTolak,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String reservasiId,
                Value<double> jumlah = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> diajukanAt = const Value.absent(),
                Value<DateTime?> disetujuiAt = const Value.absent(),
                Value<DateTime?> dibayarAt = const Value.absent(),
                Value<String?> disetujuiOleh = const Value.absent(),
                Value<String?> alasanTolak = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PembayaranTblCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                reservasiId: reservasiId,
                jumlah: jumlah,
                status: status,
                diajukanAt: diajukanAt,
                disetujuiAt: disetujuiAt,
                dibayarAt: dibayarAt,
                disetujuiOleh: disetujuiOleh,
                alasanTolak: alasanTolak,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PembayaranTblTable, Pembayaran>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PembayaranTblTable,
                    Pembayaran
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PembayaranTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PembayaranTblTable,
      Pembayaran,
      $$PembayaranTblTableFilterComposer,
      $$PembayaranTblTableOrderingComposer,
      $$PembayaranTblTableAnnotationComposer,
      $$PembayaranTblTableCreateCompanionBuilder,
      $$PembayaranTblTableUpdateCompanionBuilder,
      (
        Pembayaran,
        BaseReferences<_$AppDatabase, $PembayaranTblTable, Pembayaran>,
      ),
      Pembayaran,
      PrefetchHooks Function()
    >;
typedef $$InspeksiTblTableCreateCompanionBuilder =
    InspeksiTblCompanion Function({
      required String id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      required String homestayId,
      required String petugasId,
      required String tanggal,
      required String hasil,
      Value<int?> jumlahTamuSaatInspeksi,
      Value<String?> catatan,
      Value<String?> fotoPath,
      Value<int> rowid,
    });
typedef $$InspeksiTblTableUpdateCompanionBuilder =
    InspeksiTblCompanion Function({
      Value<String> id,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> homestayId,
      Value<String> petugasId,
      Value<String> tanggal,
      Value<String> hasil,
      Value<int?> jumlahTamuSaatInspeksi,
      Value<String?> catatan,
      Value<String?> fotoPath,
      Value<int> rowid,
    });

class $$InspeksiTblTableFilterComposer
    extends Composer<_$AppDatabase, $InspeksiTblTable> {
  $$InspeksiTblTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get homestayId => $composableBuilder(
    column: $table.homestayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get petugasId => $composableBuilder(
    column: $table.petugasId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hasil => $composableBuilder(
    column: $table.hasil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlahTamuSaatInspeksi => $composableBuilder(
    column: $table.jumlahTamuSaatInspeksi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InspeksiTblTableOrderingComposer
    extends Composer<_$AppDatabase, $InspeksiTblTable> {
  $$InspeksiTblTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get homestayId => $composableBuilder(
    column: $table.homestayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get petugasId => $composableBuilder(
    column: $table.petugasId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hasil => $composableBuilder(
    column: $table.hasil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlahTamuSaatInspeksi => $composableBuilder(
    column: $table.jumlahTamuSaatInspeksi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InspeksiTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $InspeksiTblTable> {
  $$InspeksiTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get homestayId => $composableBuilder(
    column: $table.homestayId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get petugasId =>
      $composableBuilder(column: $table.petugasId, builder: (column) => column);

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get hasil =>
      $composableBuilder(column: $table.hasil, builder: (column) => column);

  GeneratedColumn<int> get jumlahTamuSaatInspeksi => $composableBuilder(
    column: $table.jumlahTamuSaatInspeksi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  GeneratedColumn<String> get fotoPath =>
      $composableBuilder(column: $table.fotoPath, builder: (column) => column);
}

class $$InspeksiTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InspeksiTblTable,
          Inspeksi,
          $$InspeksiTblTableFilterComposer,
          $$InspeksiTblTableOrderingComposer,
          $$InspeksiTblTableAnnotationComposer,
          $$InspeksiTblTableCreateCompanionBuilder,
          $$InspeksiTblTableUpdateCompanionBuilder,
          (
            Inspeksi,
            BaseReferences<_$AppDatabase, $InspeksiTblTable, Inspeksi>,
          ),
          Inspeksi,
          PrefetchHooks Function()
        > {
  $$InspeksiTblTableTableManager(_$AppDatabase db, $InspeksiTblTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InspeksiTblTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InspeksiTblTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InspeksiTblTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> homestayId = const Value.absent(),
                Value<String> petugasId = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<String> hasil = const Value.absent(),
                Value<int?> jumlahTamuSaatInspeksi = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InspeksiTblCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                homestayId: homestayId,
                petugasId: petugasId,
                tanggal: tanggal,
                hasil: hasil,
                jumlahTamuSaatInspeksi: jumlahTamuSaatInspeksi,
                catatan: catatan,
                fotoPath: fotoPath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String homestayId,
                required String petugasId,
                required String tanggal,
                required String hasil,
                Value<int?> jumlahTamuSaatInspeksi = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InspeksiTblCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                homestayId: homestayId,
                petugasId: petugasId,
                tanggal: tanggal,
                hasil: hasil,
                jumlahTamuSaatInspeksi: jumlahTamuSaatInspeksi,
                catatan: catatan,
                fotoPath: fotoPath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InspeksiTblTable, Inspeksi>(table),
                  BaseReferences<_$AppDatabase, $InspeksiTblTable, Inspeksi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InspeksiTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InspeksiTblTable,
      Inspeksi,
      $$InspeksiTblTableFilterComposer,
      $$InspeksiTblTableOrderingComposer,
      $$InspeksiTblTableAnnotationComposer,
      $$InspeksiTblTableCreateCompanionBuilder,
      $$InspeksiTblTableUpdateCompanionBuilder,
      (Inspeksi, BaseReferences<_$AppDatabase, $InspeksiTblTable, Inspeksi>),
      Inspeksi,
      PrefetchHooks Function()
    >;
typedef $$OutboxTblTableCreateCompanionBuilder =
    OutboxTblCompanion Function({
      Value<int> id,
      required String tabel,
      required String operasi,
      required String recordId,
      required String payload,
      Value<DateTime> createdAt,
      Value<String> status,
      Value<String?> pesanError,
    });
typedef $$OutboxTblTableUpdateCompanionBuilder =
    OutboxTblCompanion Function({
      Value<int> id,
      Value<String> tabel,
      Value<String> operasi,
      Value<String> recordId,
      Value<String> payload,
      Value<DateTime> createdAt,
      Value<String> status,
      Value<String?> pesanError,
    });

class $$OutboxTblTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTblTable> {
  $$OutboxTblTableFilterComposer({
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

  ColumnFilters<String> get tabel => $composableBuilder(
    column: $table.tabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operasi => $composableBuilder(
    column: $table.operasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pesanError => $composableBuilder(
    column: $table.pesanError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTblTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTblTable> {
  $$OutboxTblTableOrderingComposer({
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

  ColumnOrderings<String> get tabel => $composableBuilder(
    column: $table.tabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operasi => $composableBuilder(
    column: $table.operasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pesanError => $composableBuilder(
    column: $table.pesanError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTblTable> {
  $$OutboxTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tabel =>
      $composableBuilder(column: $table.tabel, builder: (column) => column);

  GeneratedColumn<String> get operasi =>
      $composableBuilder(column: $table.operasi, builder: (column) => column);

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get pesanError => $composableBuilder(
    column: $table.pesanError,
    builder: (column) => column,
  );
}

class $$OutboxTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTblTable,
          OutboxItem,
          $$OutboxTblTableFilterComposer,
          $$OutboxTblTableOrderingComposer,
          $$OutboxTblTableAnnotationComposer,
          $$OutboxTblTableCreateCompanionBuilder,
          $$OutboxTblTableUpdateCompanionBuilder,
          (
            OutboxItem,
            BaseReferences<_$AppDatabase, $OutboxTblTable, OutboxItem>,
          ),
          OutboxItem,
          PrefetchHooks Function()
        > {
  $$OutboxTblTableTableManager(_$AppDatabase db, $OutboxTblTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTblTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTblTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTblTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tabel = const Value.absent(),
                Value<String> operasi = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> pesanError = const Value.absent(),
              }) => OutboxTblCompanion(
                id: id,
                tabel: tabel,
                operasi: operasi,
                recordId: recordId,
                payload: payload,
                createdAt: createdAt,
                status: status,
                pesanError: pesanError,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tabel,
                required String operasi,
                required String recordId,
                required String payload,
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> pesanError = const Value.absent(),
              }) => OutboxTblCompanion.insert(
                id: id,
                tabel: tabel,
                operasi: operasi,
                recordId: recordId,
                payload: payload,
                createdAt: createdAt,
                status: status,
                pesanError: pesanError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTblTable, OutboxItem>(table),
                  BaseReferences<_$AppDatabase, $OutboxTblTable, OutboxItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTblTable,
      OutboxItem,
      $$OutboxTblTableFilterComposer,
      $$OutboxTblTableOrderingComposer,
      $$OutboxTblTableAnnotationComposer,
      $$OutboxTblTableCreateCompanionBuilder,
      $$OutboxTblTableUpdateCompanionBuilder,
      (OutboxItem, BaseReferences<_$AppDatabase, $OutboxTblTable, OutboxItem>),
      OutboxItem,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTblTableCreateCompanionBuilder =
    SyncStateTblCompanion Function({
      required String tabel,
      Value<String?> lastSyncedAt,
      Value<int> rowid,
    });
typedef $$SyncStateTblTableUpdateCompanionBuilder =
    SyncStateTblCompanion Function({
      Value<String> tabel,
      Value<String?> lastSyncedAt,
      Value<int> rowid,
    });

class $$SyncStateTblTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTblTable> {
  $$SyncStateTblTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tabel => $composableBuilder(
    column: $table.tabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTblTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTblTable> {
  $$SyncStateTblTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tabel => $composableBuilder(
    column: $table.tabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTblTable> {
  $$SyncStateTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tabel =>
      $composableBuilder(column: $table.tabel, builder: (column) => column);

  GeneratedColumn<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );
}

class $$SyncStateTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTblTable,
          SyncStateRow,
          $$SyncStateTblTableFilterComposer,
          $$SyncStateTblTableOrderingComposer,
          $$SyncStateTblTableAnnotationComposer,
          $$SyncStateTblTableCreateCompanionBuilder,
          $$SyncStateTblTableUpdateCompanionBuilder,
          (
            SyncStateRow,
            BaseReferences<_$AppDatabase, $SyncStateTblTable, SyncStateRow>,
          ),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStateTblTableTableManager(_$AppDatabase db, $SyncStateTblTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTblTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTblTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTblTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tabel = const Value.absent(),
                Value<String?> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateTblCompanion(
                tabel: tabel,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tabel,
                Value<String?> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateTblCompanion.insert(
                tabel: tabel,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStateTblTable, SyncStateRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncStateTblTable,
                    SyncStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTblTable,
      SyncStateRow,
      $$SyncStateTblTableFilterComposer,
      $$SyncStateTblTableOrderingComposer,
      $$SyncStateTblTableAnnotationComposer,
      $$SyncStateTblTableCreateCompanionBuilder,
      $$SyncStateTblTableUpdateCompanionBuilder,
      (
        SyncStateRow,
        BaseReferences<_$AppDatabase, $SyncStateTblTable, SyncStateRow>,
      ),
      SyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$OkupansiTblTableCreateCompanionBuilder =
    OkupansiTblCompanion Function({
      required String id,
      required String homestayId,
      required String tglCheckin,
      required String tglCheckout,
      required int jumlahTamuDipesan,
      required String status,
      Value<int> rowid,
    });
typedef $$OkupansiTblTableUpdateCompanionBuilder =
    OkupansiTblCompanion Function({
      Value<String> id,
      Value<String> homestayId,
      Value<String> tglCheckin,
      Value<String> tglCheckout,
      Value<int> jumlahTamuDipesan,
      Value<String> status,
      Value<int> rowid,
    });

class $$OkupansiTblTableFilterComposer
    extends Composer<_$AppDatabase, $OkupansiTblTable> {
  $$OkupansiTblTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get homestayId => $composableBuilder(
    column: $table.homestayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tglCheckin => $composableBuilder(
    column: $table.tglCheckin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tglCheckout => $composableBuilder(
    column: $table.tglCheckout,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlahTamuDipesan => $composableBuilder(
    column: $table.jumlahTamuDipesan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OkupansiTblTableOrderingComposer
    extends Composer<_$AppDatabase, $OkupansiTblTable> {
  $$OkupansiTblTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get homestayId => $composableBuilder(
    column: $table.homestayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tglCheckin => $composableBuilder(
    column: $table.tglCheckin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tglCheckout => $composableBuilder(
    column: $table.tglCheckout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlahTamuDipesan => $composableBuilder(
    column: $table.jumlahTamuDipesan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OkupansiTblTableAnnotationComposer
    extends Composer<_$AppDatabase, $OkupansiTblTable> {
  $$OkupansiTblTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get homestayId => $composableBuilder(
    column: $table.homestayId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tglCheckin => $composableBuilder(
    column: $table.tglCheckin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tglCheckout => $composableBuilder(
    column: $table.tglCheckout,
    builder: (column) => column,
  );

  GeneratedColumn<int> get jumlahTamuDipesan => $composableBuilder(
    column: $table.jumlahTamuDipesan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$OkupansiTblTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OkupansiTblTable,
          Okupansi,
          $$OkupansiTblTableFilterComposer,
          $$OkupansiTblTableOrderingComposer,
          $$OkupansiTblTableAnnotationComposer,
          $$OkupansiTblTableCreateCompanionBuilder,
          $$OkupansiTblTableUpdateCompanionBuilder,
          (
            Okupansi,
            BaseReferences<_$AppDatabase, $OkupansiTblTable, Okupansi>,
          ),
          Okupansi,
          PrefetchHooks Function()
        > {
  $$OkupansiTblTableTableManager(_$AppDatabase db, $OkupansiTblTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OkupansiTblTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OkupansiTblTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OkupansiTblTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> homestayId = const Value.absent(),
                Value<String> tglCheckin = const Value.absent(),
                Value<String> tglCheckout = const Value.absent(),
                Value<int> jumlahTamuDipesan = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OkupansiTblCompanion(
                id: id,
                homestayId: homestayId,
                tglCheckin: tglCheckin,
                tglCheckout: tglCheckout,
                jumlahTamuDipesan: jumlahTamuDipesan,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String homestayId,
                required String tglCheckin,
                required String tglCheckout,
                required int jumlahTamuDipesan,
                required String status,
                Value<int> rowid = const Value.absent(),
              }) => OkupansiTblCompanion.insert(
                id: id,
                homestayId: homestayId,
                tglCheckin: tglCheckin,
                tglCheckout: tglCheckout,
                jumlahTamuDipesan: jumlahTamuDipesan,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OkupansiTblTable, Okupansi>(table),
                  BaseReferences<_$AppDatabase, $OkupansiTblTable, Okupansi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OkupansiTblTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OkupansiTblTable,
      Okupansi,
      $$OkupansiTblTableFilterComposer,
      $$OkupansiTblTableOrderingComposer,
      $$OkupansiTblTableAnnotationComposer,
      $$OkupansiTblTableCreateCompanionBuilder,
      $$OkupansiTblTableUpdateCompanionBuilder,
      (Okupansi, BaseReferences<_$AppDatabase, $OkupansiTblTable, Okupansi>),
      Okupansi,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTblTableTableManager get profilesTbl =>
      $$ProfilesTblTableTableManager(_db, _db.profilesTbl);
  $$PendampingAssignmentTblTableTableManager get pendampingAssignmentTbl =>
      $$PendampingAssignmentTblTableTableManager(
        _db,
        _db.pendampingAssignmentTbl,
      );
  $$HomestaysTblTableTableManager get homestaysTbl =>
      $$HomestaysTblTableTableManager(_db, _db.homestaysTbl);
  $$MusimTblTableTableManager get musimTbl =>
      $$MusimTblTableTableManager(_db, _db.musimTbl);
  $$PengaturanTblTableTableManager get pengaturanTbl =>
      $$PengaturanTblTableTableManager(_db, _db.pengaturanTbl);
  $$ReservasiTblTableTableManager get reservasiTbl =>
      $$ReservasiTblTableTableManager(_db, _db.reservasiTbl);
  $$PembayaranTblTableTableManager get pembayaranTbl =>
      $$PembayaranTblTableTableManager(_db, _db.pembayaranTbl);
  $$InspeksiTblTableTableManager get inspeksiTbl =>
      $$InspeksiTblTableTableManager(_db, _db.inspeksiTbl);
  $$OutboxTblTableTableManager get outboxTbl =>
      $$OutboxTblTableTableManager(_db, _db.outboxTbl);
  $$SyncStateTblTableTableManager get syncStateTbl =>
      $$SyncStateTblTableTableManager(_db, _db.syncStateTbl);
  $$OkupansiTblTableTableManager get okupansiTbl =>
      $$OkupansiTblTableTableManager(_db, _db.okupansiTbl);
}
