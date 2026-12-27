// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cache_database.dart';

// ignore_for_file: type=lint
class $CachedTracksTable extends CachedTracks
    with TableInfo<$CachedTracksTable, CachedTrack> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedTracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _libraryIdMeta = const VerificationMeta(
    'libraryId',
  );
  @override
  late final GeneratedColumn<String> libraryId = GeneratedColumn<String>(
    'library_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  @override
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMeta = const VerificationMeta(
    'duration',
  );
  @override
  late final GeneratedColumn<String> duration = GeneratedColumn<String>(
    'duration',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bpmMeta = const VerificationMeta('bpm');
  @override
  late final GeneratedColumn<int> bpm = GeneratedColumn<int>(
    'bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localAudioUriMeta = const VerificationMeta(
    'localAudioUri',
  );
  @override
  late final GeneratedColumn<String> localAudioUri = GeneratedColumn<String>(
    'local_audio_uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localArtworkUriMeta = const VerificationMeta(
    'localArtworkUri',
  );
  @override
  late final GeneratedColumn<String> localArtworkUri = GeneratedColumn<String>(
    'local_artwork_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _downloadedAtMicrosMeta =
      const VerificationMeta('downloadedAtMicros');
  @override
  late final GeneratedColumn<int> downloadedAtMicros = GeneratedColumn<int>(
    'downloaded_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    libraryId,
    title,
    artist,
    album,
    duration,
    durationSeconds,
    bpm,
    localAudioUri,
    localArtworkUri,
    downloadedAtMicros,
    completed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedTrack> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('library_id')) {
      context.handle(
        _libraryIdMeta,
        libraryId.isAcceptableOrUnknown(data['library_id']!, _libraryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_libraryIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    } else if (isInserting) {
      context.missing(_albumMeta);
    }
    if (data.containsKey('duration')) {
      context.handle(
        _durationMeta,
        duration.isAcceptableOrUnknown(data['duration']!, _durationMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('bpm')) {
      context.handle(
        _bpmMeta,
        bpm.isAcceptableOrUnknown(data['bpm']!, _bpmMeta),
      );
    }
    if (data.containsKey('local_audio_uri')) {
      context.handle(
        _localAudioUriMeta,
        localAudioUri.isAcceptableOrUnknown(
          data['local_audio_uri']!,
          _localAudioUriMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localAudioUriMeta);
    }
    if (data.containsKey('local_artwork_uri')) {
      context.handle(
        _localArtworkUriMeta,
        localArtworkUri.isAcceptableOrUnknown(
          data['local_artwork_uri']!,
          _localArtworkUriMeta,
        ),
      );
    }
    if (data.containsKey('downloaded_at_micros')) {
      context.handle(
        _downloadedAtMicrosMeta,
        downloadedAtMicros.isAcceptableOrUnknown(
          data['downloaded_at_micros']!,
          _downloadedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadedAtMicrosMeta);
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  CachedTrack map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedTrack(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      libraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}library_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      )!,
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      )!,
      duration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duration'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      bpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bpm'],
      ),
      localAudioUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_audio_uri'],
      )!,
      localArtworkUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_artwork_uri'],
      ),
      downloadedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downloaded_at_micros'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
    );
  }

  @override
  $CachedTracksTable createAlias(String alias) {
    return $CachedTracksTable(attachedDatabase, alias);
  }
}

class CachedTrack extends DataClass implements Insertable<CachedTrack> {
  final String itemId;
  final String libraryId;
  final String title;
  final String artist;
  final String album;
  final String duration;
  final int? durationSeconds;
  final int? bpm;
  final String localAudioUri;
  final String? localArtworkUri;
  final int downloadedAtMicros;
  final bool completed;
  const CachedTrack({
    required this.itemId,
    required this.libraryId,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    this.durationSeconds,
    this.bpm,
    required this.localAudioUri,
    this.localArtworkUri,
    required this.downloadedAtMicros,
    required this.completed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['library_id'] = Variable<String>(libraryId);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    map['album'] = Variable<String>(album);
    map['duration'] = Variable<String>(duration);
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || bpm != null) {
      map['bpm'] = Variable<int>(bpm);
    }
    map['local_audio_uri'] = Variable<String>(localAudioUri);
    if (!nullToAbsent || localArtworkUri != null) {
      map['local_artwork_uri'] = Variable<String>(localArtworkUri);
    }
    map['downloaded_at_micros'] = Variable<int>(downloadedAtMicros);
    map['completed'] = Variable<bool>(completed);
    return map;
  }

  CachedTracksCompanion toCompanion(bool nullToAbsent) {
    return CachedTracksCompanion(
      itemId: Value(itemId),
      libraryId: Value(libraryId),
      title: Value(title),
      artist: Value(artist),
      album: Value(album),
      duration: Value(duration),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      bpm: bpm == null && nullToAbsent ? const Value.absent() : Value(bpm),
      localAudioUri: Value(localAudioUri),
      localArtworkUri: localArtworkUri == null && nullToAbsent
          ? const Value.absent()
          : Value(localArtworkUri),
      downloadedAtMicros: Value(downloadedAtMicros),
      completed: Value(completed),
    );
  }

  factory CachedTrack.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedTrack(
      itemId: serializer.fromJson<String>(json['itemId']),
      libraryId: serializer.fromJson<String>(json['libraryId']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      album: serializer.fromJson<String>(json['album']),
      duration: serializer.fromJson<String>(json['duration']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      bpm: serializer.fromJson<int?>(json['bpm']),
      localAudioUri: serializer.fromJson<String>(json['localAudioUri']),
      localArtworkUri: serializer.fromJson<String?>(json['localArtworkUri']),
      downloadedAtMicros: serializer.fromJson<int>(json['downloadedAtMicros']),
      completed: serializer.fromJson<bool>(json['completed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'libraryId': serializer.toJson<String>(libraryId),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'album': serializer.toJson<String>(album),
      'duration': serializer.toJson<String>(duration),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'bpm': serializer.toJson<int?>(bpm),
      'localAudioUri': serializer.toJson<String>(localAudioUri),
      'localArtworkUri': serializer.toJson<String?>(localArtworkUri),
      'downloadedAtMicros': serializer.toJson<int>(downloadedAtMicros),
      'completed': serializer.toJson<bool>(completed),
    };
  }

  CachedTrack copyWith({
    String? itemId,
    String? libraryId,
    String? title,
    String? artist,
    String? album,
    String? duration,
    Value<int?> durationSeconds = const Value.absent(),
    Value<int?> bpm = const Value.absent(),
    String? localAudioUri,
    Value<String?> localArtworkUri = const Value.absent(),
    int? downloadedAtMicros,
    bool? completed,
  }) => CachedTrack(
    itemId: itemId ?? this.itemId,
    libraryId: libraryId ?? this.libraryId,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    album: album ?? this.album,
    duration: duration ?? this.duration,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    bpm: bpm.present ? bpm.value : this.bpm,
    localAudioUri: localAudioUri ?? this.localAudioUri,
    localArtworkUri: localArtworkUri.present
        ? localArtworkUri.value
        : this.localArtworkUri,
    downloadedAtMicros: downloadedAtMicros ?? this.downloadedAtMicros,
    completed: completed ?? this.completed,
  );
  CachedTrack copyWithCompanion(CachedTracksCompanion data) {
    return CachedTrack(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      libraryId: data.libraryId.present ? data.libraryId.value : this.libraryId,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      album: data.album.present ? data.album.value : this.album,
      duration: data.duration.present ? data.duration.value : this.duration,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      bpm: data.bpm.present ? data.bpm.value : this.bpm,
      localAudioUri: data.localAudioUri.present
          ? data.localAudioUri.value
          : this.localAudioUri,
      localArtworkUri: data.localArtworkUri.present
          ? data.localArtworkUri.value
          : this.localArtworkUri,
      downloadedAtMicros: data.downloadedAtMicros.present
          ? data.downloadedAtMicros.value
          : this.downloadedAtMicros,
      completed: data.completed.present ? data.completed.value : this.completed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedTrack(')
          ..write('itemId: $itemId, ')
          ..write('libraryId: $libraryId, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('duration: $duration, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('bpm: $bpm, ')
          ..write('localAudioUri: $localAudioUri, ')
          ..write('localArtworkUri: $localArtworkUri, ')
          ..write('downloadedAtMicros: $downloadedAtMicros, ')
          ..write('completed: $completed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    itemId,
    libraryId,
    title,
    artist,
    album,
    duration,
    durationSeconds,
    bpm,
    localAudioUri,
    localArtworkUri,
    downloadedAtMicros,
    completed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedTrack &&
          other.itemId == this.itemId &&
          other.libraryId == this.libraryId &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.album == this.album &&
          other.duration == this.duration &&
          other.durationSeconds == this.durationSeconds &&
          other.bpm == this.bpm &&
          other.localAudioUri == this.localAudioUri &&
          other.localArtworkUri == this.localArtworkUri &&
          other.downloadedAtMicros == this.downloadedAtMicros &&
          other.completed == this.completed);
}

class CachedTracksCompanion extends UpdateCompanion<CachedTrack> {
  final Value<String> itemId;
  final Value<String> libraryId;
  final Value<String> title;
  final Value<String> artist;
  final Value<String> album;
  final Value<String> duration;
  final Value<int?> durationSeconds;
  final Value<int?> bpm;
  final Value<String> localAudioUri;
  final Value<String?> localArtworkUri;
  final Value<int> downloadedAtMicros;
  final Value<bool> completed;
  final Value<int> rowid;
  const CachedTracksCompanion({
    this.itemId = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.duration = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.bpm = const Value.absent(),
    this.localAudioUri = const Value.absent(),
    this.localArtworkUri = const Value.absent(),
    this.downloadedAtMicros = const Value.absent(),
    this.completed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedTracksCompanion.insert({
    required String itemId,
    required String libraryId,
    required String title,
    required String artist,
    required String album,
    required String duration,
    this.durationSeconds = const Value.absent(),
    this.bpm = const Value.absent(),
    required String localAudioUri,
    this.localArtworkUri = const Value.absent(),
    required int downloadedAtMicros,
    this.completed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       libraryId = Value(libraryId),
       title = Value(title),
       artist = Value(artist),
       album = Value(album),
       duration = Value(duration),
       localAudioUri = Value(localAudioUri),
       downloadedAtMicros = Value(downloadedAtMicros);
  static Insertable<CachedTrack> custom({
    Expression<String>? itemId,
    Expression<String>? libraryId,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? album,
    Expression<String>? duration,
    Expression<int>? durationSeconds,
    Expression<int>? bpm,
    Expression<String>? localAudioUri,
    Expression<String>? localArtworkUri,
    Expression<int>? downloadedAtMicros,
    Expression<bool>? completed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (libraryId != null) 'library_id': libraryId,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      if (duration != null) 'duration': duration,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (bpm != null) 'bpm': bpm,
      if (localAudioUri != null) 'local_audio_uri': localAudioUri,
      if (localArtworkUri != null) 'local_artwork_uri': localArtworkUri,
      if (downloadedAtMicros != null)
        'downloaded_at_micros': downloadedAtMicros,
      if (completed != null) 'completed': completed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedTracksCompanion copyWith({
    Value<String>? itemId,
    Value<String>? libraryId,
    Value<String>? title,
    Value<String>? artist,
    Value<String>? album,
    Value<String>? duration,
    Value<int?>? durationSeconds,
    Value<int?>? bpm,
    Value<String>? localAudioUri,
    Value<String?>? localArtworkUri,
    Value<int>? downloadedAtMicros,
    Value<bool>? completed,
    Value<int>? rowid,
  }) {
    return CachedTracksCompanion(
      itemId: itemId ?? this.itemId,
      libraryId: libraryId ?? this.libraryId,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      duration: duration ?? this.duration,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      bpm: bpm ?? this.bpm,
      localAudioUri: localAudioUri ?? this.localAudioUri,
      localArtworkUri: localArtworkUri ?? this.localArtworkUri,
      downloadedAtMicros: downloadedAtMicros ?? this.downloadedAtMicros,
      completed: completed ?? this.completed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (libraryId.present) {
      map['library_id'] = Variable<String>(libraryId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (duration.present) {
      map['duration'] = Variable<String>(duration.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (bpm.present) {
      map['bpm'] = Variable<int>(bpm.value);
    }
    if (localAudioUri.present) {
      map['local_audio_uri'] = Variable<String>(localAudioUri.value);
    }
    if (localArtworkUri.present) {
      map['local_artwork_uri'] = Variable<String>(localArtworkUri.value);
    }
    if (downloadedAtMicros.present) {
      map['downloaded_at_micros'] = Variable<int>(downloadedAtMicros.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedTracksCompanion(')
          ..write('itemId: $itemId, ')
          ..write('libraryId: $libraryId, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('duration: $duration, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('bpm: $bpm, ')
          ..write('localAudioUri: $localAudioUri, ')
          ..write('localArtworkUri: $localArtworkUri, ')
          ..write('downloadedAtMicros: $downloadedAtMicros, ')
          ..write('completed: $completed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$CacheDatabase extends GeneratedDatabase {
  _$CacheDatabase(QueryExecutor e) : super(e);
  $CacheDatabaseManager get managers => $CacheDatabaseManager(this);
  late final $CachedTracksTable cachedTracks = $CachedTracksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cachedTracks];
}

typedef $$CachedTracksTableCreateCompanionBuilder =
    CachedTracksCompanion Function({
      required String itemId,
      required String libraryId,
      required String title,
      required String artist,
      required String album,
      required String duration,
      Value<int?> durationSeconds,
      Value<int?> bpm,
      required String localAudioUri,
      Value<String?> localArtworkUri,
      required int downloadedAtMicros,
      Value<bool> completed,
      Value<int> rowid,
    });
typedef $$CachedTracksTableUpdateCompanionBuilder =
    CachedTracksCompanion Function({
      Value<String> itemId,
      Value<String> libraryId,
      Value<String> title,
      Value<String> artist,
      Value<String> album,
      Value<String> duration,
      Value<int?> durationSeconds,
      Value<int?> bpm,
      Value<String> localAudioUri,
      Value<String?> localArtworkUri,
      Value<int> downloadedAtMicros,
      Value<bool> completed,
      Value<int> rowid,
    });

class $$CachedTracksTableFilterComposer
    extends Composer<_$CacheDatabase, $CachedTracksTable> {
  $$CachedTracksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get libraryId => $composableBuilder(
    column: $table.libraryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localAudioUri => $composableBuilder(
    column: $table.localAudioUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localArtworkUri => $composableBuilder(
    column: $table.localArtworkUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downloadedAtMicros => $composableBuilder(
    column: $table.downloadedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedTracksTableOrderingComposer
    extends Composer<_$CacheDatabase, $CachedTracksTable> {
  $$CachedTracksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get libraryId => $composableBuilder(
    column: $table.libraryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localAudioUri => $composableBuilder(
    column: $table.localAudioUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localArtworkUri => $composableBuilder(
    column: $table.localArtworkUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadedAtMicros => $composableBuilder(
    column: $table.downloadedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedTracksTableAnnotationComposer
    extends Composer<_$CacheDatabase, $CachedTracksTable> {
  $$CachedTracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get libraryId =>
      $composableBuilder(column: $table.libraryId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<String> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bpm =>
      $composableBuilder(column: $table.bpm, builder: (column) => column);

  GeneratedColumn<String> get localAudioUri => $composableBuilder(
    column: $table.localAudioUri,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localArtworkUri => $composableBuilder(
    column: $table.localArtworkUri,
    builder: (column) => column,
  );

  GeneratedColumn<int> get downloadedAtMicros => $composableBuilder(
    column: $table.downloadedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);
}

class $$CachedTracksTableTableManager
    extends
        RootTableManager<
          _$CacheDatabase,
          $CachedTracksTable,
          CachedTrack,
          $$CachedTracksTableFilterComposer,
          $$CachedTracksTableOrderingComposer,
          $$CachedTracksTableAnnotationComposer,
          $$CachedTracksTableCreateCompanionBuilder,
          $$CachedTracksTableUpdateCompanionBuilder,
          (
            CachedTrack,
            BaseReferences<_$CacheDatabase, $CachedTracksTable, CachedTrack>,
          ),
          CachedTrack,
          PrefetchHooks Function()
        > {
  $$CachedTracksTableTableManager(_$CacheDatabase db, $CachedTracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedTracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedTracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedTracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> libraryId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artist = const Value.absent(),
                Value<String> album = const Value.absent(),
                Value<String> duration = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<int?> bpm = const Value.absent(),
                Value<String> localAudioUri = const Value.absent(),
                Value<String?> localArtworkUri = const Value.absent(),
                Value<int> downloadedAtMicros = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedTracksCompanion(
                itemId: itemId,
                libraryId: libraryId,
                title: title,
                artist: artist,
                album: album,
                duration: duration,
                durationSeconds: durationSeconds,
                bpm: bpm,
                localAudioUri: localAudioUri,
                localArtworkUri: localArtworkUri,
                downloadedAtMicros: downloadedAtMicros,
                completed: completed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String libraryId,
                required String title,
                required String artist,
                required String album,
                required String duration,
                Value<int?> durationSeconds = const Value.absent(),
                Value<int?> bpm = const Value.absent(),
                required String localAudioUri,
                Value<String?> localArtworkUri = const Value.absent(),
                required int downloadedAtMicros,
                Value<bool> completed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedTracksCompanion.insert(
                itemId: itemId,
                libraryId: libraryId,
                title: title,
                artist: artist,
                album: album,
                duration: duration,
                durationSeconds: durationSeconds,
                bpm: bpm,
                localAudioUri: localAudioUri,
                localArtworkUri: localArtworkUri,
                downloadedAtMicros: downloadedAtMicros,
                completed: completed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedTracksTableProcessedTableManager =
    ProcessedTableManager<
      _$CacheDatabase,
      $CachedTracksTable,
      CachedTrack,
      $$CachedTracksTableFilterComposer,
      $$CachedTracksTableOrderingComposer,
      $$CachedTracksTableAnnotationComposer,
      $$CachedTracksTableCreateCompanionBuilder,
      $$CachedTracksTableUpdateCompanionBuilder,
      (
        CachedTrack,
        BaseReferences<_$CacheDatabase, $CachedTracksTable, CachedTrack>,
      ),
      CachedTrack,
      PrefetchHooks Function()
    >;

class $CacheDatabaseManager {
  final _$CacheDatabase _db;
  $CacheDatabaseManager(this._db);
  $$CachedTracksTableTableManager get cachedTracks =>
      $$CachedTracksTableTableManager(_db, _db.cachedTracks);
}
