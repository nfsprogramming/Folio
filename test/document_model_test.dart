import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/library/domain/document_node.dart';
import 'package:folio/features/library/domain/document_model.dart';

void main() {
  group('DocumentNode serialization tests', () {
    test('ParagraphNode serializes and deserializes', () {
      final node = ParagraphNode(id: 'p1', text: 'Hello World');
      final jsonMap = node.toJson();
      expect(jsonMap['type'], 'paragraph');

      final reconstructed = DocumentNode.fromJson(jsonMap);
      expect(reconstructed, isA<ParagraphNode>());
      expect((reconstructed as ParagraphNode).text, 'Hello World');
    });

    test('HeadingNode serializes and deserializes', () {
      final node = HeadingNode(id: 'h1', text: 'Title', level: 2);
      final jsonMap = node.toJson();
      expect(jsonMap['type'], 'heading');
      expect(jsonMap['level'], 2);

      final reconstructed = DocumentNode.fromJson(jsonMap);
      expect(reconstructed, isA<HeadingNode>());
      expect((reconstructed as HeadingNode).level, 2);
    });

    test('ImageNode serializes and deserializes', () {
      final node = ImageNode(
        id: 'img1',
        assetPath: 'path/to/img.jpg',
        caption: 'caption',
      );
      final jsonMap = node.toJson();
      expect(jsonMap['type'], 'image');
      expect(jsonMap['assetPath'], 'path/to/img.jpg');

      final reconstructed = DocumentNode.fromJson(jsonMap);
      expect(reconstructed, isA<ImageNode>());
      expect((reconstructed as ImageNode).assetPath, 'path/to/img.jpg');
    });
  });

  group('DocumentModel edge cases', () {
    test('Empty document', () {
      final doc = DocumentModel(
        metadata: DocumentMetadata(
          bookId: 'b1',
          title: 'Empty',
          schemaVersion: 1,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        chapters: [],
      );
      final jsonMap = doc.toJson();
      final reconstructed = DocumentModel.fromJson(jsonMap);
      expect(reconstructed.chapters, isEmpty);
    });

    test('Image only document', () {
      final doc = DocumentModel(
        metadata: DocumentMetadata(
          bookId: 'b2',
          title: 'Images',
          schemaVersion: 1,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        chapters: [
          Chapter(
            id: 'c1',
            title: 'Images',
            nodes: [
              ImageNode(id: 'i1', assetPath: 'a.png'),
              ImageNode(id: 'i2', assetPath: 'b.png'),
            ],
          ),
        ],
      );
      final reconstructed = DocumentModel.fromJson(doc.toJson());
      expect(reconstructed.chapters.first.nodes.length, 2);
      expect(reconstructed.chapters.first.nodes.first, isA<ImageNode>());
    });
  });
}
