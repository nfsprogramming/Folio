// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BooksTableTable extends BooksTable
    with TableInfo<$BooksTableTable, BookEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _originalFileNameMeta = const VerificationMeta(
    'originalFileName',
  );
  @override
  late final GeneratedColumn<String> originalFileName = GeneratedColumn<String>(
    'original_file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalRelativePathMeta =
      const VerificationMeta('originalRelativePath');
  @override
  late final GeneratedColumn<String> originalRelativePath =
      GeneratedColumn<String>(
        'original_relative_path',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta(
    'lastOpenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readingProgressMeta = const VerificationMeta(
    'readingProgress',
  );
  @override
  late final GeneratedColumn<double> readingProgress = GeneratedColumn<double>(
    'reading_progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _processingStatusMeta = const VerificationMeta(
    'processingStatus',
  );
  @override
  late final GeneratedColumn<String> processingStatus = GeneratedColumn<String>(
    'processing_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('queued'),
  );
  static const VerificationMeta _processingErrorMeta = const VerificationMeta(
    'processingError',
  );
  @override
  late final GeneratedColumn<String> processingError = GeneratedColumn<String>(
    'processing_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverRelativePathMeta = const VerificationMeta(
    'coverRelativePath',
  );
  @override
  late final GeneratedColumn<String> coverRelativePath =
      GeneratedColumn<String>(
        'cover_relative_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _preferredReadingModeMeta =
      const VerificationMeta('preferredReadingMode');
  @override
  late final GeneratedColumn<String> preferredReadingMode =
      GeneratedColumn<String>(
        'preferred_reading_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('reflow'),
      );
  static const VerificationMeta _reflowPositionNodeIdMeta =
      const VerificationMeta('reflowPositionNodeId');
  @override
  late final GeneratedColumn<String> reflowPositionNodeId =
      GeneratedColumn<String>(
        'reflow_position_node_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _originalPdfPageMeta = const VerificationMeta(
    'originalPdfPage',
  );
  @override
  late final GeneratedColumn<int> originalPdfPage = GeneratedColumn<int>(
    'original_pdf_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    originalFileName,
    originalRelativePath,
    fileSizeBytes,
    contentHash,
    pageCount,
    languageCode,
    importedAt,
    updatedAt,
    lastOpenedAt,
    readingProgress,
    isFavorite,
    processingStatus,
    processingError,
    coverRelativePath,
    preferredReadingMode,
    reflowPositionNodeId,
    originalPdfPage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookEntity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('original_file_name')) {
      context.handle(
        _originalFileNameMeta,
        originalFileName.isAcceptableOrUnknown(
          data['original_file_name']!,
          _originalFileNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalFileNameMeta);
    }
    if (data.containsKey('original_relative_path')) {
      context.handle(
        _originalRelativePathMeta,
        originalRelativePath.isAcceptableOrUnknown(
          data['original_relative_path']!,
          _originalRelativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalRelativePathMeta);
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileSizeBytesMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
        _lastOpenedAtMeta,
        lastOpenedAt.isAcceptableOrUnknown(
          data['last_opened_at']!,
          _lastOpenedAtMeta,
        ),
      );
    }
    if (data.containsKey('reading_progress')) {
      context.handle(
        _readingProgressMeta,
        readingProgress.isAcceptableOrUnknown(
          data['reading_progress']!,
          _readingProgressMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('processing_status')) {
      context.handle(
        _processingStatusMeta,
        processingStatus.isAcceptableOrUnknown(
          data['processing_status']!,
          _processingStatusMeta,
        ),
      );
    }
    if (data.containsKey('processing_error')) {
      context.handle(
        _processingErrorMeta,
        processingError.isAcceptableOrUnknown(
          data['processing_error']!,
          _processingErrorMeta,
        ),
      );
    }
    if (data.containsKey('cover_relative_path')) {
      context.handle(
        _coverRelativePathMeta,
        coverRelativePath.isAcceptableOrUnknown(
          data['cover_relative_path']!,
          _coverRelativePathMeta,
        ),
      );
    }
    if (data.containsKey('preferred_reading_mode')) {
      context.handle(
        _preferredReadingModeMeta,
        preferredReadingMode.isAcceptableOrUnknown(
          data['preferred_reading_mode']!,
          _preferredReadingModeMeta,
        ),
      );
    }
    if (data.containsKey('reflow_position_node_id')) {
      context.handle(
        _reflowPositionNodeIdMeta,
        reflowPositionNodeId.isAcceptableOrUnknown(
          data['reflow_position_node_id']!,
          _reflowPositionNodeIdMeta,
        ),
      );
    }
    if (data.containsKey('original_pdf_page')) {
      context.handle(
        _originalPdfPageMeta,
        originalPdfPage.isAcceptableOrUnknown(
          data['original_pdf_page']!,
          _originalPdfPageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookEntity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      originalFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_file_name'],
      )!,
      originalRelativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_relative_path'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      ),
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      ),
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      ),
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lastOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_opened_at'],
      ),
      readingProgress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reading_progress'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      processingStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}processing_status'],
      )!,
      processingError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}processing_error'],
      ),
      coverRelativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_relative_path'],
      ),
      preferredReadingMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_reading_mode'],
      )!,
      reflowPositionNodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reflow_position_node_id'],
      ),
      originalPdfPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_pdf_page'],
      )!,
    );
  }

  @override
  $BooksTableTable createAlias(String alias) {
    return $BooksTableTable(attachedDatabase, alias);
  }
}

class BookEntity extends DataClass implements Insertable<BookEntity> {
  final String id;
  final String title;
  final String originalFileName;
  final String originalRelativePath;
  final int fileSizeBytes;
  final String? contentHash;
  final int? pageCount;
  final String? languageCode;
  final DateTime importedAt;
  final DateTime updatedAt;
  final DateTime? lastOpenedAt;
  final double readingProgress;
  final bool isFavorite;
  final String processingStatus;
  final String? processingError;
  final String? coverRelativePath;
  final String preferredReadingMode;
  final String? reflowPositionNodeId;
  final int originalPdfPage;
  const BookEntity({
    required this.id,
    required this.title,
    required this.originalFileName,
    required this.originalRelativePath,
    required this.fileSizeBytes,
    this.contentHash,
    this.pageCount,
    this.languageCode,
    required this.importedAt,
    required this.updatedAt,
    this.lastOpenedAt,
    required this.readingProgress,
    required this.isFavorite,
    required this.processingStatus,
    this.processingError,
    this.coverRelativePath,
    required this.preferredReadingMode,
    this.reflowPositionNodeId,
    required this.originalPdfPage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['original_file_name'] = Variable<String>(originalFileName);
    map['original_relative_path'] = Variable<String>(originalRelativePath);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    if (!nullToAbsent || pageCount != null) {
      map['page_count'] = Variable<int>(pageCount);
    }
    if (!nullToAbsent || languageCode != null) {
      map['language_code'] = Variable<String>(languageCode);
    }
    map['imported_at'] = Variable<DateTime>(importedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    }
    map['reading_progress'] = Variable<double>(readingProgress);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['processing_status'] = Variable<String>(processingStatus);
    if (!nullToAbsent || processingError != null) {
      map['processing_error'] = Variable<String>(processingError);
    }
    if (!nullToAbsent || coverRelativePath != null) {
      map['cover_relative_path'] = Variable<String>(coverRelativePath);
    }
    map['preferred_reading_mode'] = Variable<String>(preferredReadingMode);
    if (!nullToAbsent || reflowPositionNodeId != null) {
      map['reflow_position_node_id'] = Variable<String>(reflowPositionNodeId);
    }
    map['original_pdf_page'] = Variable<int>(originalPdfPage);
    return map;
  }

  BooksTableCompanion toCompanion(bool nullToAbsent) {
    return BooksTableCompanion(
      id: Value(id),
      title: Value(title),
      originalFileName: Value(originalFileName),
      originalRelativePath: Value(originalRelativePath),
      fileSizeBytes: Value(fileSizeBytes),
      contentHash: contentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHash),
      pageCount: pageCount == null && nullToAbsent
          ? const Value.absent()
          : Value(pageCount),
      languageCode: languageCode == null && nullToAbsent
          ? const Value.absent()
          : Value(languageCode),
      importedAt: Value(importedAt),
      updatedAt: Value(updatedAt),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOpenedAt),
      readingProgress: Value(readingProgress),
      isFavorite: Value(isFavorite),
      processingStatus: Value(processingStatus),
      processingError: processingError == null && nullToAbsent
          ? const Value.absent()
          : Value(processingError),
      coverRelativePath: coverRelativePath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverRelativePath),
      preferredReadingMode: Value(preferredReadingMode),
      reflowPositionNodeId: reflowPositionNodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(reflowPositionNodeId),
      originalPdfPage: Value(originalPdfPage),
    );
  }

  factory BookEntity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookEntity(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      originalFileName: serializer.fromJson<String>(json['originalFileName']),
      originalRelativePath: serializer.fromJson<String>(
        json['originalRelativePath'],
      ),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
      pageCount: serializer.fromJson<int?>(json['pageCount']),
      languageCode: serializer.fromJson<String?>(json['languageCode']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
      readingProgress: serializer.fromJson<double>(json['readingProgress']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      processingStatus: serializer.fromJson<String>(json['processingStatus']),
      processingError: serializer.fromJson<String?>(json['processingError']),
      coverRelativePath: serializer.fromJson<String?>(
        json['coverRelativePath'],
      ),
      preferredReadingMode: serializer.fromJson<String>(
        json['preferredReadingMode'],
      ),
      reflowPositionNodeId: serializer.fromJson<String?>(
        json['reflowPositionNodeId'],
      ),
      originalPdfPage: serializer.fromJson<int>(json['originalPdfPage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'originalFileName': serializer.toJson<String>(originalFileName),
      'originalRelativePath': serializer.toJson<String>(originalRelativePath),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'contentHash': serializer.toJson<String?>(contentHash),
      'pageCount': serializer.toJson<int?>(pageCount),
      'languageCode': serializer.toJson<String?>(languageCode),
      'importedAt': serializer.toJson<DateTime>(importedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
      'readingProgress': serializer.toJson<double>(readingProgress),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'processingStatus': serializer.toJson<String>(processingStatus),
      'processingError': serializer.toJson<String?>(processingError),
      'coverRelativePath': serializer.toJson<String?>(coverRelativePath),
      'preferredReadingMode': serializer.toJson<String>(preferredReadingMode),
      'reflowPositionNodeId': serializer.toJson<String?>(reflowPositionNodeId),
      'originalPdfPage': serializer.toJson<int>(originalPdfPage),
    };
  }

  BookEntity copyWith({
    String? id,
    String? title,
    String? originalFileName,
    String? originalRelativePath,
    int? fileSizeBytes,
    Value<String?> contentHash = const Value.absent(),
    Value<int?> pageCount = const Value.absent(),
    Value<String?> languageCode = const Value.absent(),
    DateTime? importedAt,
    DateTime? updatedAt,
    Value<DateTime?> lastOpenedAt = const Value.absent(),
    double? readingProgress,
    bool? isFavorite,
    String? processingStatus,
    Value<String?> processingError = const Value.absent(),
    Value<String?> coverRelativePath = const Value.absent(),
    String? preferredReadingMode,
    Value<String?> reflowPositionNodeId = const Value.absent(),
    int? originalPdfPage,
  }) => BookEntity(
    id: id ?? this.id,
    title: title ?? this.title,
    originalFileName: originalFileName ?? this.originalFileName,
    originalRelativePath: originalRelativePath ?? this.originalRelativePath,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    contentHash: contentHash.present ? contentHash.value : this.contentHash,
    pageCount: pageCount.present ? pageCount.value : this.pageCount,
    languageCode: languageCode.present ? languageCode.value : this.languageCode,
    importedAt: importedAt ?? this.importedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastOpenedAt: lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
    readingProgress: readingProgress ?? this.readingProgress,
    isFavorite: isFavorite ?? this.isFavorite,
    processingStatus: processingStatus ?? this.processingStatus,
    processingError: processingError.present
        ? processingError.value
        : this.processingError,
    coverRelativePath: coverRelativePath.present
        ? coverRelativePath.value
        : this.coverRelativePath,
    preferredReadingMode: preferredReadingMode ?? this.preferredReadingMode,
    reflowPositionNodeId: reflowPositionNodeId.present
        ? reflowPositionNodeId.value
        : this.reflowPositionNodeId,
    originalPdfPage: originalPdfPage ?? this.originalPdfPage,
  );
  BookEntity copyWithCompanion(BooksTableCompanion data) {
    return BookEntity(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      originalFileName: data.originalFileName.present
          ? data.originalFileName.value
          : this.originalFileName,
      originalRelativePath: data.originalRelativePath.present
          ? data.originalRelativePath.value
          : this.originalRelativePath,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
      readingProgress: data.readingProgress.present
          ? data.readingProgress.value
          : this.readingProgress,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      processingStatus: data.processingStatus.present
          ? data.processingStatus.value
          : this.processingStatus,
      processingError: data.processingError.present
          ? data.processingError.value
          : this.processingError,
      coverRelativePath: data.coverRelativePath.present
          ? data.coverRelativePath.value
          : this.coverRelativePath,
      preferredReadingMode: data.preferredReadingMode.present
          ? data.preferredReadingMode.value
          : this.preferredReadingMode,
      reflowPositionNodeId: data.reflowPositionNodeId.present
          ? data.reflowPositionNodeId.value
          : this.reflowPositionNodeId,
      originalPdfPage: data.originalPdfPage.present
          ? data.originalPdfPage.value
          : this.originalPdfPage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookEntity(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('originalFileName: $originalFileName, ')
          ..write('originalRelativePath: $originalRelativePath, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('contentHash: $contentHash, ')
          ..write('pageCount: $pageCount, ')
          ..write('languageCode: $languageCode, ')
          ..write('importedAt: $importedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('readingProgress: $readingProgress, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('processingStatus: $processingStatus, ')
          ..write('processingError: $processingError, ')
          ..write('coverRelativePath: $coverRelativePath, ')
          ..write('preferredReadingMode: $preferredReadingMode, ')
          ..write('reflowPositionNodeId: $reflowPositionNodeId, ')
          ..write('originalPdfPage: $originalPdfPage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    originalFileName,
    originalRelativePath,
    fileSizeBytes,
    contentHash,
    pageCount,
    languageCode,
    importedAt,
    updatedAt,
    lastOpenedAt,
    readingProgress,
    isFavorite,
    processingStatus,
    processingError,
    coverRelativePath,
    preferredReadingMode,
    reflowPositionNodeId,
    originalPdfPage,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookEntity &&
          other.id == this.id &&
          other.title == this.title &&
          other.originalFileName == this.originalFileName &&
          other.originalRelativePath == this.originalRelativePath &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.contentHash == this.contentHash &&
          other.pageCount == this.pageCount &&
          other.languageCode == this.languageCode &&
          other.importedAt == this.importedAt &&
          other.updatedAt == this.updatedAt &&
          other.lastOpenedAt == this.lastOpenedAt &&
          other.readingProgress == this.readingProgress &&
          other.isFavorite == this.isFavorite &&
          other.processingStatus == this.processingStatus &&
          other.processingError == this.processingError &&
          other.coverRelativePath == this.coverRelativePath &&
          other.preferredReadingMode == this.preferredReadingMode &&
          other.reflowPositionNodeId == this.reflowPositionNodeId &&
          other.originalPdfPage == this.originalPdfPage);
}

class BooksTableCompanion extends UpdateCompanion<BookEntity> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> originalFileName;
  final Value<String> originalRelativePath;
  final Value<int> fileSizeBytes;
  final Value<String?> contentHash;
  final Value<int?> pageCount;
  final Value<String?> languageCode;
  final Value<DateTime> importedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> lastOpenedAt;
  final Value<double> readingProgress;
  final Value<bool> isFavorite;
  final Value<String> processingStatus;
  final Value<String?> processingError;
  final Value<String?> coverRelativePath;
  final Value<String> preferredReadingMode;
  final Value<String?> reflowPositionNodeId;
  final Value<int> originalPdfPage;
  final Value<int> rowid;
  const BooksTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.originalFileName = const Value.absent(),
    this.originalRelativePath = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.readingProgress = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.processingStatus = const Value.absent(),
    this.processingError = const Value.absent(),
    this.coverRelativePath = const Value.absent(),
    this.preferredReadingMode = const Value.absent(),
    this.reflowPositionNodeId = const Value.absent(),
    this.originalPdfPage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BooksTableCompanion.insert({
    required String id,
    required String title,
    required String originalFileName,
    required String originalRelativePath,
    required int fileSizeBytes,
    this.contentHash = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.languageCode = const Value.absent(),
    required DateTime importedAt,
    required DateTime updatedAt,
    this.lastOpenedAt = const Value.absent(),
    this.readingProgress = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.processingStatus = const Value.absent(),
    this.processingError = const Value.absent(),
    this.coverRelativePath = const Value.absent(),
    this.preferredReadingMode = const Value.absent(),
    this.reflowPositionNodeId = const Value.absent(),
    this.originalPdfPage = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       originalFileName = Value(originalFileName),
       originalRelativePath = Value(originalRelativePath),
       fileSizeBytes = Value(fileSizeBytes),
       importedAt = Value(importedAt),
       updatedAt = Value(updatedAt);
  static Insertable<BookEntity> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? originalFileName,
    Expression<String>? originalRelativePath,
    Expression<int>? fileSizeBytes,
    Expression<String>? contentHash,
    Expression<int>? pageCount,
    Expression<String>? languageCode,
    Expression<DateTime>? importedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastOpenedAt,
    Expression<double>? readingProgress,
    Expression<bool>? isFavorite,
    Expression<String>? processingStatus,
    Expression<String>? processingError,
    Expression<String>? coverRelativePath,
    Expression<String>? preferredReadingMode,
    Expression<String>? reflowPositionNodeId,
    Expression<int>? originalPdfPage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (originalFileName != null) 'original_file_name': originalFileName,
      if (originalRelativePath != null)
        'original_relative_path': originalRelativePath,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (contentHash != null) 'content_hash': contentHash,
      if (pageCount != null) 'page_count': pageCount,
      if (languageCode != null) 'language_code': languageCode,
      if (importedAt != null) 'imported_at': importedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (readingProgress != null) 'reading_progress': readingProgress,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (processingStatus != null) 'processing_status': processingStatus,
      if (processingError != null) 'processing_error': processingError,
      if (coverRelativePath != null) 'cover_relative_path': coverRelativePath,
      if (preferredReadingMode != null)
        'preferred_reading_mode': preferredReadingMode,
      if (reflowPositionNodeId != null)
        'reflow_position_node_id': reflowPositionNodeId,
      if (originalPdfPage != null) 'original_pdf_page': originalPdfPage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BooksTableCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? originalFileName,
    Value<String>? originalRelativePath,
    Value<int>? fileSizeBytes,
    Value<String?>? contentHash,
    Value<int?>? pageCount,
    Value<String?>? languageCode,
    Value<DateTime>? importedAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? lastOpenedAt,
    Value<double>? readingProgress,
    Value<bool>? isFavorite,
    Value<String>? processingStatus,
    Value<String?>? processingError,
    Value<String?>? coverRelativePath,
    Value<String>? preferredReadingMode,
    Value<String?>? reflowPositionNodeId,
    Value<int>? originalPdfPage,
    Value<int>? rowid,
  }) {
    return BooksTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      originalFileName: originalFileName ?? this.originalFileName,
      originalRelativePath: originalRelativePath ?? this.originalRelativePath,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      contentHash: contentHash ?? this.contentHash,
      pageCount: pageCount ?? this.pageCount,
      languageCode: languageCode ?? this.languageCode,
      importedAt: importedAt ?? this.importedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      readingProgress: readingProgress ?? this.readingProgress,
      isFavorite: isFavorite ?? this.isFavorite,
      processingStatus: processingStatus ?? this.processingStatus,
      processingError: processingError ?? this.processingError,
      coverRelativePath: coverRelativePath ?? this.coverRelativePath,
      preferredReadingMode: preferredReadingMode ?? this.preferredReadingMode,
      reflowPositionNodeId: reflowPositionNodeId ?? this.reflowPositionNodeId,
      originalPdfPage: originalPdfPage ?? this.originalPdfPage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (originalFileName.present) {
      map['original_file_name'] = Variable<String>(originalFileName.value);
    }
    if (originalRelativePath.present) {
      map['original_relative_path'] = Variable<String>(
        originalRelativePath.value,
      );
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (readingProgress.present) {
      map['reading_progress'] = Variable<double>(readingProgress.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (processingStatus.present) {
      map['processing_status'] = Variable<String>(processingStatus.value);
    }
    if (processingError.present) {
      map['processing_error'] = Variable<String>(processingError.value);
    }
    if (coverRelativePath.present) {
      map['cover_relative_path'] = Variable<String>(coverRelativePath.value);
    }
    if (preferredReadingMode.present) {
      map['preferred_reading_mode'] = Variable<String>(
        preferredReadingMode.value,
      );
    }
    if (reflowPositionNodeId.present) {
      map['reflow_position_node_id'] = Variable<String>(
        reflowPositionNodeId.value,
      );
    }
    if (originalPdfPage.present) {
      map['original_pdf_page'] = Variable<int>(originalPdfPage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('originalFileName: $originalFileName, ')
          ..write('originalRelativePath: $originalRelativePath, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('contentHash: $contentHash, ')
          ..write('pageCount: $pageCount, ')
          ..write('languageCode: $languageCode, ')
          ..write('importedAt: $importedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('readingProgress: $readingProgress, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('processingStatus: $processingStatus, ')
          ..write('processingError: $processingError, ')
          ..write('coverRelativePath: $coverRelativePath, ')
          ..write('preferredReadingMode: $preferredReadingMode, ')
          ..write('reflowPositionNodeId: $reflowPositionNodeId, ')
          ..write('originalPdfPage: $originalPdfPage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentJobsTableTable extends DocumentJobsTable
    with TableInfo<$DocumentJobsTableTable, DocumentJobEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentJobsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _jobTypeMeta = const VerificationMeta(
    'jobType',
  );
  @override
  late final GeneratedColumn<String> jobType = GeneratedColumn<String>(
    'job_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobStatusMeta = const VerificationMeta(
    'jobStatus',
  );
  @override
  late final GeneratedColumn<String> jobStatus = GeneratedColumn<String>(
    'job_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressValueMeta = const VerificationMeta(
    'progressValue',
  );
  @override
  late final GeneratedColumn<double> progressValue = GeneratedColumn<double>(
    'progress_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _currentStageMeta = const VerificationMeta(
    'currentStage',
  );
  @override
  late final GeneratedColumn<String> currentStage = GeneratedColumn<String>(
    'current_stage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSuccessfulCheckpointMeta =
      const VerificationMeta('lastSuccessfulCheckpoint');
  @override
  late final GeneratedColumn<String> lastSuccessfulCheckpoint =
      GeneratedColumn<String>(
        'last_successful_checkpoint',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _safeErrorCodeMeta = const VerificationMeta(
    'safeErrorCode',
  );
  @override
  late final GeneratedColumn<String> safeErrorCode = GeneratedColumn<String>(
    'safe_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    jobType,
    jobStatus,
    progressValue,
    currentStage,
    lastSuccessfulCheckpoint,
    attemptCount,
    safeErrorCode,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_jobs_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentJobEntity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('job_type')) {
      context.handle(
        _jobTypeMeta,
        jobType.isAcceptableOrUnknown(data['job_type']!, _jobTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_jobTypeMeta);
    }
    if (data.containsKey('job_status')) {
      context.handle(
        _jobStatusMeta,
        jobStatus.isAcceptableOrUnknown(data['job_status']!, _jobStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_jobStatusMeta);
    }
    if (data.containsKey('progress_value')) {
      context.handle(
        _progressValueMeta,
        progressValue.isAcceptableOrUnknown(
          data['progress_value']!,
          _progressValueMeta,
        ),
      );
    }
    if (data.containsKey('current_stage')) {
      context.handle(
        _currentStageMeta,
        currentStage.isAcceptableOrUnknown(
          data['current_stage']!,
          _currentStageMeta,
        ),
      );
    }
    if (data.containsKey('last_successful_checkpoint')) {
      context.handle(
        _lastSuccessfulCheckpointMeta,
        lastSuccessfulCheckpoint.isAcceptableOrUnknown(
          data['last_successful_checkpoint']!,
          _lastSuccessfulCheckpointMeta,
        ),
      );
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('safe_error_code')) {
      context.handle(
        _safeErrorCodeMeta,
        safeErrorCode.isAcceptableOrUnknown(
          data['safe_error_code']!,
          _safeErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentJobEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentJobEntity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      jobType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_type'],
      )!,
      jobStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_status'],
      )!,
      progressValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress_value'],
      )!,
      currentStage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_stage'],
      ),
      lastSuccessfulCheckpoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_successful_checkpoint'],
      ),
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      safeErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}safe_error_code'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DocumentJobsTableTable createAlias(String alias) {
    return $DocumentJobsTableTable(attachedDatabase, alias);
  }
}

class DocumentJobEntity extends DataClass
    implements Insertable<DocumentJobEntity> {
  final String id;
  final String bookId;
  final String jobType;
  final String jobStatus;
  final double progressValue;
  final String? currentStage;
  final String? lastSuccessfulCheckpoint;
  final int attemptCount;
  final String? safeErrorCode;
  final DateTime createdAt;
  final DateTime updatedAt;
  const DocumentJobEntity({
    required this.id,
    required this.bookId,
    required this.jobType,
    required this.jobStatus,
    required this.progressValue,
    this.currentStage,
    this.lastSuccessfulCheckpoint,
    required this.attemptCount,
    this.safeErrorCode,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    map['job_type'] = Variable<String>(jobType);
    map['job_status'] = Variable<String>(jobStatus);
    map['progress_value'] = Variable<double>(progressValue);
    if (!nullToAbsent || currentStage != null) {
      map['current_stage'] = Variable<String>(currentStage);
    }
    if (!nullToAbsent || lastSuccessfulCheckpoint != null) {
      map['last_successful_checkpoint'] = Variable<String>(
        lastSuccessfulCheckpoint,
      );
    }
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || safeErrorCode != null) {
      map['safe_error_code'] = Variable<String>(safeErrorCode);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DocumentJobsTableCompanion toCompanion(bool nullToAbsent) {
    return DocumentJobsTableCompanion(
      id: Value(id),
      bookId: Value(bookId),
      jobType: Value(jobType),
      jobStatus: Value(jobStatus),
      progressValue: Value(progressValue),
      currentStage: currentStage == null && nullToAbsent
          ? const Value.absent()
          : Value(currentStage),
      lastSuccessfulCheckpoint: lastSuccessfulCheckpoint == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessfulCheckpoint),
      attemptCount: Value(attemptCount),
      safeErrorCode: safeErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(safeErrorCode),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DocumentJobEntity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentJobEntity(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      jobType: serializer.fromJson<String>(json['jobType']),
      jobStatus: serializer.fromJson<String>(json['jobStatus']),
      progressValue: serializer.fromJson<double>(json['progressValue']),
      currentStage: serializer.fromJson<String?>(json['currentStage']),
      lastSuccessfulCheckpoint: serializer.fromJson<String?>(
        json['lastSuccessfulCheckpoint'],
      ),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      safeErrorCode: serializer.fromJson<String?>(json['safeErrorCode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'jobType': serializer.toJson<String>(jobType),
      'jobStatus': serializer.toJson<String>(jobStatus),
      'progressValue': serializer.toJson<double>(progressValue),
      'currentStage': serializer.toJson<String?>(currentStage),
      'lastSuccessfulCheckpoint': serializer.toJson<String?>(
        lastSuccessfulCheckpoint,
      ),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'safeErrorCode': serializer.toJson<String?>(safeErrorCode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DocumentJobEntity copyWith({
    String? id,
    String? bookId,
    String? jobType,
    String? jobStatus,
    double? progressValue,
    Value<String?> currentStage = const Value.absent(),
    Value<String?> lastSuccessfulCheckpoint = const Value.absent(),
    int? attemptCount,
    Value<String?> safeErrorCode = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => DocumentJobEntity(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    jobType: jobType ?? this.jobType,
    jobStatus: jobStatus ?? this.jobStatus,
    progressValue: progressValue ?? this.progressValue,
    currentStage: currentStage.present ? currentStage.value : this.currentStage,
    lastSuccessfulCheckpoint: lastSuccessfulCheckpoint.present
        ? lastSuccessfulCheckpoint.value
        : this.lastSuccessfulCheckpoint,
    attemptCount: attemptCount ?? this.attemptCount,
    safeErrorCode: safeErrorCode.present
        ? safeErrorCode.value
        : this.safeErrorCode,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DocumentJobEntity copyWithCompanion(DocumentJobsTableCompanion data) {
    return DocumentJobEntity(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      jobType: data.jobType.present ? data.jobType.value : this.jobType,
      jobStatus: data.jobStatus.present ? data.jobStatus.value : this.jobStatus,
      progressValue: data.progressValue.present
          ? data.progressValue.value
          : this.progressValue,
      currentStage: data.currentStage.present
          ? data.currentStage.value
          : this.currentStage,
      lastSuccessfulCheckpoint: data.lastSuccessfulCheckpoint.present
          ? data.lastSuccessfulCheckpoint.value
          : this.lastSuccessfulCheckpoint,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      safeErrorCode: data.safeErrorCode.present
          ? data.safeErrorCode.value
          : this.safeErrorCode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentJobEntity(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('jobType: $jobType, ')
          ..write('jobStatus: $jobStatus, ')
          ..write('progressValue: $progressValue, ')
          ..write('currentStage: $currentStage, ')
          ..write('lastSuccessfulCheckpoint: $lastSuccessfulCheckpoint, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('safeErrorCode: $safeErrorCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    jobType,
    jobStatus,
    progressValue,
    currentStage,
    lastSuccessfulCheckpoint,
    attemptCount,
    safeErrorCode,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentJobEntity &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.jobType == this.jobType &&
          other.jobStatus == this.jobStatus &&
          other.progressValue == this.progressValue &&
          other.currentStage == this.currentStage &&
          other.lastSuccessfulCheckpoint == this.lastSuccessfulCheckpoint &&
          other.attemptCount == this.attemptCount &&
          other.safeErrorCode == this.safeErrorCode &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DocumentJobsTableCompanion extends UpdateCompanion<DocumentJobEntity> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<String> jobType;
  final Value<String> jobStatus;
  final Value<double> progressValue;
  final Value<String?> currentStage;
  final Value<String?> lastSuccessfulCheckpoint;
  final Value<int> attemptCount;
  final Value<String?> safeErrorCode;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DocumentJobsTableCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.jobType = const Value.absent(),
    this.jobStatus = const Value.absent(),
    this.progressValue = const Value.absent(),
    this.currentStage = const Value.absent(),
    this.lastSuccessfulCheckpoint = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.safeErrorCode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentJobsTableCompanion.insert({
    required String id,
    required String bookId,
    required String jobType,
    required String jobStatus,
    this.progressValue = const Value.absent(),
    this.currentStage = const Value.absent(),
    this.lastSuccessfulCheckpoint = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.safeErrorCode = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bookId = Value(bookId),
       jobType = Value(jobType),
       jobStatus = Value(jobStatus),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DocumentJobEntity> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<String>? jobType,
    Expression<String>? jobStatus,
    Expression<double>? progressValue,
    Expression<String>? currentStage,
    Expression<String>? lastSuccessfulCheckpoint,
    Expression<int>? attemptCount,
    Expression<String>? safeErrorCode,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (jobType != null) 'job_type': jobType,
      if (jobStatus != null) 'job_status': jobStatus,
      if (progressValue != null) 'progress_value': progressValue,
      if (currentStage != null) 'current_stage': currentStage,
      if (lastSuccessfulCheckpoint != null)
        'last_successful_checkpoint': lastSuccessfulCheckpoint,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (safeErrorCode != null) 'safe_error_code': safeErrorCode,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentJobsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? bookId,
    Value<String>? jobType,
    Value<String>? jobStatus,
    Value<double>? progressValue,
    Value<String?>? currentStage,
    Value<String?>? lastSuccessfulCheckpoint,
    Value<int>? attemptCount,
    Value<String?>? safeErrorCode,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DocumentJobsTableCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      jobType: jobType ?? this.jobType,
      jobStatus: jobStatus ?? this.jobStatus,
      progressValue: progressValue ?? this.progressValue,
      currentStage: currentStage ?? this.currentStage,
      lastSuccessfulCheckpoint:
          lastSuccessfulCheckpoint ?? this.lastSuccessfulCheckpoint,
      attemptCount: attemptCount ?? this.attemptCount,
      safeErrorCode: safeErrorCode ?? this.safeErrorCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (jobType.present) {
      map['job_type'] = Variable<String>(jobType.value);
    }
    if (jobStatus.present) {
      map['job_status'] = Variable<String>(jobStatus.value);
    }
    if (progressValue.present) {
      map['progress_value'] = Variable<double>(progressValue.value);
    }
    if (currentStage.present) {
      map['current_stage'] = Variable<String>(currentStage.value);
    }
    if (lastSuccessfulCheckpoint.present) {
      map['last_successful_checkpoint'] = Variable<String>(
        lastSuccessfulCheckpoint.value,
      );
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (safeErrorCode.present) {
      map['safe_error_code'] = Variable<String>(safeErrorCode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentJobsTableCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('jobType: $jobType, ')
          ..write('jobStatus: $jobStatus, ')
          ..write('progressValue: $progressValue, ')
          ..write('currentStage: $currentStage, ')
          ..write('lastSuccessfulCheckpoint: $lastSuccessfulCheckpoint, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('safeErrorCode: $safeErrorCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReaderSettingsTableTable extends ReaderSettingsTable
    with TableInfo<$ReaderSettingsTableTable, ReaderSettingEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReaderSettingsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _themeNameMeta = const VerificationMeta(
    'themeName',
  );
  @override
  late final GeneratedColumn<String> themeName = GeneratedColumn<String>(
    'theme_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('classic'),
  );
  static const VerificationMeta _fontSizeMeta = const VerificationMeta(
    'fontSize',
  );
  @override
  late final GeneratedColumn<double> fontSize = GeneratedColumn<double>(
    'font_size',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(16.0),
  );
  static const VerificationMeta _lineHeightMeta = const VerificationMeta(
    'lineHeight',
  );
  @override
  late final GeneratedColumn<double> lineHeight = GeneratedColumn<double>(
    'line_height',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.5),
  );
  static const VerificationMeta _fontFamilyMeta = const VerificationMeta(
    'fontFamily',
  );
  @override
  late final GeneratedColumn<String> fontFamily = GeneratedColumn<String>(
    'font_family',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('serif'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themeName,
    fontSize,
    lineHeight,
    fontFamily,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reader_settings_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReaderSettingEntity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme_name')) {
      context.handle(
        _themeNameMeta,
        themeName.isAcceptableOrUnknown(data['theme_name']!, _themeNameMeta),
      );
    }
    if (data.containsKey('font_size')) {
      context.handle(
        _fontSizeMeta,
        fontSize.isAcceptableOrUnknown(data['font_size']!, _fontSizeMeta),
      );
    }
    if (data.containsKey('line_height')) {
      context.handle(
        _lineHeightMeta,
        lineHeight.isAcceptableOrUnknown(data['line_height']!, _lineHeightMeta),
      );
    }
    if (data.containsKey('font_family')) {
      context.handle(
        _fontFamilyMeta,
        fontFamily.isAcceptableOrUnknown(data['font_family']!, _fontFamilyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReaderSettingEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReaderSettingEntity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_name'],
      )!,
      fontSize: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}font_size'],
      )!,
      lineHeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}line_height'],
      )!,
      fontFamily: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}font_family'],
      )!,
    );
  }

  @override
  $ReaderSettingsTableTable createAlias(String alias) {
    return $ReaderSettingsTableTable(attachedDatabase, alias);
  }
}

class ReaderSettingEntity extends DataClass
    implements Insertable<ReaderSettingEntity> {
  final int id;
  final String themeName;
  final double fontSize;
  final double lineHeight;
  final String fontFamily;
  const ReaderSettingEntity({
    required this.id,
    required this.themeName,
    required this.fontSize,
    required this.lineHeight,
    required this.fontFamily,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme_name'] = Variable<String>(themeName);
    map['font_size'] = Variable<double>(fontSize);
    map['line_height'] = Variable<double>(lineHeight);
    map['font_family'] = Variable<String>(fontFamily);
    return map;
  }

  ReaderSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return ReaderSettingsTableCompanion(
      id: Value(id),
      themeName: Value(themeName),
      fontSize: Value(fontSize),
      lineHeight: Value(lineHeight),
      fontFamily: Value(fontFamily),
    );
  }

  factory ReaderSettingEntity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReaderSettingEntity(
      id: serializer.fromJson<int>(json['id']),
      themeName: serializer.fromJson<String>(json['themeName']),
      fontSize: serializer.fromJson<double>(json['fontSize']),
      lineHeight: serializer.fromJson<double>(json['lineHeight']),
      fontFamily: serializer.fromJson<String>(json['fontFamily']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themeName': serializer.toJson<String>(themeName),
      'fontSize': serializer.toJson<double>(fontSize),
      'lineHeight': serializer.toJson<double>(lineHeight),
      'fontFamily': serializer.toJson<String>(fontFamily),
    };
  }

  ReaderSettingEntity copyWith({
    int? id,
    String? themeName,
    double? fontSize,
    double? lineHeight,
    String? fontFamily,
  }) => ReaderSettingEntity(
    id: id ?? this.id,
    themeName: themeName ?? this.themeName,
    fontSize: fontSize ?? this.fontSize,
    lineHeight: lineHeight ?? this.lineHeight,
    fontFamily: fontFamily ?? this.fontFamily,
  );
  ReaderSettingEntity copyWithCompanion(ReaderSettingsTableCompanion data) {
    return ReaderSettingEntity(
      id: data.id.present ? data.id.value : this.id,
      themeName: data.themeName.present ? data.themeName.value : this.themeName,
      fontSize: data.fontSize.present ? data.fontSize.value : this.fontSize,
      lineHeight: data.lineHeight.present
          ? data.lineHeight.value
          : this.lineHeight,
      fontFamily: data.fontFamily.present
          ? data.fontFamily.value
          : this.fontFamily,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReaderSettingEntity(')
          ..write('id: $id, ')
          ..write('themeName: $themeName, ')
          ..write('fontSize: $fontSize, ')
          ..write('lineHeight: $lineHeight, ')
          ..write('fontFamily: $fontFamily')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, themeName, fontSize, lineHeight, fontFamily);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReaderSettingEntity &&
          other.id == this.id &&
          other.themeName == this.themeName &&
          other.fontSize == this.fontSize &&
          other.lineHeight == this.lineHeight &&
          other.fontFamily == this.fontFamily);
}

class ReaderSettingsTableCompanion
    extends UpdateCompanion<ReaderSettingEntity> {
  final Value<int> id;
  final Value<String> themeName;
  final Value<double> fontSize;
  final Value<double> lineHeight;
  final Value<String> fontFamily;
  const ReaderSettingsTableCompanion({
    this.id = const Value.absent(),
    this.themeName = const Value.absent(),
    this.fontSize = const Value.absent(),
    this.lineHeight = const Value.absent(),
    this.fontFamily = const Value.absent(),
  });
  ReaderSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.themeName = const Value.absent(),
    this.fontSize = const Value.absent(),
    this.lineHeight = const Value.absent(),
    this.fontFamily = const Value.absent(),
  });
  static Insertable<ReaderSettingEntity> custom({
    Expression<int>? id,
    Expression<String>? themeName,
    Expression<double>? fontSize,
    Expression<double>? lineHeight,
    Expression<String>? fontFamily,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeName != null) 'theme_name': themeName,
      if (fontSize != null) 'font_size': fontSize,
      if (lineHeight != null) 'line_height': lineHeight,
      if (fontFamily != null) 'font_family': fontFamily,
    });
  }

  ReaderSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? themeName,
    Value<double>? fontSize,
    Value<double>? lineHeight,
    Value<String>? fontFamily,
  }) {
    return ReaderSettingsTableCompanion(
      id: id ?? this.id,
      themeName: themeName ?? this.themeName,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themeName.present) {
      map['theme_name'] = Variable<String>(themeName.value);
    }
    if (fontSize.present) {
      map['font_size'] = Variable<double>(fontSize.value);
    }
    if (lineHeight.present) {
      map['line_height'] = Variable<double>(lineHeight.value);
    }
    if (fontFamily.present) {
      map['font_family'] = Variable<String>(fontFamily.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReaderSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('themeName: $themeName, ')
          ..write('fontSize: $fontSize, ')
          ..write('lineHeight: $lineHeight, ')
          ..write('fontFamily: $fontFamily')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTableTable extends BookmarksTable
    with TableInfo<$BookmarksTableTable, BookmarkEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _readerModeMeta = const VerificationMeta(
    'readerMode',
  );
  @override
  late final GeneratedColumn<String> readerMode = GeneratedColumn<String>(
    'reader_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationLabelMeta = const VerificationMeta(
    'locationLabel',
  );
  @override
  late final GeneratedColumn<String> locationLabel = GeneratedColumn<String>(
    'location_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _excerptMeta = const VerificationMeta(
    'excerpt',
  );
  @override
  late final GeneratedColumn<String> excerpt = GeneratedColumn<String>(
    'excerpt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    readerMode,
    locationId,
    locationLabel,
    excerpt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookmarkEntity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('reader_mode')) {
      context.handle(
        _readerModeMeta,
        readerMode.isAcceptableOrUnknown(data['reader_mode']!, _readerModeMeta),
      );
    } else if (isInserting) {
      context.missing(_readerModeMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('location_label')) {
      context.handle(
        _locationLabelMeta,
        locationLabel.isAcceptableOrUnknown(
          data['location_label']!,
          _locationLabelMeta,
        ),
      );
    }
    if (data.containsKey('excerpt')) {
      context.handle(
        _excerptMeta,
        excerpt.isAcceptableOrUnknown(data['excerpt']!, _excerptMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookmarkEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkEntity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      readerMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reader_mode'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      locationLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_label'],
      ),
      excerpt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}excerpt'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BookmarksTableTable createAlias(String alias) {
    return $BookmarksTableTable(attachedDatabase, alias);
  }
}

class BookmarkEntity extends DataClass implements Insertable<BookmarkEntity> {
  final String id;
  final String bookId;
  final String readerMode;
  final String locationId;
  final String? locationLabel;
  final String? excerpt;
  final DateTime createdAt;
  const BookmarkEntity({
    required this.id,
    required this.bookId,
    required this.readerMode,
    required this.locationId,
    this.locationLabel,
    this.excerpt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    map['reader_mode'] = Variable<String>(readerMode);
    map['location_id'] = Variable<String>(locationId);
    if (!nullToAbsent || locationLabel != null) {
      map['location_label'] = Variable<String>(locationLabel);
    }
    if (!nullToAbsent || excerpt != null) {
      map['excerpt'] = Variable<String>(excerpt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksTableCompanion toCompanion(bool nullToAbsent) {
    return BookmarksTableCompanion(
      id: Value(id),
      bookId: Value(bookId),
      readerMode: Value(readerMode),
      locationId: Value(locationId),
      locationLabel: locationLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(locationLabel),
      excerpt: excerpt == null && nullToAbsent
          ? const Value.absent()
          : Value(excerpt),
      createdAt: Value(createdAt),
    );
  }

  factory BookmarkEntity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkEntity(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      readerMode: serializer.fromJson<String>(json['readerMode']),
      locationId: serializer.fromJson<String>(json['locationId']),
      locationLabel: serializer.fromJson<String?>(json['locationLabel']),
      excerpt: serializer.fromJson<String?>(json['excerpt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'readerMode': serializer.toJson<String>(readerMode),
      'locationId': serializer.toJson<String>(locationId),
      'locationLabel': serializer.toJson<String?>(locationLabel),
      'excerpt': serializer.toJson<String?>(excerpt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BookmarkEntity copyWith({
    String? id,
    String? bookId,
    String? readerMode,
    String? locationId,
    Value<String?> locationLabel = const Value.absent(),
    Value<String?> excerpt = const Value.absent(),
    DateTime? createdAt,
  }) => BookmarkEntity(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    readerMode: readerMode ?? this.readerMode,
    locationId: locationId ?? this.locationId,
    locationLabel: locationLabel.present
        ? locationLabel.value
        : this.locationLabel,
    excerpt: excerpt.present ? excerpt.value : this.excerpt,
    createdAt: createdAt ?? this.createdAt,
  );
  BookmarkEntity copyWithCompanion(BookmarksTableCompanion data) {
    return BookmarkEntity(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      readerMode: data.readerMode.present
          ? data.readerMode.value
          : this.readerMode,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      locationLabel: data.locationLabel.present
          ? data.locationLabel.value
          : this.locationLabel,
      excerpt: data.excerpt.present ? data.excerpt.value : this.excerpt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkEntity(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('readerMode: $readerMode, ')
          ..write('locationId: $locationId, ')
          ..write('locationLabel: $locationLabel, ')
          ..write('excerpt: $excerpt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    readerMode,
    locationId,
    locationLabel,
    excerpt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkEntity &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.readerMode == this.readerMode &&
          other.locationId == this.locationId &&
          other.locationLabel == this.locationLabel &&
          other.excerpt == this.excerpt &&
          other.createdAt == this.createdAt);
}

class BookmarksTableCompanion extends UpdateCompanion<BookmarkEntity> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<String> readerMode;
  final Value<String> locationId;
  final Value<String?> locationLabel;
  final Value<String?> excerpt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BookmarksTableCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.readerMode = const Value.absent(),
    this.locationId = const Value.absent(),
    this.locationLabel = const Value.absent(),
    this.excerpt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookmarksTableCompanion.insert({
    required String id,
    required String bookId,
    required String readerMode,
    required String locationId,
    this.locationLabel = const Value.absent(),
    this.excerpt = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bookId = Value(bookId),
       readerMode = Value(readerMode),
       locationId = Value(locationId),
       createdAt = Value(createdAt);
  static Insertable<BookmarkEntity> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<String>? readerMode,
    Expression<String>? locationId,
    Expression<String>? locationLabel,
    Expression<String>? excerpt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (readerMode != null) 'reader_mode': readerMode,
      if (locationId != null) 'location_id': locationId,
      if (locationLabel != null) 'location_label': locationLabel,
      if (excerpt != null) 'excerpt': excerpt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookmarksTableCompanion copyWith({
    Value<String>? id,
    Value<String>? bookId,
    Value<String>? readerMode,
    Value<String>? locationId,
    Value<String?>? locationLabel,
    Value<String?>? excerpt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return BookmarksTableCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      readerMode: readerMode ?? this.readerMode,
      locationId: locationId ?? this.locationId,
      locationLabel: locationLabel ?? this.locationLabel,
      excerpt: excerpt ?? this.excerpt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (readerMode.present) {
      map['reader_mode'] = Variable<String>(readerMode.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (locationLabel.present) {
      map['location_label'] = Variable<String>(locationLabel.value);
    }
    if (excerpt.present) {
      map['excerpt'] = Variable<String>(excerpt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksTableCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('readerMode: $readerMode, ')
          ..write('locationId: $locationId, ')
          ..write('locationLabel: $locationLabel, ')
          ..write('excerpt: $excerpt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BooksTableTable booksTable = $BooksTableTable(this);
  late final $DocumentJobsTableTable documentJobsTable =
      $DocumentJobsTableTable(this);
  late final $ReaderSettingsTableTable readerSettingsTable =
      $ReaderSettingsTableTable(this);
  late final $BookmarksTableTable bookmarksTable = $BookmarksTableTable(this);
  late final BooksDao booksDao = BooksDao(this as AppDatabase);
  late final ReaderSettingsDao readerSettingsDao = ReaderSettingsDao(
    this as AppDatabase,
  );
  late final BookmarksDao bookmarksDao = BookmarksDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    booksTable,
    documentJobsTable,
    readerSettingsTable,
    bookmarksTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('document_jobs_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bookmarks_table', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$BooksTableTableCreateCompanionBuilder = BooksTableCompanion Function({
  required String id,
  required String title,
  required String originalFileName,
  required String originalRelativePath,
  required int fileSizeBytes,
  Value<String?> contentHash,
  Value<int?> pageCount,
  Value<String?> languageCode,
  required DateTime importedAt,
  required DateTime updatedAt,
  Value<DateTime?> lastOpenedAt,
  Value<double> readingProgress,
  Value<bool> isFavorite,
  Value<String> processingStatus,
  Value<String?> processingError,
  Value<String?> coverRelativePath,
  Value<String> preferredReadingMode,
  Value<String?> reflowPositionNodeId,
  Value<int> originalPdfPage,
  Value<int> rowid,
});
typedef $$BooksTableTableUpdateCompanionBuilder = BooksTableCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> originalFileName,
  Value<String> originalRelativePath,
  Value<int> fileSizeBytes,
  Value<String?> contentHash,
  Value<int?> pageCount,
  Value<String?> languageCode,
  Value<DateTime> importedAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastOpenedAt,
  Value<double> readingProgress,
  Value<bool> isFavorite,
  Value<String> processingStatus,
  Value<String?> processingError,
  Value<String?> coverRelativePath,
  Value<String> preferredReadingMode,
  Value<String?> reflowPositionNodeId,
  Value<int> originalPdfPage,
  Value<int> rowid,
});

final class $$BooksTableTableReferences
    extends BaseReferences<_$AppDatabase, $BooksTableTable, BookEntity> {
  $$BooksTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DocumentJobsTableTable, List<DocumentJobEntity>>
  _documentJobsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.documentJobsTable,
        aliasName: 'books_table__id__document_jobs_table__book_id',
      );

  $$DocumentJobsTableTableProcessedTableManager get documentJobsTableRefs {
    final manager = $$DocumentJobsTableTableTableManager(
      $_db,
      $_db.documentJobsTable,
    ).filter((f) => f.bookId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _documentJobsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BookmarksTableTable, List<BookmarkEntity>>
  _bookmarksTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bookmarksTable,
    aliasName: 'books_table__id__bookmarks_table__book_id',
  );

  $$BookmarksTableTableProcessedTableManager get bookmarksTableRefs {
    final manager = $$BookmarksTableTableTableManager(
      $_db,
      $_db.bookmarksTable,
    ).filter((f) => f.bookId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookmarksTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BooksTableTableFilterComposer
    extends Composer<_$AppDatabase, $BooksTableTable> {
  $$BooksTableTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalFileName => $composableBuilder(
    column: $table.originalFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalRelativePath => $composableBuilder(
    column: $table.originalRelativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get readingProgress => $composableBuilder(
    column: $table.readingProgress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get processingError => $composableBuilder(
    column: $table.processingError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverRelativePath => $composableBuilder(
    column: $table.coverRelativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredReadingMode => $composableBuilder(
    column: $table.preferredReadingMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reflowPositionNodeId => $composableBuilder(
    column: $table.reflowPositionNodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalPdfPage => $composableBuilder(
    column: $table.originalPdfPage,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> documentJobsTableRefs(
    Expression<bool> Function($$DocumentJobsTableTableFilterComposer f) f,
  ) {
    final $$DocumentJobsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentJobsTable,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentJobsTableTableFilterComposer(
            $db: $db,
            $table: $db.documentJobsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bookmarksTableRefs(
    Expression<bool> Function($$BookmarksTableTableFilterComposer f) f,
  ) {
    final $$BookmarksTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarksTable,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableTableFilterComposer(
            $db: $db,
            $table: $db.bookmarksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BooksTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BooksTableTable> {
  $$BooksTableTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalFileName => $composableBuilder(
    column: $table.originalFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalRelativePath => $composableBuilder(
    column: $table.originalRelativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get readingProgress => $composableBuilder(
    column: $table.readingProgress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processingError => $composableBuilder(
    column: $table.processingError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverRelativePath => $composableBuilder(
    column: $table.coverRelativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredReadingMode => $composableBuilder(
    column: $table.preferredReadingMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reflowPositionNodeId => $composableBuilder(
    column: $table.reflowPositionNodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalPdfPage => $composableBuilder(
    column: $table.originalPdfPage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BooksTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BooksTableTable> {
  $$BooksTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get originalFileName => $composableBuilder(
    column: $table.originalFileName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalRelativePath => $composableBuilder(
    column: $table.originalRelativePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get readingProgress => $composableBuilder(
    column: $table.readingProgress,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get processingError => $composableBuilder(
    column: $table.processingError,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverRelativePath => $composableBuilder(
    column: $table.coverRelativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredReadingMode => $composableBuilder(
    column: $table.preferredReadingMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reflowPositionNodeId => $composableBuilder(
    column: $table.reflowPositionNodeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get originalPdfPage => $composableBuilder(
    column: $table.originalPdfPage,
    builder: (column) => column,
  );

  Expression<T> documentJobsTableRefs<T extends Object>(
    Expression<T> Function($$DocumentJobsTableTableAnnotationComposer a) f,
  ) {
    final $$DocumentJobsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.documentJobsTable,
          getReferencedColumn: (t) => t.bookId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DocumentJobsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.documentJobsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> bookmarksTableRefs<T extends Object>(
    Expression<T> Function($$BookmarksTableTableAnnotationComposer a) f,
  ) {
    final $$BookmarksTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarksTable,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableTableAnnotationComposer(
            $db: $db,
            $table: $db.bookmarksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BooksTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BooksTableTable,
          BookEntity,
          $$BooksTableTableFilterComposer,
          $$BooksTableTableOrderingComposer,
          $$BooksTableTableAnnotationComposer,
          $$BooksTableTableCreateCompanionBuilder,
          $$BooksTableTableUpdateCompanionBuilder,
          (BookEntity, $$BooksTableTableReferences),
          BookEntity,
          PrefetchHooks Function({
            bool documentJobsTableRefs,
            bool bookmarksTableRefs,
          })
        > {
  $$BooksTableTableTableManager(_$AppDatabase db, $BooksTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BooksTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BooksTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BooksTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> originalFileName = const Value.absent(),
                Value<String> originalRelativePath = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<String?> languageCode = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<double> readingProgress = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String> processingStatus = const Value.absent(),
                Value<String?> processingError = const Value.absent(),
                Value<String?> coverRelativePath = const Value.absent(),
                Value<String> preferredReadingMode = const Value.absent(),
                Value<String?> reflowPositionNodeId = const Value.absent(),
                Value<int> originalPdfPage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BooksTableCompanion(
                id: id,
                title: title,
                originalFileName: originalFileName,
                originalRelativePath: originalRelativePath,
                fileSizeBytes: fileSizeBytes,
                contentHash: contentHash,
                pageCount: pageCount,
                languageCode: languageCode,
                importedAt: importedAt,
                updatedAt: updatedAt,
                lastOpenedAt: lastOpenedAt,
                readingProgress: readingProgress,
                isFavorite: isFavorite,
                processingStatus: processingStatus,
                processingError: processingError,
                coverRelativePath: coverRelativePath,
                preferredReadingMode: preferredReadingMode,
                reflowPositionNodeId: reflowPositionNodeId,
                originalPdfPage: originalPdfPage,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String originalFileName,
                required String originalRelativePath,
                required int fileSizeBytes,
                Value<String?> contentHash = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<String?> languageCode = const Value.absent(),
                required DateTime importedAt,
                required DateTime updatedAt,
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<double> readingProgress = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String> processingStatus = const Value.absent(),
                Value<String?> processingError = const Value.absent(),
                Value<String?> coverRelativePath = const Value.absent(),
                Value<String> preferredReadingMode = const Value.absent(),
                Value<String?> reflowPositionNodeId = const Value.absent(),
                Value<int> originalPdfPage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BooksTableCompanion.insert(
                id: id,
                title: title,
                originalFileName: originalFileName,
                originalRelativePath: originalRelativePath,
                fileSizeBytes: fileSizeBytes,
                contentHash: contentHash,
                pageCount: pageCount,
                languageCode: languageCode,
                importedAt: importedAt,
                updatedAt: updatedAt,
                lastOpenedAt: lastOpenedAt,
                readingProgress: readingProgress,
                isFavorite: isFavorite,
                processingStatus: processingStatus,
                processingError: processingError,
                coverRelativePath: coverRelativePath,
                preferredReadingMode: preferredReadingMode,
                reflowPositionNodeId: reflowPositionNodeId,
                originalPdfPage: originalPdfPage,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BooksTableTable, BookEntity>(table),
                  $$BooksTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({documentJobsTableRefs = false, bookmarksTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (documentJobsTableRefs) db.documentJobsTable,
                    if (bookmarksTableRefs) db.bookmarksTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (documentJobsTableRefs)
                        await $_getPrefetchedData<
                          BookEntity,
                          $BooksTableTable,
                          DocumentJobEntity
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableTableReferences
                              ._documentJobsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableTableReferences(
                                db,
                                table,
                                p0,
                              ).documentJobsTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (bookmarksTableRefs)
                        await $_getPrefetchedData<
                          BookEntity,
                          $BooksTableTable,
                          BookmarkEntity
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableTableReferences
                              ._bookmarksTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableTableReferences(
                                db,
                                table,
                                p0,
                              ).bookmarksTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BooksTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BooksTableTable,
      BookEntity,
      $$BooksTableTableFilterComposer,
      $$BooksTableTableOrderingComposer,
      $$BooksTableTableAnnotationComposer,
      $$BooksTableTableCreateCompanionBuilder,
      $$BooksTableTableUpdateCompanionBuilder,
      (BookEntity, $$BooksTableTableReferences),
      BookEntity,
      PrefetchHooks Function({
        bool documentJobsTableRefs,
        bool bookmarksTableRefs,
      })
    >;
typedef $$DocumentJobsTableTableCreateCompanionBuilder =
    DocumentJobsTableCompanion Function({
      required String id,
      required String bookId,
      required String jobType,
      required String jobStatus,
      Value<double> progressValue,
      Value<String?> currentStage,
      Value<String?> lastSuccessfulCheckpoint,
      Value<int> attemptCount,
      Value<String?> safeErrorCode,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$DocumentJobsTableTableUpdateCompanionBuilder =
    DocumentJobsTableCompanion Function({
      Value<String> id,
      Value<String> bookId,
      Value<String> jobType,
      Value<String> jobStatus,
      Value<double> progressValue,
      Value<String?> currentStage,
      Value<String?> lastSuccessfulCheckpoint,
      Value<int> attemptCount,
      Value<String?> safeErrorCode,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$DocumentJobsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DocumentJobsTableTable,
          DocumentJobEntity
        > {
  $$DocumentJobsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BooksTableTable _bookIdTable(_$AppDatabase db) => db.booksTable
      .createAlias('document_jobs_table__book_id__books_table__id');

  $$BooksTableTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<String>('book_id')!;

    final manager = $$BooksTableTableTableManager(
      $_db,
      $_db.booksTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DocumentJobsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentJobsTableTable> {
  $$DocumentJobsTableTableFilterComposer({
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

  ColumnFilters<String> get jobType => $composableBuilder(
    column: $table.jobType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jobStatus => $composableBuilder(
    column: $table.jobStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progressValue => $composableBuilder(
    column: $table.progressValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentStage => $composableBuilder(
    column: $table.currentStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSuccessfulCheckpoint => $composableBuilder(
    column: $table.lastSuccessfulCheckpoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get safeErrorCode => $composableBuilder(
    column: $table.safeErrorCode,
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

  $$BooksTableTableFilterComposer get bookId {
    final $$BooksTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.booksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableTableFilterComposer(
            $db: $db,
            $table: $db.booksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentJobsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentJobsTableTable> {
  $$DocumentJobsTableTableOrderingComposer({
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

  ColumnOrderings<String> get jobType => $composableBuilder(
    column: $table.jobType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jobStatus => $composableBuilder(
    column: $table.jobStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progressValue => $composableBuilder(
    column: $table.progressValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentStage => $composableBuilder(
    column: $table.currentStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSuccessfulCheckpoint => $composableBuilder(
    column: $table.lastSuccessfulCheckpoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get safeErrorCode => $composableBuilder(
    column: $table.safeErrorCode,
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

  $$BooksTableTableOrderingComposer get bookId {
    final $$BooksTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.booksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableTableOrderingComposer(
            $db: $db,
            $table: $db.booksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentJobsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentJobsTableTable> {
  $$DocumentJobsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get jobType =>
      $composableBuilder(column: $table.jobType, builder: (column) => column);

  GeneratedColumn<String> get jobStatus =>
      $composableBuilder(column: $table.jobStatus, builder: (column) => column);

  GeneratedColumn<double> get progressValue => $composableBuilder(
    column: $table.progressValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentStage => $composableBuilder(
    column: $table.currentStage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastSuccessfulCheckpoint => $composableBuilder(
    column: $table.lastSuccessfulCheckpoint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get safeErrorCode => $composableBuilder(
    column: $table.safeErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BooksTableTableAnnotationComposer get bookId {
    final $$BooksTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.booksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableTableAnnotationComposer(
            $db: $db,
            $table: $db.booksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentJobsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentJobsTableTable,
          DocumentJobEntity,
          $$DocumentJobsTableTableFilterComposer,
          $$DocumentJobsTableTableOrderingComposer,
          $$DocumentJobsTableTableAnnotationComposer,
          $$DocumentJobsTableTableCreateCompanionBuilder,
          $$DocumentJobsTableTableUpdateCompanionBuilder,
          (DocumentJobEntity, $$DocumentJobsTableTableReferences),
          DocumentJobEntity,
          PrefetchHooks Function({bool bookId})
        > {
  $$DocumentJobsTableTableTableManager(
    _$AppDatabase db,
    $DocumentJobsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentJobsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentJobsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentJobsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<String> jobType = const Value.absent(),
                Value<String> jobStatus = const Value.absent(),
                Value<double> progressValue = const Value.absent(),
                Value<String?> currentStage = const Value.absent(),
                Value<String?> lastSuccessfulCheckpoint = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<String?> safeErrorCode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentJobsTableCompanion(
                id: id,
                bookId: bookId,
                jobType: jobType,
                jobStatus: jobStatus,
                progressValue: progressValue,
                currentStage: currentStage,
                lastSuccessfulCheckpoint: lastSuccessfulCheckpoint,
                attemptCount: attemptCount,
                safeErrorCode: safeErrorCode,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bookId,
                required String jobType,
                required String jobStatus,
                Value<double> progressValue = const Value.absent(),
                Value<String?> currentStage = const Value.absent(),
                Value<String?> lastSuccessfulCheckpoint = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<String?> safeErrorCode = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DocumentJobsTableCompanion.insert(
                id: id,
                bookId: bookId,
                jobType: jobType,
                jobStatus: jobStatus,
                progressValue: progressValue,
                currentStage: currentStage,
                lastSuccessfulCheckpoint: lastSuccessfulCheckpoint,
                attemptCount: attemptCount,
                safeErrorCode: safeErrorCode,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentJobsTableTable, DocumentJobEntity>(
                    table,
                  ),
                  $$DocumentJobsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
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
                    if (bookId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bookId,
                        referencedTable: $$DocumentJobsTableTableReferences
                            ._bookIdTable(db),
                        referencedColumn: $$DocumentJobsTableTableReferences
                            ._bookIdTable(db)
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

typedef $$DocumentJobsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentJobsTableTable,
      DocumentJobEntity,
      $$DocumentJobsTableTableFilterComposer,
      $$DocumentJobsTableTableOrderingComposer,
      $$DocumentJobsTableTableAnnotationComposer,
      $$DocumentJobsTableTableCreateCompanionBuilder,
      $$DocumentJobsTableTableUpdateCompanionBuilder,
      (DocumentJobEntity, $$DocumentJobsTableTableReferences),
      DocumentJobEntity,
      PrefetchHooks Function({bool bookId})
    >;
typedef $$ReaderSettingsTableTableCreateCompanionBuilder =
    ReaderSettingsTableCompanion Function({
      Value<int> id,
      Value<String> themeName,
      Value<double> fontSize,
      Value<double> lineHeight,
      Value<String> fontFamily,
    });
typedef $$ReaderSettingsTableTableUpdateCompanionBuilder =
    ReaderSettingsTableCompanion Function({
      Value<int> id,
      Value<String> themeName,
      Value<double> fontSize,
      Value<double> lineHeight,
      Value<String> fontFamily,
    });

class $$ReaderSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ReaderSettingsTableTable> {
  $$ReaderSettingsTableTableFilterComposer({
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

  ColumnFilters<String> get themeName => $composableBuilder(
    column: $table.themeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fontSize => $composableBuilder(
    column: $table.fontSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lineHeight => $composableBuilder(
    column: $table.lineHeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fontFamily => $composableBuilder(
    column: $table.fontFamily,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReaderSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ReaderSettingsTableTable> {
  $$ReaderSettingsTableTableOrderingComposer({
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

  ColumnOrderings<String> get themeName => $composableBuilder(
    column: $table.themeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fontSize => $composableBuilder(
    column: $table.fontSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lineHeight => $composableBuilder(
    column: $table.lineHeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fontFamily => $composableBuilder(
    column: $table.fontFamily,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReaderSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReaderSettingsTableTable> {
  $$ReaderSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get themeName =>
      $composableBuilder(column: $table.themeName, builder: (column) => column);

  GeneratedColumn<double> get fontSize =>
      $composableBuilder(column: $table.fontSize, builder: (column) => column);

  GeneratedColumn<double> get lineHeight => $composableBuilder(
    column: $table.lineHeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fontFamily => $composableBuilder(
    column: $table.fontFamily,
    builder: (column) => column,
  );
}

class $$ReaderSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReaderSettingsTableTable,
          ReaderSettingEntity,
          $$ReaderSettingsTableTableFilterComposer,
          $$ReaderSettingsTableTableOrderingComposer,
          $$ReaderSettingsTableTableAnnotationComposer,
          $$ReaderSettingsTableTableCreateCompanionBuilder,
          $$ReaderSettingsTableTableUpdateCompanionBuilder,
          (
            ReaderSettingEntity,
            BaseReferences<
              _$AppDatabase,
              $ReaderSettingsTableTable,
              ReaderSettingEntity
            >,
          ),
          ReaderSettingEntity,
          PrefetchHooks Function()
        > {
  $$ReaderSettingsTableTableTableManager(
    _$AppDatabase db,
    $ReaderSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReaderSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReaderSettingsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReaderSettingsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeName = const Value.absent(),
                Value<double> fontSize = const Value.absent(),
                Value<double> lineHeight = const Value.absent(),
                Value<String> fontFamily = const Value.absent(),
              }) => ReaderSettingsTableCompanion(
                id: id,
                themeName: themeName,
                fontSize: fontSize,
                lineHeight: lineHeight,
                fontFamily: fontFamily,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeName = const Value.absent(),
                Value<double> fontSize = const Value.absent(),
                Value<double> lineHeight = const Value.absent(),
                Value<String> fontFamily = const Value.absent(),
              }) => ReaderSettingsTableCompanion.insert(
                id: id,
                themeName: themeName,
                fontSize: fontSize,
                lineHeight: lineHeight,
                fontFamily: fontFamily,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReaderSettingsTableTable, ReaderSettingEntity>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ReaderSettingsTableTable,
                    ReaderSettingEntity
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReaderSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReaderSettingsTableTable,
      ReaderSettingEntity,
      $$ReaderSettingsTableTableFilterComposer,
      $$ReaderSettingsTableTableOrderingComposer,
      $$ReaderSettingsTableTableAnnotationComposer,
      $$ReaderSettingsTableTableCreateCompanionBuilder,
      $$ReaderSettingsTableTableUpdateCompanionBuilder,
      (
        ReaderSettingEntity,
        BaseReferences<
          _$AppDatabase,
          $ReaderSettingsTableTable,
          ReaderSettingEntity
        >,
      ),
      ReaderSettingEntity,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableTableCreateCompanionBuilder =
    BookmarksTableCompanion Function({
      required String id,
      required String bookId,
      required String readerMode,
      required String locationId,
      Value<String?> locationLabel,
      Value<String?> excerpt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$BookmarksTableTableUpdateCompanionBuilder =
    BookmarksTableCompanion Function({
      Value<String> id,
      Value<String> bookId,
      Value<String> readerMode,
      Value<String> locationId,
      Value<String?> locationLabel,
      Value<String?> excerpt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$BookmarksTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $BookmarksTableTable, BookmarkEntity> {
  $$BookmarksTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BooksTableTable _bookIdTable(_$AppDatabase db) =>
      db.booksTable.createAlias('bookmarks_table__book_id__books_table__id');

  $$BooksTableTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<String>('book_id')!;

    final manager = $$BooksTableTableTableManager(
      $_db,
      $_db.booksTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookmarksTableTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTableTable> {
  $$BookmarksTableTableFilterComposer({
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

  ColumnFilters<String> get readerMode => $composableBuilder(
    column: $table.readerMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get excerpt => $composableBuilder(
    column: $table.excerpt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableTableFilterComposer get bookId {
    final $$BooksTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.booksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableTableFilterComposer(
            $db: $db,
            $table: $db.booksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTableTable> {
  $$BookmarksTableTableOrderingComposer({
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

  ColumnOrderings<String> get readerMode => $composableBuilder(
    column: $table.readerMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get excerpt => $composableBuilder(
    column: $table.excerpt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableTableOrderingComposer get bookId {
    final $$BooksTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.booksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableTableOrderingComposer(
            $db: $db,
            $table: $db.booksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTableTable> {
  $$BookmarksTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get readerMode => $composableBuilder(
    column: $table.readerMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get excerpt =>
      $composableBuilder(column: $table.excerpt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BooksTableTableAnnotationComposer get bookId {
    final $$BooksTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.booksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableTableAnnotationComposer(
            $db: $db,
            $table: $db.booksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTableTable,
          BookmarkEntity,
          $$BookmarksTableTableFilterComposer,
          $$BookmarksTableTableOrderingComposer,
          $$BookmarksTableTableAnnotationComposer,
          $$BookmarksTableTableCreateCompanionBuilder,
          $$BookmarksTableTableUpdateCompanionBuilder,
          (BookmarkEntity, $$BookmarksTableTableReferences),
          BookmarkEntity,
          PrefetchHooks Function({bool bookId})
        > {
  $$BookmarksTableTableTableManager(
    _$AppDatabase db,
    $BookmarksTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<String> readerMode = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String?> locationLabel = const Value.absent(),
                Value<String?> excerpt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookmarksTableCompanion(
                id: id,
                bookId: bookId,
                readerMode: readerMode,
                locationId: locationId,
                locationLabel: locationLabel,
                excerpt: excerpt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bookId,
                required String readerMode,
                required String locationId,
                Value<String?> locationLabel = const Value.absent(),
                Value<String?> excerpt = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => BookmarksTableCompanion.insert(
                id: id,
                bookId: bookId,
                readerMode: readerMode,
                locationId: locationId,
                locationLabel: locationLabel,
                excerpt: excerpt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTableTable, BookmarkEntity>(table),
                  $$BookmarksTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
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
                    if (bookId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bookId,
                        referencedTable: $$BookmarksTableTableReferences
                            ._bookIdTable(db),
                        referencedColumn: $$BookmarksTableTableReferences
                            ._bookIdTable(db)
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

typedef $$BookmarksTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTableTable,
      BookmarkEntity,
      $$BookmarksTableTableFilterComposer,
      $$BookmarksTableTableOrderingComposer,
      $$BookmarksTableTableAnnotationComposer,
      $$BookmarksTableTableCreateCompanionBuilder,
      $$BookmarksTableTableUpdateCompanionBuilder,
      (BookmarkEntity, $$BookmarksTableTableReferences),
      BookmarkEntity,
      PrefetchHooks Function({bool bookId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BooksTableTableTableManager get booksTable =>
      $$BooksTableTableTableManager(_db, _db.booksTable);
  $$DocumentJobsTableTableTableManager get documentJobsTable =>
      $$DocumentJobsTableTableTableManager(_db, _db.documentJobsTable);
  $$ReaderSettingsTableTableTableManager get readerSettingsTable =>
      $$ReaderSettingsTableTableTableManager(_db, _db.readerSettingsTable);
  $$BookmarksTableTableTableManager get bookmarksTable =>
      $$BookmarksTableTableTableManager(_db, _db.bookmarksTable);
}
