import 'document_node.dart';

class Chapter {
  final String id;
  final String title;
  final List<DocumentNode> nodes;
  final int? startPage;
  final int? endPage;
  final int? hierarchyLevel;

  const Chapter({
    required this.id,
    required this.title,
    required this.nodes,
    this.startPage,
    this.endPage,
    this.hierarchyLevel,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'nodes': nodes.map((n) => n.toJson()).toList(),
    'startPage': startPage,
    'endPage': endPage,
    'hierarchyLevel': hierarchyLevel,
  };

  factory Chapter.fromJson(Map<String, dynamic> json) {
    final nodesJson = json['nodes'] as List<dynamic>? ?? [];
    return Chapter(
      id: json['id'] as String,
      title: json['title'] as String,
      nodes: nodesJson
          .map((n) => DocumentNode.fromJson(n as Map<String, dynamic>))
          .toList(),
      startPage: json['startPage'] as int?,
      endPage: json['endPage'] as int?,
      hierarchyLevel: json['hierarchyLevel'] as int?,
    );
  }
}

class DocumentMetadata {
  final int schemaVersion;
  final String bookId;
  final String title;
  final String? languageCode;
  final int? originalPageCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DocumentMetadata({
    required this.schemaVersion,
    required this.bookId,
    required this.title,
    this.languageCode,
    this.originalPageCount,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'bookId': bookId,
    'title': title,
    'languageCode': languageCode,
    'originalPageCount': originalPageCount,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory DocumentMetadata.fromJson(Map<String, dynamic> json) {
    return DocumentMetadata(
      schemaVersion: json['schemaVersion'] as int,
      bookId: json['bookId'] as String,
      title: json['title'] as String,
      languageCode: json['languageCode'] as String?,
      originalPageCount: json['originalPageCount'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

class DocumentModel {
  final DocumentMetadata metadata;
  final List<Chapter> chapters;

  const DocumentModel({required this.metadata, required this.chapters});

  Map<String, dynamic> toJson() => {
    'metadata': metadata.toJson(),
    'chapters': chapters.map((c) => c.toJson()).toList(),
  };

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    final chaptersJson = json['chapters'] as List<dynamic>? ?? [];
    return DocumentModel(
      metadata: DocumentMetadata.fromJson(
        json['metadata'] as Map<String, dynamic>,
      ),
      chapters: chaptersJson
          .map((c) => Chapter.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }
}
