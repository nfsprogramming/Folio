import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/theme/folio_ui.dart';
import '../../core/widgets/book_cover.dart';
import '../../core/widgets/liquid.dart';
import '../../core/widgets/smooth.dart';
import '../library/domain/book_repository.dart';
import '../library/domain/extraction/extraction_pipeline.dart';
import 'catalog_ranking.dart';
import 'catalog_service.dart';

const _recentKey = 'recent_searches';
const _classics = ['Wuthering Heights', 'Pride and Prejudice', 'Dracula', 'Frankenstein', 'Walden'];

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});
  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _field = TextEditingController();
  final _focus = FocusNode();
  final _catalog = CatalogSearch();
  final _more = CatalogSearch();

  Timer? _debounce;
  StreamSubscription<Object?>? _results, _byAuthor;
  List<CatalogEntry> _entries = [], _authorEntries = [];
  String _query = '', _askedAuthor = '';
  String? _chosen;
  SearchOutcome _outcome = (best: null, sameAuthor: const []);
  bool _searching = false, _offline = false;
  List<String> _recent = [];

  /// The book being downloaded, and how far it is.
  String? _downloading;
  final _progress = ValueNotifier<double?>(null);

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _recent = p.getStringList(_recentKey) ?? []);
    }).catchError((Object _) {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _results?.cancel();
    _byAuthor?.cancel();
    _catalog.cancel();
    _more.cancel();
    _field.dispose();
    _focus.dispose();
    _progress.dispose();
    super.dispose();
  }

  /// Runs on every keystroke: what is already known answers at once, the
  /// network follows after a short pause in typing.
  void _typed(String text) {
    final query = text.trim();
    if (query == _query) return;
    _debounce?.cancel();
    _results?.cancel();
    _catalog.cancel();
    setState(() {
      _query = query;
      _chosen = null;
      _offline = false;
      _searching = query.length >= 2;
      if (query.length < 2) {
        _entries = [];
        _authorEntries = [];
        _askedAuthor = '';
        _outcome = (best: null, sameAuthor: const []);
      } else {
        _entries = _catalog.known.toList();
        _rank();
      }
    });
    if (query.length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 280), () => _fetch(query));
  }

  void _fetch(String query) {
    final before = _catalog.known.toList();
    _results = _catalog.search(query).listen((r) {
      if (!mounted || query != _query) return;
      setState(() {
        _entries = [...before, ...r.entries];
        _searching = r.pending > 0;
        _offline = r.pending == 0 && r.failed > 0 && r.entries.isEmpty;
        _rank();
      });
      _findMore();
    });
  }

  void _rank() {
    _outcome = rank(_query, [..._entries, ..._authorEntries], chosen: _chosen);
  }

  /// A second look-up for other books by the best match's author.
  void _findMore() {
    final author = _outcome.best?.author ?? '';
    if (author.isEmpty || author == _askedAuthor) return;
    _askedAuthor = author;
    _byAuthor?.cancel();
    _byAuthor = _more.search(author).listen((r) {
      if (!mounted) return;
      setState(() {
        _authorEntries = r.entries;
        _rank();
      });
    });
  }

  void _use(String query) {
    _field.value = TextEditingValue(text: query, selection: TextSelection.collapsed(offset: query.length));
    _typed(query);
  }

  Future<void> _remember(String query) async {
    if (query.length < 2) return;
    _recent = [query, ..._recent.where((r) => r.toLowerCase() != query.toLowerCase())].take(6).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentKey, _recent);
  }

  BookEntity? _owned(Book book) => (ref.read(allBooksProvider).value ?? [])
      .where((b) => titleKey(b.title) == titleKey(book.title) && surname(b.originalFileName) == surname(book.author))
      .firstOrNull;

  Future<void> _download(Book book) async {
    if (_downloading != null) return;
    _focus.unfocus();
    unawaited(_remember(_query));
    final owned = _owned(book);
    if (owned != null) {
      context.push('/reader/${owned.id}');
      return;
    }
    // Held now: they stay valid even if the screen is closed mid-download.
    final repository = ref.read(bookRepositoryProvider);
    final pipeline = ref.read(extractionPipelineProvider);
    setState(() => _downloading = book.key);
    _progress.value = 0;
    try {
      final cover = downloadCover(book.coverUrl);
      final file = await downloadBook(book, (v) {
        if (mounted) _progress.value = v;
      });
      final id = await repository.importBook(file, title: book.title, author: book.author, cover: await cover);
      await file.parent.delete(recursive: true);
      if (mounted) _progress.value = null;
      await pipeline.processBook(id);
      if (mounted) context.push('/reader/$id');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'.replaceFirst('HttpException: ', ''))));
      }
    } finally {
      if (mounted) setState(() => _downloading = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(allBooksProvider);
    return Scaffold(
      backgroundColor: FolioUi.bg(context),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(FolioUi.margin, 12, FolioUi.margin, 0),
            child: _searchBar(context),
          ),
          AnimatedSize(
            duration: FolioUi.medium,
            curve: FolioUi.curve,
            child: _searching && _outcome.best != null
                ? const Padding(padding: EdgeInsets.only(top: 10), child: BookLoader(width: 54))
                : const SizedBox(width: double.infinity),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: FolioUi.medium,
              switchInCurve: FolioUi.curve,
              switchOutCurve: Curves.easeIn,
              layoutBuilder: (current, previous) =>
                  Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
              child: _body(context),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _searchBar(BuildContext context) {
    final bar = Material(
        color: FolioUi.panel(context),
        borderRadius: BorderRadius.circular(FolioUi.pill),
        elevation: 1,
        shadowColor: Colors.black26,
        child: Row(children: [
          IconButton(
            tooltip: 'Back',
            icon: Icon(Icons.arrow_back_rounded, color: FolioUi.ink(context)),
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: TextField(
              controller: _field,
              focusNode: _focus,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _typed,
              onSubmitted: _remember,
              style: FolioUi.body(context).copyWith(fontSize: 16),
              cursorColor: FolioTheme.coral,
              decoration: const InputDecoration(
                hintText: 'Search your books and free books',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
            ),
          ),
          AnimatedScale(
            scale: _query.isEmpty ? 0 : 1,
            duration: FolioUi.fast,
            curve: FolioUi.spring,
            child: IconButton(
              tooltip: 'Clear',
              icon: Icon(Icons.close_rounded, color: FolioUi.muted(context)),
              onPressed: () {
                _field.clear();
                _typed('');
                _focus.requestFocus();
              },
            ),
          ),
        ]),
    );
    return bar;
  }

  /// Books already on this phone that match what is typed.
  List<BookEntity> _local() => _query.isEmpty
      ? const []
      : (ref.read(allBooksProvider).value ?? [])
          .where((b) => matchesPieces(_query, b.title, authorLabel(b.originalFileName)))
          .take(6)
          .toList();

  Widget _localRow(BuildContext context, BookEntity book) => Pressable(
        key: ValueKey(book.id),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: BookCoverWidget(
              bookId: book.id,
              title: book.title,
              author: book.originalFileName,
              width: 40,
              height: 60,
              showDetails: false,
              showShadow: false),
          title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: FolioUi.bookTitle(context)),
          subtitle: Text(authorLabel(book.originalFileName), maxLines: 1, style: FolioUi.small(context)),
          onTap: () {
            unawaited(_remember(_query));
            context.push('/reader/${book.id}');
          },
        ),
      );

  Widget _body(BuildContext context) {
    final best = _outcome.best;
    final local = _local();
    if (_query.isEmpty) return _idle(context);
    final onPhone = [
      if (local.isNotEmpty) ...[
        Text('On this phone', style: FolioUi.heading(context)),
        const SizedBox(height: 4),
        for (final b in local) _localRow(context, b),
        const SizedBox(height: 14),
      ],
    ];
    if (best == null) {
      return ListView(
        key: ValueKey(_searching ? 'searching' : 'none'),
        padding: const EdgeInsets.fromLTRB(FolioUi.margin, 14, FolioUi.margin, 40),
        children: [
          ...onPhone,
          const SizedBox(height: 30),
          if (_searching)
            const Center(child: BookLoader())
          else if (_query.length >= 2)
            Text(
              _offline
                  ? 'Could not reach the book catalogs. Check your connection.'
                  : 'No free book found online for “$_query”.',
              textAlign: TextAlign.center,
              style: FolioUi.small(context).copyWith(fontSize: 14),
            ),
        ],
      );
    }
    final more = _outcome.sameAuthor;
    return ListView(
      key: const ValueKey('result'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(FolioUi.margin, 14, FolioUi.margin, 40),
      children: [
        ...onPhone,
        Text('Best match', style: FolioUi.heading(context)),
        const SizedBox(height: 12),
        AnimatedSize(
          duration: FolioUi.medium,
          curve: FolioUi.curve,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: FolioUi.slow,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: CurvedAnimation(parent: a, curve: const Interval(0, 0.8)),
              child: ScaleTransition(
                scale: Tween(begin: 0.94, end: 1.0).animate(CurvedAnimation(parent: a, curve: FolioUi.spring)),
                child: child,
              ),
            ),
            child: _bestCard(context, best),
          ),
        ),
        if (more.isNotEmpty) ...[
          const SizedBox(height: 26),
          Text('More by ${best.author}', style: FolioUi.heading(context)),
          const SizedBox(height: 12),
          SizedBox(
            height: 210,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: more.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, i) => _suggestion(context, more[i])
                  .animate(key: ValueKey(more[i].key))
                  .fadeIn(duration: FolioUi.medium, delay: (45 * i.clamp(0, 6)).ms)
                  .slideX(begin: 0.25, end: 0, duration: FolioUi.slow, curve: FolioUi.curve),
            ),
          ),
        ],
      ],
    );
  }

  Widget _cover(Book book, double width, double height) => ClipRRect(
        borderRadius: BorderRadius.circular(FolioUi.coverRadius),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(fit: StackFit.expand, children: [
            BookCoverWidget(title: book.title, author: book.author, width: width, height: height),
            if (book.coverUrl != null)
              Image.network(
                book.coverUrl!,
                fit: BoxFit.cover,
                cacheWidth: (width * 3).round(),
                frameBuilder: (_, child, frame, sync) => AnimatedOpacity(
                  opacity: sync || frame != null ? 1 : 0,
                  duration: FolioUi.medium,
                  child: child,
                ),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
          ]),
        ),
      );

  Widget _bestCard(BuildContext context, Book book) {
    final busy = _downloading == book.key;
    final owned = _owned(book) != null;
    return Container(
      key: ValueKey(book.key),
      padding: const EdgeInsets.all(16),
      decoration: FolioUi.card(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _cover(book, 96, 144),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(book.title,
                  maxLines: 3, overflow: TextOverflow.ellipsis, style: FolioUi.bookTitle(context).copyWith(fontSize: 18)),
              const SizedBox(height: 6),
              Text(book.author, style: FolioUi.body(context).copyWith(color: FolioUi.muted(context))),
              const SizedBox(height: 14),
              Text(book.source, style: FolioUi.small(context)),
              Text(book.free ? 'Free' : (_searching ? 'Looking for a free copy…' : 'No free copy available'),
                  style: FolioUi.small(context)),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        _action(book, busy, owned),
      ]),
    );
  }

  /// The download button, which turns into its own progress bar.
  Widget _action(Book book, bool busy, bool owned) {
    final enabled = (book.free || owned) && _downloading == null;
    return Pressable(
      child: Semantics(
        button: true,
        enabled: enabled,
        child: GestureDetector(
          onTap: enabled ? () => _download(book) : null,
          child: AnimatedOpacity(
            duration: FolioUi.fast,
            opacity: enabled || busy ? 1 : 0.45,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(FolioUi.pill),
              child: SizedBox(
                height: 46,
                child: ValueListenableBuilder<double?>(
                  valueListenable: _progress,
                  builder: (context, value, _) => Stack(fit: StackFit.expand, children: [
                    ColoredBox(color: busy ? FolioTheme.coral.withValues(alpha: 0.45) : FolioTheme.coral),
                    if (busy && value != null)
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: value),
                        duration: FolioUi.fast,
                        builder: (_, v, _) => FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: v,
                          child: const ColoredBox(color: FolioTheme.coral),
                        ),
                      ),
                    Center(
                      child: Text(
                        busy
                            ? (value == null ? 'Preparing your pages…' : 'Downloading ${(value * 100).round()}%')
                            : owned
                                ? 'Read'
                                : 'Download and read',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _suggestion(BuildContext context, Book book) => Pressable(
        child: GestureDetector(
          onTap: () => setState(() {
            _chosen = book.key;
            _rank();
          }),
          child: SizedBox(
            width: 104,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _cover(book, 104, 156),
              const SizedBox(height: 8),
              Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: FolioUi.bookTitle(context)),
            ]),
          ),
        ),
      );

  Widget _idle(BuildContext context) {
    Widget row(IconData icon, String text) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Icon(icon, color: FolioUi.muted(context)),
          title: Text(text, style: FolioUi.body(context).copyWith(fontSize: 15)),
          onTap: () => _use(text),
        );
    return ListView(
      key: const ValueKey('idle'),
      padding: const EdgeInsets.fromLTRB(FolioUi.margin, 14, FolioUi.margin, 40),
      children: [
        if (_recent.isNotEmpty) ...[
          Text('Recent searches', style: FolioUi.heading(context)),
          for (final r in _recent) row(Icons.history_rounded, r),
          const SizedBox(height: 18),
        ],
        Text('Popular classics', style: FolioUi.heading(context)),
        for (final c in _classics) row(Icons.auto_stories_outlined, c),
      ],
    );
  }
}
