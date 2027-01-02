import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/backup/backup_archive.dart';
import 'package:folio/core/stats/reading_log.dart';
import 'package:folio/features/library/domain/highlights.dart';

void main() {
  test('a backup restores books, highlights and settings', () async {
    final temp = await Directory.systemTemp.createTemp('folio');
    final from = await Directory('${temp.path}/from').create();
    final to = await Directory('${temp.path}/to').create();
    await File('${from.path}/folio/books/a.epub').create(recursive: true);
    await File('${from.path}/folio/books/a.epub').writeAsString('the book');
    await File('${from.path}/avatar_1').writeAsString('face');
    final db = File('${temp.path}/snapshot.sqlite')..writeAsStringSync('rows');
    await HighlightStore(Directory('${from.path}/folio'), 'a')
        .save(const [Highlight(nodeId: 'n', start: 0, end: 3, text: 'the', note: 'mine')]);
    await File('${to.path}/folio/books/old.pdf').create(recursive: true);

    final zip = File('${temp.path}/backup.zip');
    await writeBackup(documents: from, database: db, settings: {'user_name': 'Asha'}, out: zip);
    await stageRestore(zip, to);
    final settings = await applyRestore(to);

    expect(settings?['user_name'], 'Asha');
    expect(File('${to.path}/folio/books/a.epub').readAsStringSync(), 'the book');
    expect(File('${to.path}/folio/folio_db.sqlite').readAsStringSync(), 'rows');
    expect(File('${to.path}/avatar_1').readAsStringSync(), 'face');
    expect(File('${to.path}/folio/books/old.pdf').existsSync(), false);
    final notes = await HighlightStore(Directory('${to.path}/folio'), 'a').load();
    expect(notes.single.note, 'mine');
    expect(await applyRestore(to), null);
    await temp.delete(recursive: true);
  });

  test('another file is refused and the library is left alone', () async {
    final temp = await Directory.systemTemp.createTemp('folio');
    final bad = File('${temp.path}/bad.zip')..writeAsStringSync('not a zip');
    await File('${temp.path}/folio/books/keep.pdf').create(recursive: true);
    var refused = false;
    try {
      await stageRestore(bad, temp);
    } on FormatException {
      refused = true;
    }
    expect(refused, true);
    expect(await applyRestore(temp), null);
    expect(File('${temp.path}/folio/books/keep.pdf').existsSync(), true);
    await temp.delete(recursive: true);
  });

  test('a streak counts days the goal was met', () {
    final now = DateTime(2027, 1, 3, 9);
    const log = ReadingLog({'2027-01-01': 600, '2027-01-02': 700, '2027-01-03': 60}, 10);
    expect(log.streak(now), 2);
    expect(log.minutesOn(now), 1);
    expect(const ReadingLog({'2027-01-01': 600}, 10).streak(now), 0);
  });

  test('highlights find their sentence and survive moved text', () {
    const text = '“Mr. Heathcliff?” I said. A nod was the answer.';
    final s = sentenceAt(text, text.indexOf('nod'));
    expect(text.substring(s.start, s.end), 'A nod was the answer.');
    final first = sentenceAt(text, 2);
    expect(text.substring(first.start, first.end), '“Mr. Heathcliff?”');
    const h = Highlight(nodeId: 'n', start: 0, end: 5, text: 'A nod');
    expect(h.rangeIn(text)?.start, text.indexOf('A nod'));
    expect(h.rangeIn('something else'), null);
  });
}
