import 'package:bananabi/plot/plot_model.dart';
import 'package:bananabi/plot/plot_service.dart';
import 'package:bananabi/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../farmer/farmer_model.dart';
import '../farmer/farmer_service.dart';
import '../provider/language_provider.dart';
import '../widgets.dart';
import 'plot_detail_screen.dart';
import 'plot_form_screen.dart';

class PlotListScreen extends StatefulWidget {
  const PlotListScreen({super.key});

  @override
  State<PlotListScreen> createState() => _PlotListScreenState();
}

class _PlotListScreenState extends State<PlotListScreen> {
  late Future<List<Plot>> _plotsFuture;

  List<Plot> _allPlots = [];
  List<Plot> _filteredPlots = [];
  final TextEditingController _searchCtrl = TextEditingController();

  // cache for farmerId -> farmerName
  final Map<int, String> _farmerNameCache = {};

  @override
  void initState() {
    super.initState();
    _loadPlots();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadPlots() {
    _plotsFuture = PlotService.listPlots();
  }

  Future<void> _refresh() async {
    setState(_loadPlots);
  }

  void _applySearch(String query) {
    if (query.trim().isEmpty) {
      setState(() => _filteredPlots = _allPlots);
      return;
    }
    final q = query.toLowerCase();
    setState(() {
      _filteredPlots = _allPlots.where((p) {
        return p.name.toLowerCase().contains(q) ||
            p.village.toLowerCase().contains(q) ||
            p.taluka.toLowerCase().contains(q) ||
            p.farmer.toString().contains(q);
      }).toList();
    });
  }

  /// Fetch farmer name by id, using in‑memory cache to avoid
  /// multiple network calls for the same farmer.
  Future<String> _getFarmerName(int farmerId) async {
    if (_farmerNameCache.containsKey(farmerId)) {
      return _farmerNameCache[farmerId]!;
    }
    try {
      final Farmer farmer = await FarmerService.getFarmer(farmerId);
      _farmerNameCache[farmerId] = farmer.farmerName;
      return farmer.farmerName;
    } catch (_) {
      return 'Farmer ID: $farmerId';
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const TranslatedText('All Plots'),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            tooltip:
            lang.isMarathi ? 'Switch to English' : 'Switch to Marathi',
            onPressed: lang.isTranslating
                ? null
                : () async {
              await lang.toggleLanguage();
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Plot>>(
          future: _plotsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _buildErrorState(snapshot.error);
            }

            _allPlots = snapshot.data ?? [];
            _filteredPlots =
            _filteredPlots.isEmpty && _searchCtrl.text.isEmpty
                ? _allPlots
                : _filteredPlots;

            if (_allPlots.isEmpty) {
              return _buildEmptyState();
            }

            final plotsToShow = _filteredPlots;

            return CustomScrollView(
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TranslatedText(
                          'Plots Overview',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Search bar
                        TextFormField(
                          controller: _searchCtrl,
                          onChanged: _applySearch,
                          decoration: InputDecoration(
                            label: const TranslatedText('Search'),
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchCtrl.text.isNotEmpty
                                ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                _applySearch('');
                              },
                            )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Chip(
                              avatar: const Icon(
                                Icons.map_outlined,
                                size: 16,
                                color: AppTheme.surfaceDark,
                              ),
                              label: TranslatedText(
                                '${plotsToShow.length} plots',
                              ),
                              backgroundColor: const Color(0xFFD5F5F6),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  sliver: SliverList.separated(
                    itemCount: plotsToShow.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final plot = plotsToShow[index];
                      return _PlotCard(
                        plot: plot,
                        getFarmerName: _getFarmerName,
                        onOpen: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PlotDetailScreen(plotId: plot.id!),
                            ),
                          );
                          if (result == true) _refresh();
                        },
                      );
                    },
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildErrorState(Object? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 52,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: 12),
            const TranslatedText(
              'Failed to load plots.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const TranslatedText('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(
              Icons.grid_on_rounded,
              size: 60,
              color: AppTheme.textSecondary,
            ),
            SizedBox(height: 12),
            TranslatedText(
              'No plots created yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            SizedBox(height: 4),
            TranslatedText(
              'Plots measured from the map or added from farmer details will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlotCard extends StatelessWidget {
  final Plot plot;
  final Future<String> Function(int farmerId) getFarmerName;
  final VoidCallback onOpen;

  const _PlotCard({
    required this.plot,
    required this.getFarmerName,
    required this.onOpen,
  });

  String _formatArea() {
    final v = double.tryParse(plot.areaAcres);
    if (v == null) return '${plot.areaAcres} acres';
    return '${v.toStringAsFixed(2)} acres';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: AppTheme.cardDecoration,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom plot icon from assets
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Image.asset(
                  'assets/images/plotting.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Plot name
                  TranslatedText(
                    plot.name.isEmpty ? 'Unnamed Plot' : plot.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // Farmer name (from id)
                  FutureBuilder<String>(
                    future: getFarmerName(plot.farmer),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      }
                      final farmerName =
                          snapshot.data ?? 'Farmer ID: ${plot.farmer}';
                      return TranslatedText(
                        farmerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  // Location + area
                  TranslatedText(
                    '${plot.village}, ${plot.taluka}, ${plot.district} • ${_formatArea()}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
