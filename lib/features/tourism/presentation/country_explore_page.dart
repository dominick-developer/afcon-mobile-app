import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/explore_models.dart';
import '../data/explore_repository.dart';
import 'filter_bottom_sheet.dart';

class CountryExplorePage extends StatefulWidget {
  final String countryIsoCode;
  final String countryName;
  final String countryFlag;

  const CountryExplorePage({
    super.key,
    required this.countryIsoCode,
    required this.countryName,
    required this.countryFlag,
  });

  @override
  State<CountryExplorePage> createState() => _CountryExplorePageState();
}

class _CountryExplorePageState extends State<CountryExplorePage> {
  final _repo = ExploreRepository();
  final _searchCtrl = TextEditingController();

  String _selectedCategory = 'destinations';
  List<ExploreCategory> _categories = [];
  List<ExploreFilterDefinition> _filterDefs = [];
  DestinationFilterResult _activeFilters = DestinationFilterResult();

  ExploreDestinationsResult? _result;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  int _page = 1;
  final List<ExploreDestination> _allItems = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _repo.getCategories(widget.countryIsoCode),
        _repo.getDestinationFilters(widget.countryIsoCode),
      ]);
      _categories = results[0] as List<ExploreCategory>;
      _filterDefs = results[1] as List<ExploreFilterDefinition>;
      await _loadResults(reset: true);
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('ApiException: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _loadResults({bool reset = false}) async {
    if (reset) {
      _page = 1;
      _allItems.clear();
    }
    try {
      final r = await _repo.getDestinations(
        countryIsoCode: widget.countryIsoCode,
        type: _activeFilters.type,
        region: _activeFilters.region,
        experience: _activeFilters.experience,
        familyFriendly: _activeFilters.familyFriendly,
        verifiedOnly: _activeFilters.verifiedOnly,
        search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
        page: _page,
        limit: 20,
      );
      setState(() {
        _result = r;
        _allItems.addAll(r.items);
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('ApiException: ', '');
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_result == null) return;
    if (_page >= _result!.totalPages) return;
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    _page++;
    await _loadResults();
  }

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<DestinationFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterBottomSheet(
        filters: _filterDefs,
        initial: _activeFilters,
      ),
    );
    if (result != null) {
      setState(() {
        _activeFilters = result;
        _loading = true;
      });
      await _loadResults(reset: true);
    }
  }

  int get _activeFilterCount {
    int c = 0;
    c += _activeFilters.type.length;
    c += _activeFilters.region.length;
    c += _activeFilters.experience.length;
    if (_activeFilters.familyFriendly == true) c++;
    if (_activeFilters.verifiedOnly == true) c++;
    return c;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            Text(widget.countryFlag, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Text('Explore ${widget.countryName}',
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : RefreshIndicator(
                  onRefresh: () async => _loadResults(reset: true),
                  color: AppColors.green,
                  child: _buildBody(),
                ),
    );
  }

  Widget _buildError() {
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        const Icon(Icons.cloud_off, size: 64, color: AppColors.error),
        const SizedBox(height: 16),
        Text(
          _error ?? 'Something went wrong',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),
        Center(
          child: ElevatedButton.icon(
            onPressed: _loadAll,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return NotificationListener<ScrollNotification>(
      onNotification: (notif) {
        if (notif.metrics.pixels >= notif.metrics.maxScrollExtent - 200) {
          _loadMore();
        }
        return false;
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Search bar + Filter button
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onSubmitted: (_) {
                      setState(() => _loading = true);
                      _loadResults(reset: true);
                    },
                    decoration: const InputDecoration(
                      hintText: 'Search destinations...',
                      hintStyle:
                          TextStyle(fontSize: 13, color: AppColors.textTertiary),
                      prefixIcon: Icon(Icons.search,
                          size: 20, color: AppColors.textTertiary),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _filterButton(),
            ],
          ),
          const SizedBox(height: 16),

          // Category chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = _categories[i];
                final active = _selectedCategory == c.key;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedCategory = c.key);
                    // Phase 1: destinations tu. Phase 2: businesses, events, n.k.
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: active ? AppColors.navy : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: active ? AppColors.navy : AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(c.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: active ? Colors.white : AppColors.ink,
                            )),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: active
                                ? Colors.white24
                                : AppColors.navy.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text('${c.count}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: active ? Colors.white : AppColors.navy,
                              )),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Active filter chips
          if (_activeFilterCount > 0) _buildActiveFilterChips(),
          if (_activeFilterCount > 0) const SizedBox(height: 12),

          // Results heading
          Row(
            children: [
              Text(
                '${_result?.total ?? 0} destinations',
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              if (_activeFilterCount > 0)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _activeFilters = DestinationFilterResult();
                      _loading = true;
                    });
                    _loadResults(reset: true);
                  },
                  child: const Text('Clear all',
                      style: TextStyle(fontSize: 12, color: AppColors.error)),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Results
          if (_allItems.isEmpty)
            _buildEmpty()
          else
            ..._allItems.map((d) => _destinationCard(d)),

          if (_loadingMore)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                  child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2))),
            ),
        ],
      ),
    );
  }

  Widget _filterButton() {
    final active = _activeFilterCount > 0;
    return GestureDetector(
      onTap: _openFilters,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: active ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppColors.navy : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.tune,
                size: 18,
                color: active ? Colors.white : AppColors.ink),
            const SizedBox(width: 6),
            if (active)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('$_activeFilterCount',
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveFilterChips() {
    final chips = <Widget>[];
    for (final t in _activeFilters.type) {
      chips.add(_chip('Type: $t', () {
        setState(() {
          _activeFilters = DestinationFilterResult(
            type: _activeFilters.type.where((x) => x != t).toList(),
            region: _activeFilters.region,
            experience: _activeFilters.experience,
            familyFriendly: _activeFilters.familyFriendly,
            verifiedOnly: _activeFilters.verifiedOnly,
          );
          _loading = true;
        });
        _loadResults(reset: true);
      }));
    }
    for (final r in _activeFilters.region) {
      chips.add(_chip('Region: $r', () {
        setState(() {
          _activeFilters = DestinationFilterResult(
            type: _activeFilters.type,
            region: _activeFilters.region.where((x) => x != r).toList(),
            experience: _activeFilters.experience,
            familyFriendly: _activeFilters.familyFriendly,
            verifiedOnly: _activeFilters.verifiedOnly,
          );
          _loading = true;
        });
        _loadResults(reset: true);
      }));
    }
    for (final e in _activeFilters.experience) {
      chips.add(_chip('Experience: $e', () {
        setState(() {
          _activeFilters = DestinationFilterResult(
            type: _activeFilters.type,
            region: _activeFilters.region,
            experience:
                _activeFilters.experience.where((x) => x != e).toList(),
            familyFriendly: _activeFilters.familyFriendly,
            verifiedOnly: _activeFilters.verifiedOnly,
          );
          _loading = true;
        });
        _loadResults(reset: true);
      }));
    }
    if (_activeFilters.familyFriendly == true) {
      chips.add(_chip('Family Friendly', () {
        setState(() {
          _activeFilters = DestinationFilterResult(
            type: _activeFilters.type,
            region: _activeFilters.region,
            experience: _activeFilters.experience,
            familyFriendly: null,
            verifiedOnly: _activeFilters.verifiedOnly,
          );
          _loading = true;
        });
        _loadResults(reset: true);
      }));
    }
    if (_activeFilters.verifiedOnly == true) {
      chips.add(_chip('Verified Only', () {
        setState(() {
          _activeFilters = DestinationFilterResult(
            type: _activeFilters.type,
            region: _activeFilters.region,
            experience: _activeFilters.experience,
            familyFriendly: _activeFilters.familyFriendly,
            verifiedOnly: null,
          );
          _loading = true;
        });
        _loadResults(reset: true);
      }));
    }

    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }

  Widget _chip(String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 6, top: 6, bottom: 6),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy)),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 14, color: AppColors.navy),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 12),
          const Text('No destinations match your filters',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink)),
          const SizedBox(height: 6),
          const Text('Try adjusting your filters or search.',
              style:
                  TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _activeFilters = DestinationFilterResult();
                _searchCtrl.clear();
                _loading = true;
              });
              _loadResults(reset: true);
            },
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Reset filters'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navy,
              side: const BorderSide(color: AppColors.navy),
              shape: const StadiumBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _destinationCard(ExploreDestination d) {
    return GestureDetector(
      onTap: () => context.push('/explore/destinations/${d.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(14)),
              child: (d.coverUrl?.isNotEmpty == true)
                  ? Image.network(
                      d.coverUrl!,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 100,
                        height: 100,
                        color: AppColors.pastelBlue,
                        child: const Icon(Icons.landscape,
                            color: AppColors.navy, size: 32),
                      ),
                    )
                  : Container(
                      width: 100,
                      height: 100,
                      color: AppColors.pastelBlue,
                      child: const Icon(Icons.landscape,
                          color: AppColors.navy, size: 32),
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(d.name,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        if (d.verificationStatus == 'verified')
                          const Icon(Icons.verified,
                              size: 14, color: AppColors.green),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (d.categoryName != null)
                      Text(d.categoryName!,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textSecondary)),
                    if (d.regionName != null || d.cityName != null)
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              size: 11, color: AppColors.textTertiary),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              [d.cityName, d.regionName]
                                  .whereType<String>()
                                  .join(', '),
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textTertiary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    if (d.familyFriendly) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.pastelGreen,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('Family Friendly',
                            style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AppColors.green)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.chevron_right,
                  color: AppColors.textTertiary, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}