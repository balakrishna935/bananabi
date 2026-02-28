import 'package:bananabi/plot/plot_model.dart';
import 'package:bananabi/plot/plot_service.dart';
import 'package:bananabi/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../farmer/farmer_model.dart';
import '../../farmer/farmer_service.dart';
import '../../land_measure_screen.dart';
import '../../widgets.dart';


class PlotWebDetailScreen extends StatefulWidget {
  final int plotId;

  const PlotWebDetailScreen({super.key, required this.plotId});

  @override
  State<PlotWebDetailScreen> createState() => _PlotWebDetailScreenState();
}

class _PlotWebDetailScreenState extends State<PlotWebDetailScreen> {
  late Future<Plot> _plotFuture;

  final Map<int, String> _farmerNameCache = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _plotFuture = PlotService.getPlot(widget.plotId);
  }

  void _refresh() {
    setState(_load);
  }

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

  Future<void> _deletePlot() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const TranslatedText(
          'Delete Plot',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: const TranslatedText(
          'Are you sure you want to delete this plot? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const TranslatedText('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const TranslatedText(
              'Delete',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await PlotService.deletePlot(widget.plotId);
        if (!mounted) return;
        Navigator.pop(context, true);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: TranslatedText('Error: $e')),
        );
      }
    }
  }

  void _openOnMap(Plot plot, String? farmerName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LandMeasureScreen(
          farmerId: plot.farmer,
          farmerName: farmerName,
          existingPlot: plot,
          viewOnly: true,
        ),
      ),
    );
  }

  String _formatDateTimeString(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('dd MMM yyyy, h:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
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
                child: FutureBuilder<Plot>(
                  future: _plotFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: TranslatedText(
                            'Error: ${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    final plot = snapshot.data!;

                    final hasCenterGps = plot.centerLat != null &&
                        plot.centerLng != null &&
                        plot.centerLat != 0 &&
                        plot.centerLng != 0;

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header row (title + close + delete)
                        Padding(
                          padding:
                          const EdgeInsets.fromLTRB(24, 24, 24, 12),
                          child: Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: const [
                                  TranslatedText(
                                    'Plot Details',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  TranslatedText(
                                    'View area, location and GPS details for this plot.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Delete plot',
                                    onPressed: _deletePlot,
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: AppTheme.errorColor,
                                    ),
                                  ),
                                  if (Navigator.canPop(context))
                                    IconButton(
                                      tooltip: 'Close',
                                      onPressed: () =>
                                          Navigator.pop(context),
                                      icon: const Icon(Icons.close),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const Divider(height: 1),

                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      // Header card
                                      Container(
                                        width: double.infinity,
                                        decoration:
                                        AppTheme.cardDecoration,
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding:
                                              const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: AppTheme.primaryColor
                                                    .withOpacity(0.08),
                                                borderRadius:
                                                BorderRadius.circular(
                                                    12),
                                              ),
                                              child: const Icon(
                                                Icons.grid_on_rounded,
                                                color:
                                                AppTheme.primaryColor,
                                                size: 28,
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,
                                                children: [
                                                  TranslatedText(
                                                    plot.name.isEmpty
                                                        ? 'Unnamed Plot'
                                                        : plot.name,
                                                    maxLines: 1,
                                                    overflow: TextOverflow
                                                        .ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                      FontWeight.bold,
                                                      color: AppTheme
                                                          .textPrimary,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                      height: 4),
                                                  FutureBuilder<String>(
                                                    future: _getFarmerName(
                                                        plot.farmer),
                                                    builder: (context,
                                                        farmerSnap) {
                                                      if (farmerSnap
                                                          .connectionState ==
                                                          ConnectionState
                                                              .waiting) {
                                                        return const SizedBox(
                                                          height: 16,
                                                          width: 16,
                                                          child:
                                                          CircularProgressIndicator(
                                                            strokeWidth:
                                                            2,
                                                          ),
                                                        );
                                                      }
                                                      final farmerLabel =
                                                          farmerSnap.data ??
                                                              'Farmer ID: ${plot.farmer}';
                                                      return TranslatedText(
                                                        farmerLabel,
                                                        maxLines: 1,
                                                        overflow:
                                                        TextOverflow
                                                            .ellipsis,
                                                        style:
                                                        const TextStyle(
                                                          fontSize: 14,
                                                          color: AppTheme
                                                              .textSecondary,
                                                          fontWeight:
                                                          FontWeight
                                                              .w500,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                  const SizedBox(
                                                      height: 6),
                                                  Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.landscape,
                                                        size: 16,
                                                        color: AppTheme
                                                            .textSecondary,
                                                      ),
                                                      const SizedBox(
                                                          width: 4),
                                                      TranslatedText(
                                                        '${plot.areaAcres} acres',
                                                        style:
                                                        const TextStyle(
                                                          fontSize: 13,
                                                          color: AppTheme
                                                              .textSecondary,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(
                                                      height: 4),
                                                  TranslatedText(
                                                    '${plot.village}, ${plot.taluka}, ${plot.district}',
                                                    maxLines: 2,
                                                    overflow: TextOverflow
                                                        .ellipsis,
                                                    style:
                                                    const TextStyle(
                                                      fontSize: 12,
                                                      color: AppTheme
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 20),
                                      AppTheme.sectionLabel(
                                          'Plot Information'),
                                      const SizedBox(height: 8),
                                      Container(
                                        width: double.infinity,
                                        decoration:
                                        AppTheme.cardDecoration,
                                        padding:
                                        const EdgeInsets.all(16),
                                        child: Column(
                                          children: [
                                            _DetailRow(
                                              icon: Icons.landscape,
                                              label: 'Area',
                                              value:
                                              '${plot.areaAcres} acres',
                                            ),
                                            _DetailRow(
                                              icon: Icons.location_on,
                                              label: 'Village',
                                              value: plot.village,
                                            ),
                                            _DetailRow(
                                              icon: Icons.map,
                                              label: 'Taluka',
                                              value: plot.taluka,
                                            ),
                                            _DetailRow(
                                              icon:
                                              Icons.location_city,
                                              label: 'District',
                                              value: plot.district,
                                            ),
                                            if (plot.plantationCount !=
                                                null)
                                              _DetailRow(
                                                icon: Icons.forest,
                                                label:
                                                'Plantation Count',
                                                value: plot
                                                    .plantationCount
                                                    .toString(),
                                              ),
                                            if (plot.createdAt != null)
                                              _DetailRow(
                                                icon: Icons.schedule,
                                                label: 'Created',
                                                value:
                                                _formatDateTimeString(
                                                    plot.createdAt!),
                                              ),
                                            if (plot.updatedAt != null)
                                              _DetailRow(
                                                icon: Icons.update,
                                                label: 'Updated',
                                                value:
                                                _formatDateTimeString(
                                                    plot.updatedAt!),
                                              ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 20),
                                      if (hasCenterGps) ...[
                                        AppTheme.sectionLabel(
                                            'GPS Coordinates'),
                                        const SizedBox(height: 8),
                                        Container(
                                          width: double.infinity,
                                          decoration:
                                          AppTheme.cardDecoration,
                                          padding:
                                          const EdgeInsets.all(16),
                                          child: _CoordRow(
                                            label: 'Center',
                                            lat: plot.centerLat!,
                                            lng: plot.centerLng!,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),

                              // Bottom buttons
                              SafeArea(
                                top: false,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 0, 16, 16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Uncomment if you re‑enable editing
                                      // SizedBox(
                                      //   width: double.infinity,
                                      //   height: 52,
                                      //   child: ElevatedButton.icon(
                                      //     style: ElevatedButton.styleFrom(
                                      //       backgroundColor:
                                      //           AppTheme.primaryColor,
                                      //       shape: RoundedRectangleBorder(
                                      //         borderRadius:
                                      //             BorderRadius.circular(
                                      //                 12),
                                      //       ),
                                      //     ),
                                      //     onPressed: () async {
                                      //       final plot = await _plotFuture;
                                      //       if (!mounted) return;
                                      //       final result =
                                      //           await Navigator.push(
                                      //         context,
                                      //         MaterialPageRoute(
                                      //           builder: (_) =>
                                      //               PlotFormScreen(
                                      //                   plot: plot),
                                      //         ),
                                      //       );
                                      //       if (result == true) _refresh();
                                      //     },
                                      //     icon: const Icon(Icons.edit,
                                      //         color: Colors.white),
                                      //     label: const TranslatedText(
                                      //       'Edit Plot Details',
                                      //       style: TextStyle(
                                      //         fontSize: 15,
                                      //         fontWeight:
                                      //             FontWeight.w600,
                                      //         color: Colors.white,
                                      //       ),
                                      //     ),
                                      //   ),
                                      // ),
                                      if (hasCenterGps)
                                        SizedBox(
                                          width: double.infinity,
                                          height: 52,
                                          child: FutureBuilder<String>(
                                            future: _getFarmerName(
                                                plot.farmer),
                                            builder: (context,
                                                farmerSnap) {
                                              final farmerName =
                                                  farmerSnap.data;
                                              return OutlinedButton.icon(
                                                style: OutlinedButton
                                                    .styleFrom(
                                                  foregroundColor:
                                                  AppTheme
                                                      .primaryColor,
                                                  side: const BorderSide(
                                                    color: AppTheme
                                                        .primaryColor,
                                                    width: 1.6,
                                                  ),
                                                  shape:
                                                  RoundedRectangleBorder(
                                                    borderRadius:
                                                    BorderRadius
                                                        .circular(
                                                        12),
                                                  ),
                                                ),
                                                onPressed: () =>
                                                    _openOnMap(
                                                        plot,
                                                        farmerName),
                                                icon: const Icon(
                                                    Icons
                                                        .map_outlined),
                                                label:
                                                const TranslatedText(
                                                  'Open on Map (view only)',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight:
                                                    FontWeight.w600,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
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
              value,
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

class _CoordRow extends StatelessWidget {
  final String label;
  final double lat;
  final double lng;

  const _CoordRow({
    required this.label,
    required this.lat,
    required this.lng,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.gps_fixed, size: 16, color: AppTheme.infoColor),
          const SizedBox(width: 8),
          SizedBox(
            width: 70,
            child: TranslatedText(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              '${lat.toStringAsFixed(7)}, ${lng.toStringAsFixed(7)}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                fontFamily: 'monospace',
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
