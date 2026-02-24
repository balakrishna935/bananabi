import 'package:bananabi/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../land_measure_screen.dart';
import '../plot/plot_detail_screen.dart';
import '../plot/plot_form_screen.dart';
import '../plot/plot_model.dart';
import '../plot/plot_service.dart';
import '../provider/language_provider.dart';
import '../widgets.dart'; // for TranslatedText
import 'farmer_form_screen.dart';
import 'farmer_model.dart';
import 'farmer_service.dart';

class FarmerDetailScreen extends StatefulWidget {
  final int farmerId;

  const FarmerDetailScreen({super.key, required this.farmerId});

  @override
  State<FarmerDetailScreen> createState() => _FarmerDetailScreenState();
}

class _FarmerDetailScreenState extends State<FarmerDetailScreen> {
  late Future<Farmer> _farmerFuture;
  late Future<List<Plot>> _plotsFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _farmerFuture = FarmerService.getFarmer(widget.farmerId);
    _plotsFuture =
    PlotService.listFarmerPlots(widget.farmerId) as Future<List<Plot>>;
  }

  void _refresh() {
    setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const TranslatedText(
          'Farmer Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,

      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  PlotFormScreen(preselectedFarmerId: widget.farmerId),
            ),
          );
          if (result == true) _refresh();
        },
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add),
        label: const TranslatedText('Add Plot'),
      ),
      body: lang.isTranslating
          ? const Center(
        child: CircularProgressIndicator(
          color: AppTheme.primaryColor,
        ),
      )
          : FutureBuilder<Farmer>(
        future: _farmerFuture,
        builder: (context, farmerSnap) {
          if (farmerSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (farmerSnap.hasError) {
            return Center(
              child: TranslatedText('Error: ${farmerSnap.error}'),
            );
          }
          final farmer = farmerSnap.data!;

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: _FarmerHeaderCard(farmer: farmer),
                  ),
                ),

                // Quick stats row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatChip(
                            icon: Icons.landscape,
                            label: 'Total Acreage',
                            value:
                            '${farmer.acreage.toStringAsFixed(2)} ac',
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatChip(
                            icon: Icons.park,
                            label: 'Total Plants',
                            value: '${farmer.totalPlantationCount}',
                            color: AppTheme.successColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Farmer info card (sensitive fields removed)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Container(
                      decoration: AppTheme.cardDecoration,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TranslatedText(
                            'Farmer Information',
                            style:
                            theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 8),

                          // ONLY these fields now:
                          _DetailRow(
                            icon: Icons.location_on,
                            label: 'Village',
                            value: farmer.farmerVillage,
                          ),
                          const SizedBox(height: 6),
                          const Divider(height: 1),
                          const SizedBox(height: 6),
                          _DetailRow(
                            icon: Icons.calendar_month,
                            label: 'Plantation',
                            value: farmer.plantationDate,
                          ),
                          _DetailRow(
                            icon: Icons.event,
                            label: 'Harvesting',
                            value: farmer.tentativeHarvestingDate,
                          ),
                          if (farmer.remark.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _DetailRow(
                              icon: Icons.notes,
                              label: 'Remark',
                              value: farmer.remark,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // Edit Farmer Details button (commented out for now)
                /*
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const Icon(Icons.edit, color: Colors.white),
                              label: const TranslatedText(
                                'Edit Farmer Details',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () async {
                                final farmer = await _farmerFuture;
                                if (!mounted) return;
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => FarmerFormScreen(
                                      farmer: farmer,
                                      initialStateName: farmer.farmerState,
                                      initialDistrictName:
                                          farmer.farmerDistrict,
                                      initialTalukaName: farmer.farmerTaluka,
                                      initialVillageName: farmer.farmerVillage,
                                    ),
                                  ),
                                );
                                if (result == true) _refresh();
                              },
                            ),
                          ),
                        ),
                      ),
                      */

                // Plots section header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: TranslatedText(
                            'Plots',
                            style:
                            theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Plots list
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    child: FutureBuilder<List<Plot>>(
                      future: _plotsFuture,
                      builder: (context, plotSnap) {
                        if (plotSnap.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        if (plotSnap.hasError) {
                          return const TranslatedText(
                            'Error loading plots.',
                            style:
                            TextStyle(color: AppTheme.errorColor),
                          );
                        }

                        final plots = plotSnap.data ?? [];
                        if (plots.isEmpty) {
                          return Container(
                            width: double.infinity,
                            decoration: AppTheme.cardDecoration,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 26),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.layers_outlined,
                                  size: 42,
                                  color: AppTheme.textSecondary,
                                ),
                                SizedBox(height: 10),
                                TranslatedText(
                                  'No plots added for this farmer yet.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: plots
                              .map(
                                (plot) => _PlotMiniCard(
                              plot: plot,
                              farmerName: farmer.farmerName,
                              onOpenDetail: () async {
                                final result =
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PlotDetailScreen(
                                          plotId: plot.id!,
                                        ),
                                  ),
                                );
                                if (result == true) {
                                  _refresh();
                                }
                              },
                            ),
                          )
                              .toList(),
                        );
                      },
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 80),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FarmerHeaderCard extends StatelessWidget {
  final Farmer farmer;

  const _FarmerHeaderCard({required this.farmer});

  String _formatDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final createdText = _formatDateTime(farmer.createdAt);

    return Container(
      decoration: AppTheme.headerGradient,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white.withOpacity(0.15),
            child: Text(
              farmer.farmerName.isNotEmpty
                  ? farmer.farmerName[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TranslatedText(
                  farmer.farmerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.group_work,
                        size: 16, color: Colors.white70),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TranslatedText(
                        farmer.clusterName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
                if (createdText.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.schedule,
                          size: 14, color: Colors.white70),
                      const SizedBox(width: 4),
                      Expanded(
                        child: TranslatedText(
                          'Created: $createdText',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: AppTheme.cardDecoration.copyWith(
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TranslatedText(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                TranslatedText(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryColor),
          const SizedBox(width: 10),
          SizedBox(
            width: 110,
            child: TranslatedText(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: TranslatedText(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlotMiniCard extends StatelessWidget {
  final Plot plot;
  final String farmerName;
  final VoidCallback onOpenDetail;

  const _PlotMiniCard({
    required this.plot,
    required this.farmerName,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppTheme.cardDecoration.copyWith(
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.18),
          width: 1.2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onOpenDetail,
          child: Row(
            children: [
              Container(
                width: 4,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.layers_outlined,
                          size: 22,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            TranslatedText(
                              plot.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            TranslatedText(
                              '${plot.areaAcres} acres • ${plot.village}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            TranslatedText(
                              farmerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
