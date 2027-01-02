import 'dart:convert';

/// Named groups of books: collection name to book ids.
typedef Collections = Map<String, Set<String>>;

Collections decodeCollections(String? source) {
  try {
    return {
      for (final e in (jsonDecode(source ?? '{}') as Map<String, dynamic>).entries)
        e.key: (e.value as List).cast<String>().toSet(),
    };
  } catch (_) {
    return {};
  }
}

String encodeCollections(Collections all) =>
    jsonEncode({for (final e in all.entries) e.key: e.value.toList()});

/// A copy with [bookId] put into or taken out of [name].
Collections withBook(Collections all, String name, String bookId, bool member) => {
      ...all,
      name: member ? {...?all[name], bookId} : ({...?all[name]}..remove(bookId)),
    };
