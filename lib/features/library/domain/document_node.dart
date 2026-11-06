abstract class DocumentNode {
  final String id;
  final int? sourcePageNumber;

  const DocumentNode({required this.id, this.sourcePageNumber});

  Map<String, dynamic> toJson();

  static DocumentNode fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    switch (type) {
      case 'heading':
        return HeadingNode.fromJson(json);
      case 'paragraph':
        return ParagraphNode.fromJson(json);
      case 'image':
        return ImageNode.fromJson(json);
      case 'table':
        return TableNode.fromJson(json);
      default:
        return UnknownNode.fromJson(json);
    }
  }
}

class HeadingNode extends DocumentNode {
  final String text;
  final int level;

  const HeadingNode({
    required super.id,
    super.sourcePageNumber,
    required this.text,
    required this.level,
  });

  @override
  Map<String, dynamic> toJson() => {
    'type': 'heading',
    'id': id,
    'sourcePageNumber': sourcePageNumber,
    'text': text,
    'level': level,
  };

  factory HeadingNode.fromJson(Map<String, dynamic> json) {
    return HeadingNode(
      id: json['id'] as String,
      sourcePageNumber: json['sourcePageNumber'] as int?,
      text: json['text'] as String,
      level: json['level'] as int,
    );
  }
}

class ParagraphNode extends DocumentNode {
  final String text;

  const ParagraphNode({
    required super.id,
    super.sourcePageNumber,
    required this.text,
  });

  @override
  Map<String, dynamic> toJson() => {
    'type': 'paragraph',
    'id': id,
    'sourcePageNumber': sourcePageNumber,
    'text': text,
  };

  factory ParagraphNode.fromJson(Map<String, dynamic> json) {
    return ParagraphNode(
      id: json['id'] as String,
      sourcePageNumber: json['sourcePageNumber'] as int?,
      text: json['text'] as String,
    );
  }
}

class ImageNode extends DocumentNode {
  final String assetPath;
  final String? caption;

  const ImageNode({
    required super.id,
    super.sourcePageNumber,
    required this.assetPath,
    this.caption,
  });

  @override
  Map<String, dynamic> toJson() => {
    'type': 'image',
    'id': id,
    'sourcePageNumber': sourcePageNumber,
    'assetPath': assetPath,
    'caption': caption,
  };

  factory ImageNode.fromJson(Map<String, dynamic> json) {
    return ImageNode(
      id: json['id'] as String,
      sourcePageNumber: json['sourcePageNumber'] as int?,
      assetPath: json['assetPath'] as String,
      caption: json['caption'] as String?,
    );
  }
}

class TableNode extends DocumentNode {
  final String rawData;

  const TableNode({
    required super.id,
    super.sourcePageNumber,
    required this.rawData,
  });

  @override
  Map<String, dynamic> toJson() => {
    'type': 'table',
    'id': id,
    'sourcePageNumber': sourcePageNumber,
    'rawData': rawData,
  };

  factory TableNode.fromJson(Map<String, dynamic> json) {
    return TableNode(
      id: json['id'] as String,
      sourcePageNumber: json['sourcePageNumber'] as int?,
      rawData: json['rawData'] as String,
    );
  }
}

class UnknownNode extends DocumentNode {
  final Map<String, dynamic> rawJson;

  const UnknownNode({
    required super.id,
    super.sourcePageNumber,
    required this.rawJson,
  });

  @override
  Map<String, dynamic> toJson() => {
    ...rawJson,
    'type': 'unknown',
    'id': id,
    'sourcePageNumber': sourcePageNumber,
  };

  factory UnknownNode.fromJson(Map<String, dynamic> json) {
    return UnknownNode(
      id: json['id'] as String? ?? 'unknown',
      sourcePageNumber: json['sourcePageNumber'] as int?,
      rawJson: json,
    );
  }
}
