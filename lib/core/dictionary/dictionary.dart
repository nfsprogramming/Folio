import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../theme/folio_theme.dart';
import '../theme/folio_ui.dart';

typedef Meaning = ({String kind, List<String> senses});

/// Looks an English word up in the free dictionaryapi.dev service.
/// Empty when it is not listed.
Future<List<Meaning>> lookUp(String word, {http.Client? client}) async {
  final c = client ?? http.Client();
  try {
    final reply = await c
        .get(Uri.https('api.dictionaryapi.dev', '/api/v2/entries/en/$word'))
        .timeout(const Duration(seconds: 10));
    if (reply.statusCode == 404) return const [];
    if (reply.statusCode != 200) throw Exception('status ${reply.statusCode}');
    return [
      for (final entry in jsonDecode(utf8.decode(reply.bodyBytes)) as List)
        for (final m in (entry['meanings'] as List? ?? const []))
          (
            kind: m['partOfSpeech'] as String? ?? '',
            senses: [for (final d in (m['definitions'] as List).take(3)) d['definition'] as String],
          ),
    ].take(4).toList();
  } finally {
    if (client == null) c.close();
  }
}

Future<void> showMeaning(BuildContext context, String word) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: FolioUi.panel(context),
      builder: (_) => _MeaningSheet(word),
    );

class _MeaningSheet extends StatefulWidget {
  final String word;
  const _MeaningSheet(this.word);

  @override
  State<_MeaningSheet> createState() => _MeaningSheetState();
}

class _MeaningSheetState extends State<_MeaningSheet> {
  late final _result = lookUp(widget.word.toLowerCase());

  @override
  Widget build(BuildContext context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
          child: FutureBuilder(
            future: _result,
            builder: (context, snapshot) {
              Widget note(String text) => Padding(
                  padding: const EdgeInsets.only(top: 14), child: Text(text, style: FolioUi.body(context)));
              final found = snapshot.data;
              return ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(FolioUi.margin),
                children: [
                  Text(widget.word, style: FolioUi.title(context)),
                  if (snapshot.connectionState != ConnectionState.done)
                    const Padding(padding: EdgeInsets.only(top: 18), child: LinearProgressIndicator())
                  else if (snapshot.hasError)
                    note('Could not reach the dictionary. Check your internet connection.')
                  else if (found == null || found.isEmpty)
                    note('No English meaning found for this word.')
                  else
                    for (final m in found) ...[
                      const SizedBox(height: 14),
                      Text(m.kind,
                          style: FolioUi.small(context)
                              .copyWith(color: FolioTheme.coral, fontWeight: FontWeight.w700)),
                      for (var i = 0; i < m.senses.length; i++) note('${i + 1}. ${m.senses[i]}'),
                    ],
                ],
              );
            },
          ),
        ),
      );
}
