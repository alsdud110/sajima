import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/keep_all.dart';
import '../../core/ui/bottom_banner.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/text_anim.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/item_card.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../category/categories.dart';
import '../location/location_controller.dart';
import '../location/region_picker.dart';
import 'recent_searches.dart';
import 'synonyms.dart';

const _radiusOptions = <int?>[null, 1000, 3000, 5000, 10000, 30000];
String _radiusText(int? m) => m == null ? '거리 전체' : (m >= 1000 ? '${m ~/ 1000}km 이내' : '${m}m 이내');

/// 검색 · 카테고리 목록 공용 화면.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery, this.initialCategory, this.initialFreeOnly = false, this.initialSort});

  final String? initialQuery;
  final String? initialCategory;
  final bool initialFreeOnly;
  final SearchSort? initialSort;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _text = TextEditingController(text: widget.initialQuery ?? '');
  final _focus = FocusNode();
  final _scroll = ScrollController();

  late String? _category = AppCategory.values.any((c) => c.id == widget.initialCategory) ? widget.initialCategory : null;
  late bool _freeOnly = widget.initialFreeOnly;
  late SearchSort _sort = widget.initialSort ?? SearchSort.distance;
  int? _radius;

  List<String> _terms = const [];
  List<RentalItem> _items = const [];
  int _total = 0;
  bool _loading = false;
  bool _loadingMore = false;
  Object? _error;
  bool _searched = false;
  int _requestId = 0;

  bool get _isCategoryScreen => widget.initialCategory != null;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    final hasPreset = (widget.initialQuery?.isNotEmpty ?? false) || _category != null || widget.initialFreeOnly ||
        widget.initialSort != null;
    if (hasPreset) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) _loadMore();
  }

  SearchRequest _request({int offset = 0}) {
    final o = ref.read(originProvider);
    final hasQuery = _terms.isNotEmpty;
    var sort = _sort;
    if (o == null && sort == SearchSort.distance) sort = hasQuery ? SearchSort.relevance : SearchSort.fee;
    return SearchRequest(
      terms: _terms,
      category: _category,
      freeOnly: _freeOnly,
      lat: o?.lat,
      lng: o?.lng,
      radiusM: o == null ? null : _radius,
      sort: sort,
      limit: 20,
      offset: offset,
    );
  }

  Future<void> _run() async {
    final q = stripKeepAll(_text.text).trim(); // 화면 글을 복사해 붙여 넣으면 줄바꿈 금지 문자가 섞여 온다
    if (q.length > 30) _text.text = q.substring(0, 30); // 서버도 30자로 자르지만 입력부터 제한
    _terms = expandQuery(_text.text);
    if (q.isNotEmpty) ref.read(recentSearchesProvider.notifier).add(q);
    final id = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
      _searched = true;
    });
    try {
      final page = await ref.read(repositoryProvider).search(_request());
      if (!mounted || id != _requestId) return;
      setState(() {
        _items = page.items;
        _total = page.totalCount;
        _loading = false;
      });
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || _items.length >= _total || _items.length >= 1000) return;
    final id = _requestId;
    setState(() => _loadingMore = true);
    try {
      final page = await ref.read(repositoryProvider).search(_request(offset: _items.length));
      if (!mounted || id != _requestId) return;
      setState(() {
        _items = [..._items, ...page.items];
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _search(String q) {
    _text.text = q;
    _focus.unfocus();
    _run();
  }

  Future<T?> _pickSheet<T>(String title, List<(T, String)> options, T current) => showAppSheet<T>(
        context,
        (context) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.page, Gap.m, Gap.page, Gap.s),
                child: Text(title, style: Theme.of(context).textTheme.titleMedium),
              ),
              for (final (v, label) in options)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page),
                  title: Text(label),
                  trailing: v == current ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
                  onTap: () => Navigator.pop(context, v),
                ),
              const SizedBox(height: Gap.s),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final origin = ref.watch(originProvider);
    final sample = ref.watch(isSampleModeProvider);
    final cat = _category == null ? null : AppCategory.of(_category);
    final title = _isCategoryScreen ? cat?.label : null;
    final hasList = _searched && _error == null && (_loading || _items.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: title != null
            ? Row(children: [
                SplitLetters(title, key: ValueKey(title), style: Theme.of(context).textTheme.titleMedium!),
                if (sample) ...[const SizedBox(width: Gap.m), const SampleBadge()],
              ])
            : _SearchField(controller: _text, focus: _focus, onSubmit: _search, onClear: () => setState(() {})),
        actions: [
          if (title == null && sample) const Padding(padding: EdgeInsets.only(right: Gap.m), child: SampleBadge()),
        ],
      ),
      body: Column(
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.s),
              child: _SearchField(
                controller: _text,
                focus: _focus,
                hint: '${cat!.label}에서 찾기',
                onSubmit: _search,
                onClear: () => setState(() {}),
              ),
            ),
          _FilterBar(
            freeOnly: _freeOnly,
            category: _category,
            radius: _radius,
            sort: _sort,
            hasOrigin: origin != null,
            showCategory: !_isCategoryScreen,
            onFree: () {
              setState(() => _freeOnly = !_freeOnly);
              _run();
            },
            onCategory: () async {
              final v = await _pickSheet<String?>('카테고리', [(null, '전체'), for (final c in AppCategory.values) (c.id, c.label)], _category);
              if (v == _category || !mounted) return;
              setState(() => _category = v);
              _run();
            },
            onRadius: () async {
              if (origin == null) {
                await showRegionPicker(context);
                return;
              }
              final v = await _pickSheet<int?>('거리', [for (final r in _radiusOptions) (r, _radiusText(r))], _radius);
              if (v == _radius || !mounted) return;
              setState(() => _radius = v);
              _run();
            },
            onSort: () async {
              final v = await _pickSheet<SearchSort>('정렬', [
                for (final s in SearchSort.values)
                  if (s != SearchSort.distance || origin != null) (s, s.label)
              ], _sort);
              if (v == null || v == _sort || !mounted) return;
              setState(() => _sort = v);
              _run();
            },
          ),
          const Divider(),
          Expanded(child: hasList ? BannerInset(child: _body(origin)) : _body(origin)),
        ],
      ),
      // 목록이 있을 때만 광고를 둔다(검색 전·결과 없음·오류 화면에는 넣지 않는다)
      bottomNavigationBar: hasList ? const SafeArea(top: false, child: BottomBanner()) : null,
    );
  }

  Widget _body(Origin? origin) {
    final tt = Theme.of(context).textTheme;
    if (!_searched) return _Suggestions(onPick: _search);
    if (_loading) return const SingleChildScrollView(child: ListSkeleton(count: 7));
    if (_error != null) return ErrorView(error: _error!, onRetry: _run);
    if (_items.isEmpty) {
      return SingleChildScrollView(
        child: Column(
          children: [
            MessageView(
              icon: Icons.search_off_rounded,
              title: _text.text.trim().isEmpty ? '조건에 맞는 물품이 없어요' : '‘${_text.text.trim()}’에 맞는 물품이 없어요',
              body: _freeOnly
                  ? '무료만 보기를 끄면 더 많은 물품이 보여요'
                  : _radius != null
                      ? '거리 범위를 넓혀 보세요'
                      : '다른 말로 찾아보세요.\n예: 드릴 → 공구, 유모차 → 아기용품',
              actionLabel: _freeOnly ? '무료만 보기 끄기' : (_radius != null ? '거리 전체로 보기' : null),
              onAction: () {
                setState(() {
                  if (_freeOnly) {
                    _freeOnly = false;
                  } else {
                    _radius = null;
                  }
                });
                _run();
              },
            ),
            _Suggestions(onPick: _search, showRecent: false),
          ],
        ),
      );
    }

    final related = relatedTerms(_terms);
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.only(bottom: 40),
      itemCount: _items.length + 2,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(Gap.page, Gap.l, Gap.page, Gap.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(crossAxisAlignment: WrapCrossAlignment.end, children: [
                  CountUpText(value: _total, key: ValueKey(_total), style: tt.titleSmall!.copyWith(color: AppColors.primary)),
                  Text('건', style: tt.titleSmall),
                  if (origin == null) Text(keepAll('  · 지역을 정하면 가까운 순으로 볼 수 있어요'), style: tt.bodySmall),
                ]),
                if (related.isNotEmpty) ...[
                  const SizedBox(height: Gap.xs),
                  Text(keepAll('${related.join(' · ')}도 함께 찾았어요'), style: tt.bodySmall),
                ],
              ],
            ),
          );
        }
        if (i == _items.length + 1) {
          if (_loadingMore) return const ItemRowSkeleton();
          if (_items.length < _total) return const SizedBox(height: 60);
          return Padding(
            padding: const EdgeInsets.all(Gap.xl),
            child: Text(keepAll('대여 가능 여부는 각 기관에 확인해 주세요'),
                textAlign: TextAlign.center, style: tt.labelSmall?.copyWith(color: AppColors.textMuted)),
          );
        }
        return ItemRow(item: _items[i - 1]);
      },
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.focus, required this.onSubmit, required this.onClear, this.hint});

  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onSubmit;
  final VoidCallback onClear;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: Gap.m),
      child: SizedBox(
        height: 46,
        child: TextField(
          controller: controller,
          focusNode: focus,
          maxLength: 30,
          textInputAction: TextInputAction.search,
          onSubmitted: onSubmit,
          onChanged: (_) => onClear(),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint ?? '무엇을 빌리고 싶으세요?',
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
            suffixIcon: controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: '지우기',
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () {
                      controller.clear();
                      onClear();
                      focus.requestFocus();
                    },
                  ),
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
          ),
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.freeOnly,
    required this.category,
    required this.radius,
    required this.sort,
    required this.hasOrigin,
    required this.showCategory,
    required this.onFree,
    required this.onCategory,
    required this.onRadius,
    required this.onSort,
  });

  final bool freeOnly;
  final String? category;
  final int? radius;
  final SearchSort sort;
  final bool hasOrigin;
  final bool showCategory;
  final VoidCallback onFree, onCategory, onRadius, onSort;

  @override
  Widget build(BuildContext context) {
    final effectiveSort = !hasOrigin && sort == SearchSort.distance ? null : sort;
    Widget drop(String label, bool active, VoidCallback onTap) => FilterChip(
          selected: active,
          onSelected: (_) => onTap(),
          label: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label),
            const SizedBox(width: 2),
            Icon(Icons.expand_more_rounded, size: 18, color: active ? Colors.white : AppColors.textSub),
          ]),
        );
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: Gap.s),
        children: [
          FilterChip(
            selected: freeOnly,
            onSelected: (_) => onFree(),
            avatar: freeOnly ? null : const Icon(Icons.volunteer_activism_outlined, size: 16, color: AppColors.primary),
            label: const Text('무료만'),
          ),
          const SizedBox(width: Gap.s),
          if (showCategory) ...[
            drop(category == null ? '카테고리' : AppCategory.of(category).label, category != null, onCategory),
            const SizedBox(width: Gap.s),
          ],
          drop(hasOrigin ? _radiusText(radius) : '지역 설정', radius != null, onRadius),
          const SizedBox(width: Gap.s),
          drop(effectiveSort?.label ?? '정렬', false, onSort),
        ],
      ),
    );
  }
}

class _Suggestions extends ConsumerWidget {
  const _Suggestions({required this.onPick, this.showRecent = true});
  final ValueChanged<String> onPick;
  final bool showRecent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tt = Theme.of(context).textTheme;
    final recent = showRecent ? ref.watch(recentSearchesProvider) : const <String>[];
    Widget chips(List<String> words) => Wrap(
          spacing: Gap.s,
          runSpacing: Gap.s,
          children: [for (final w in words) ActionChip(label: Text(w), onPressed: () => onPick(w))],
        );
    return ListView(
      shrinkWrap: !showRecent,
      physics: showRecent ? null : const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(Gap.page),
      children: [
        if (recent.isNotEmpty) ...[
          Row(children: [
            Expanded(child: Text('최근 검색', style: tt.titleSmall)),
            TextButton(onPressed: () => ref.read(recentSearchesProvider.notifier).clear(), child: const Text('모두 지우기')),
          ]),
          chips(recent),
          const SizedBox(height: Gap.xxl),
        ],
        Text('자주 찾는 검색어', style: tt.titleSmall),
        const SizedBox(height: Gap.m),
        chips(popularSearches()),
        const SizedBox(height: Gap.xxl),
        Text('행정 용어를 몰라도 괜찮아요', style: tt.titleSmall),
        const SizedBox(height: 4),
        Text(keepAll('‘드릴’로 찾으면 전동드릴·충전드릴·임팩드릴까지 함께 찾아 드려요'), style: tt.bodySmall),
      ],
    );
  }
}
