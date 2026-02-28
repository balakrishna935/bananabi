import 'package:bananabi/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../farmer/farmer_detail_screen.dart';
import '../../farmer/farmer_model.dart';
import '../../farmer/farmer_service.dart';
import '../../land_measure_screen.dart';
import '../../provider/language_provider.dart';
import '../../widgets.dart';


enum FarmerSelectMode { viewDetails, addPlot }

class FarmerWebSelectScreen extends StatefulWidget {
  final FarmerSelectMode mode;

  const FarmerWebSelectScreen({
    super.key,
    this.mode = FarmerSelectMode.viewDetails,
  });

  @override
  State<FarmerWebSelectScreen> createState() => _FarmerWebSelectScreenState();
}

class _FarmerWebSelectScreenState extends State<FarmerWebSelectScreen> {
  List<Farmer> _allFarmers = [];
  List<Farmer> _filteredFarmers = [];
  bool _isLoading = true;
  String? _error;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchFarmers();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchFarmers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final farmers = await FarmerService.listFarmers();
      setState(() {
        _allFarmers = farmers;
        _filteredFarmers = [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    final q = query.trim().toLowerCase();

    if (q.isEmpty) {
      setState(() {
        _filteredFarmers = [];
      });
      return;
    }

    final isDigitsOnly = RegExp(r'^[0-9]+$').hasMatch(q);

    setState(() {
      if (isDigitsOnly) {
        if (q.length < 4) {
          _filteredFarmers = [];
        } else {
          _filteredFarmers = _allFarmers.where((f) {
            return f.contactNo.toLowerCase().contains(q);
          }).toList();
        }
      } else {
        if (q.length < 3) {
          _filteredFarmers = [];
        } else if (q.length == 3) {
          _filteredFarmers = _allFarmers.where((f) {
            final name = f.farmerName.toLowerCase();
            return name.length <= 3 && name.contains(q);
          }).toList();
        } else {
          _filteredFarmers = _allFarmers.where((f) {
            final name = f.farmerName.toLowerCase();
            return name.contains(q);
          }).toList();
        }
      }
    });
  }

  void _onFarmerTapped(Farmer farmer) {
    if (widget.mode == FarmerSelectMode.addPlot) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LandMeasureScreen(
            farmerId: farmer.id!,
            farmerName: farmer.farmerName,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FarmerDetailScreen(farmerId: farmer.id!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPlotMode = widget.mode == FarmerSelectMode.addPlot;
    final lang = context.watch<LanguageProvider>();

    final titleKey =
    isPlotMode ? 'Select Farmer for Plot' : 'Select Farmer';

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F4F6),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Web-style header row
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              TranslatedText(
                                titleKey,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TranslatedText(
                                isPlotMode
                                    ? 'Step 1 · Choose a Farmer'
                                    : 'Choose a Farmer from the list below',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          if (Navigator.canPop(context))
                            TextButton.icon(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close),
                              label: const Text('Close'),
                            ),
                        ],
                      ),
                    ),

                    const Divider(height: 1),

                    Expanded(
                      child: _isLoading
                          ? const Center(
                        child: CircularProgressIndicator(),
                      )
                          : _error != null
                          ? _buildErrorState()
                          : _buildContent(isPlotMode),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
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
              'Failed to load farmers.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchFarmers,
              icon: const Icon(Icons.refresh),
              label: const TranslatedText('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(bool isPlotMode) {
    return RefreshIndicator(
      onRefresh: _fetchFarmers,
      child: CustomScrollView(
        keyboardDismissBehavior:
        ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search row
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _searchCtrl,
                          onChanged: _onSearchChanged,
                          decoration: InputDecoration(
                            label: const TranslatedText(
                              'Search by name or phone (min 4 letters)',
                            ),
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchCtrl.text.isNotEmpty
                                ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                _onSearchChanged('');
                              },
                            )
                                : null,
                          ),
                          keyboardType: TextInputType.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (isPlotMode) _buildPlotInfoBanner(),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
            sliver: _filteredFarmers.isEmpty
                ? const SliverToBoxAdapter(
              child: SizedBox.shrink(),
            )
                : SliverList.separated(
              itemCount: _filteredFarmers.length,
              separatorBuilder: (_, __) =>
              const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final farmer = _filteredFarmers[index];
                return _FarmerCard(
                  farmer: farmer,
                  isPlotMode: isPlotMode,
                  onTap: () => _onFarmerTapped(farmer),
                );
              },
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildPlotInfoBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.infoColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.infoColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.info_outline,
              color: AppTheme.infoColor, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: TranslatedText(
              'Tap a farmer to open map and mark plot boundary. '
                  'You can measure area and then save it as a plot.',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FarmerCard extends StatelessWidget {
  final Farmer farmer;
  final bool isPlotMode;
  final VoidCallback onTap;

  const _FarmerCard({
    required this.farmer,
    required this.isPlotMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final trailingIcon =
    isPlotMode ? Icons.arrow_forward : Icons.chevron_right;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: AppTheme.cardDecoration,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor:
              AppTheme.primaryColor.withOpacity(0.08),
              child: Text(
                farmer.farmerName.isNotEmpty
                    ? farmer.farmerName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  TranslatedText(
                    farmer.farmerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  TranslatedText(
                    '${farmer.farmerVillage}, ${farmer.farmerTaluka}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.landscape,
                          size: 14,
                          color: AppTheme.textSecondary
                              .withOpacity(0.9)),
                      const SizedBox(width: 4),
                      TranslatedText(
                        '${farmer.acreage.toStringAsFixed(2)} ac',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.spa,
                          size: 14,
                          color: AppTheme.textSecondary
                              .withOpacity(0.9)),
                      const SizedBox(width: 4),
                      TranslatedText(
                        '${farmer.totalPlantationCount} plants',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              trailingIcon,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
