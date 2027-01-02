/// Minutes to read from [offset] in paragraph [node] up to the next chapter.
/// About 1000 characters a minute, which is an unhurried reading speed.
int minutesLeft(List<String> paragraphs, Set<int> chapterStarts, int node, int offset) {
  var characters = -offset;
  for (var i = node; i < paragraphs.length; i++) {
    if (i > node && chapterStarts.contains(i)) break;
    characters += paragraphs[i].length;
  }
  return characters <= 0 ? 0 : (characters / 1000).ceil();
}

String timeLeftLabel(int minutes) =>
    minutes < 60 ? '$minutes min' : '${minutes ~/ 60} h ${minutes % 60} min';
