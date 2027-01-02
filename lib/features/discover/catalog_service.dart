import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'catalog_ranking.dart';

const _headers = {'User-Agent': 'Folio/1.0 (ebook reader)'};

Future<Map<String, dynamic>> _json(http.Client client, Uri url) async {
  final r = await client.get(url, headers: _headers).timeout(const Duration(seconds: 20));
  if (r.statusCode != 200) throw HttpException('HTTP ${r.statusCode} from ${url.host}');
  return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
}

List<CatalogEntry> parseGutendex(Map<String, dynamic> json) => [
      for (final b in (json['results'] as List? ?? []))
        if ((b['media_type'] ?? 'Text') == 'Text')
          CatalogEntry(
            title: '${b['title']}',
            author: authorName('${(b['authors'] as List?)?.firstOrNull?['name'] ?? ''}'),
            source: 'Project Gutenberg',
            language: '${(b['languages'] as List?)?.firstOrNull ?? 'en'}',
            coverUrl: b['formats']?['image/jpeg'] as String?,
            downloads: [if (b['formats']?['application/epub+zip'] case final String url) url],
            popularity: b['download_count'] as int? ?? 0,
          )
    ];

List<CatalogEntry> parseOpenLibrary(Map<String, dynamic> json) => [
      for (final d in (json['docs'] as List? ?? []))
        CatalogEntry(
          title: '${d['title']}',
          author: '${(d['author_name'] as List?)?.firstOrNull ?? ''}',
          source: 'Open Library',
          language: ((d['language'] as List?)?.contains('eng') ?? true) ? 'en' : '${(d['language'] as List).first}',
          coverUrl: d['cover_i'] == null ? null : 'https://covers.openlibrary.org/b/id/${d['cover_i']}-M.jpg',
          downloads: [
            if ((d['id_project_gutenberg'] as List?)?.firstOrNull case final id?)
              'https://www.gutenberg.org/ebooks/$id.epub3.images'
          ],
          popularity: ((d['edition_count'] as int?) ?? 0) * 10,
        )
    ];

List<CatalogEntry> parseArchive(Map<String, dynamic> json) => [
      for (final d in (json['response']?['docs'] as List? ?? []))
        CatalogEntry(
          title: '${d['title']}',
          author: authorName('${d['creator'] is List ? d['creator'].first : d['creator'] ?? ''}'),
          source: 'Internet Archive',
          coverUrl: 'https://archive.org/services/img/${d['identifier']}',
          downloads: ['archive:${d['identifier']}'],
          popularity: d['downloads'] as int? ?? 0,
        )
    ];

/// Catalog search. Results arrive source by source, so the first one to
/// answer is on screen without waiting for the slowest.
class CatalogSearch {
  final _cache = <String, List<CatalogEntry>>{};
  http.Client? _client;

  /// Everything already fetched, for an instant answer while typing.
  Iterable<CatalogEntry> get known => _cache.values.expand((e) => e);

  void cancel() {
    _client?.close();
    _client = null;
  }

  Stream<({List<CatalogEntry> entries, int pending, int failed})> search(String query) {
    final key = fold(query);
    final out = StreamController<({List<CatalogEntry> entries, int pending, int failed})>();
    if (_cache[key] case final hit?) {
      out.add((entries: hit, pending: 0, failed: 0));
      out.close();
      return out.stream;
    }
    cancel();
    final client = _client = http.Client();
    final sources = <Future<List<CatalogEntry>> Function()>[
      () async => parseOpenLibrary(await _json(
          client,
          Uri.https('openlibrary.org', '/search.json', {
            // The last word may still be half typed.
            'q': query.split(' ').last.length >= 3 ? '$query*' : query,
            'limit': '20',
            'fields': 'title,author_name,cover_i,edition_count,id_project_gutenberg,language',
          }))),
      () async => parseGutendex(await _json(
          client, Uri.https('gutendex.com', '/books/', {'search': query, 'copyright': 'false'}))),
      () async {
        final safe = query.replaceAll(RegExp(r'[^\p{L}\p{N} ]', unicode: true), ' ');
        return parseArchive(await _json(
            client,
            Uri.https('archive.org', '/advancedsearch.php', {
              'q': 'title:($safe) AND mediatype:texts AND format:EPUB AND licenseurl:*creativecommons* '
                  'AND NOT access-restricted-item:true',
              'fl[]': ['identifier', 'title', 'creator', 'downloads'],
              'rows': '10',
              'output': 'json',
            })));
      },
    ];
    final all = <CatalogEntry>[];
    var pending = sources.length, failed = 0;
    for (final source in sources) {
      source().then(all.addAll, onError: (Object _) {
        failed++;
      }).whenComplete(() {
        pending--;
        // Only complete answers are remembered.
        if (pending == 0 && failed == 0) _cache[key] = List.of(all);
        if (!out.isClosed) out.add((entries: List.of(all), pending: pending, failed: failed));
        if (pending == 0) out.close();
      });
    }
    return out.stream;
  }
}

Future<Uri> _resolve(http.Client client, String link) async {
  if (!link.startsWith('archive:')) return Uri.parse(link.replaceFirst('http://', 'https://'));
  final id = link.substring(8);
  final meta = await _json(client, Uri.https('archive.org', '/metadata/$id'));
  final names = [for (final f in meta['files'] as List) f['name'] as String];
  final name = names.firstWhere((n) => n.endsWith('.epub'), orElse: () => names.firstWhere((n) => n.endsWith('.pdf')));
  return Uri(scheme: 'https', host: 'archive.org', pathSegments: ['download', id, ...name.split('/')]);
}

/// Downloads the book, moving on to another edition if one fails.
Future<File> downloadBook(Book book, void Function(double? progress) onProgress) async {
  final client = http.Client();
  try {
    for (final link in book.downloads) {
      try {
        final request = http.Request('GET', await _resolve(client, link))..headers.addAll(_headers);
        final response = await client.send(request).timeout(const Duration(seconds: 30));
        if (response.statusCode != 200) continue;
        final bytes = BytesBuilder(copy: false);
        final total = response.contentLength ?? 0;
        await for (final chunk in response.stream.timeout(const Duration(seconds: 40))) {
          bytes.add(chunk);
          onProgress(total > 0 ? (bytes.length / total).clamp(0.0, 1.0) : null);
        }
        final b = bytes.takeBytes();
        // Trust the file's first bytes, not the URL.
        final ext = b.length > 4 && b[0] == 0x50 && b[1] == 0x4B
            ? '.epub'
            : b.length > 4 && b[0] == 0x25 && b[1] == 0x50
                ? '.pdf'
                : null;
        if (ext == null) continue;
        var name = book.title.replaceAll(RegExp(r'[\\/:*?"<>|\n]'), ' ').trim();
        if (name.length > 60) name = name.substring(0, 60).trim();
        if (name.isEmpty) name = 'book';
        final dir = await (await getTemporaryDirectory()).createTemp('book');
        return await File(p.join(dir.path, '$name$ext')).writeAsBytes(b);
      } catch (_) {
        // Try the next edition.
      }
    }
    throw const HttpException('This book could not be downloaded. Check your connection and try again.');
  } finally {
    client.close();
  }
}

Future<Uint8List?> downloadCover(String? url) async {
  if (url == null) return null;
  try {
    final r = await http.get(Uri.parse(url), headers: _headers).timeout(const Duration(seconds: 15));
    final b = r.bodyBytes;
    final image = b.length > 500 && (b[0] == 0xFF || b[0] == 0x89);
    return r.statusCode == 200 && image ? b : null;
  } catch (_) {
    return null;
  }
}
