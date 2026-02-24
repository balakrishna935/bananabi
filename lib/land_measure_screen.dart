// lib/land_measure_screen.dart
import 'dart:async';

import 'package:bananabi/theme/app_theme.dart';
//import 'package:bananabi/widgets/static_text.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maps_toolkit/maps_toolkit.dart' as mp;

import 'localizations/static_localizations.dart';
import 'plot/plot_form_screen.dart';
import 'plot/plot_model.dart';

// ─── Area Units ───
enum AreaUnit {
  sqMeters('sq m', 'Square Meters', 1.0),
  sqFeet('sq ft', 'Square Feet', 10.7639104),
  sqYards('sq yd', 'Square Yards', 1.19599005),
  acres('ac', 'Acres', 0.000247105),
  hectares('ha', 'Hectares', 0.0001),
  bigha('bigha', 'Bigha', 0.00039537),
  gunta('gunta', 'Gunta', 0.000988421),
  katha('katha', 'Katha', 0.014951),
  cent('cent', 'Cent', 0.024711),
  marla('marla', 'Marla', 0.039537);

  final String short;
  final String label;
  final double factor;
  const AreaUnit(this.short, this.label, this.factor);
}

/// Data class to pass measurement results to PlotFormScreen
class MeasurementResult {
  final List<LatLng> points;
  final double areaSqMeters;
  final double areaAcres;
  final double perimeterMeters;
  final LatLng center;
  final Map<String, dynamic>? geojson;

  MeasurementResult({
    required this.points,
    required this.areaSqMeters,
    required this.areaAcres,
    required this.perimeterMeters,
    required this.center,
    this.geojson,
  });
}

const _mapTypes = {
  'Normal': MapType.normal,
  'Satellite': MapType.satellite,
  'Hybrid': MapType.hybrid,
  'Terrain': MapType.terrain,
};

class LandMeasureScreen extends StatefulWidget {
  final int? farmerId;
  final String? farmerName;
  final Plot? existingPlot; // null for new, non-null when opening from existing
  final bool viewOnly;      // true when opened from PlotDetailScreen

  const LandMeasureScreen({
    super.key,
    this.farmerId,
    this.farmerName,
    this.existingPlot,
    this.viewOnly = false,
  });

  @override
  State<LandMeasureScreen> createState() => _LandMeasureScreenState();
}

class _LandMeasureScreenState extends State<LandMeasureScreen> {
  final Completer<GoogleMapController> _mapController = Completer();
  final List<LatLng> _points = [];
  final Set<Marker> _markers = {};
  final Set<Polygon> _polygons = {};
  final Set<Polyline> _polylines = {};

  LatLng _currentLatLng = const LatLng(12.9716, 77.5946);
  bool _loading = true;
  AreaUnit _selectedAreaUnit = AreaUnit.acres;
  MapType _currentMapType = MapType.hybrid;
  double _areaSqMeters = 0.0;
  double _perimeterMeters = 0.0;
  bool _cardExpanded = true;

  StreamSubscription<ServiceStatus>? _serviceStatusSub;
  bool _isLocationDialogShowing = false;

  bool get _isEditExistingPlot => widget.existingPlot != null;
  bool get _isAddPlotMode => widget.farmerId != null;

  /// Unified: any time screen should be read‑only
  bool get _isViewOnly => widget.viewOnly || _isEditExistingPlot;

  @override
  void initState() {
    super.initState();
    _listenToLocationServiceChanges();
    if (_isEditExistingPlot) {
      _initFromExistingPlot();
    } else {
      _checkLocationAndProceed();
    }
  }

  @override
  void dispose() {
    _serviceStatusSub?.cancel();
    super.dispose();
  }

  // ═════════ LOCATION SERVICE ═════════

  void _listenToLocationServiceChanges() {
    _serviceStatusSub =
        Geolocator.getServiceStatusStream().listen((ServiceStatus status) {
          if (!mounted) return;
          if (status == ServiceStatus.disabled) {
            _showLocationServiceDialog();
          } else if (status == ServiceStatus.enabled) {
            _dismissLocationDialog();
            if (!_isEditExistingPlot) {
              _getCurrentLocation();
            }
          }
        });
  }

  Future<void> _checkLocationAndProceed() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      _showLocationServiceDialog();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    await _fetchPosition();
  }

  void _showLocationServiceDialog() {
    if (_isLocationDialogShowing || !mounted) return;
    _isLocationDialogShowing = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          icon: const Icon(
            Icons.location_off_rounded,
            color: Colors.redAccent,
            size: 48,
          ),
          title: const StaticText(
            'location_off_title',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: const StaticText(
            'location_off_message',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.settings, size: 18),
              label: const StaticText('turn_on_location_button'),
              onPressed: () async {
                await Geolocator.openLocationSettings();
              },
            ),
          ],
        ),
      ),
    ).then((_) {
      _isLocationDialogShowing = false;
    });
  }

  void _dismissLocationDialog() {
    if (_isLocationDialogShowing && mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      _isLocationDialogShowing = false;
    }
  }

  Future<void> _fetchPosition() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
        locationSettings:
        const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;
      setState(() {
        _currentLatLng = LatLng(pos.latitude, pos.longitude);
        _loading = false;
      });
      final controller = await _mapController.future;
      await controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: _currentLatLng, zoom: 18),
      ));
    } catch (e) {
      debugPrint('Error fetching position: $e');
    }
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showLocationServiceDialog();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    await _fetchPosition();
  }

  // ═════════ INIT FROM EXISTING PLOT ═════════

  Future<void> _initFromExistingPlot() async {
    final plot = widget.existingPlot!;
    final List<LatLng> pts = [];

    if (plot.boundaryGeojson != null) {
      try {
        final geom = plot.boundaryGeojson!['geometry'];
        if (geom != null &&
            geom['type'] == 'Polygon' &&
            geom['coordinates'] is List &&
            (geom['coordinates'] as List).isNotEmpty) {
          final List coords = geom['coordinates'][0];
          for (final c in coords) {
            if (c is List && c.length >= 2) {
              final lng = c[0] as num;
              final lat = c[1] as num;
              pts.add(LatLng(lat.toDouble(), lng.toDouble()));
            }
          }
          if (pts.length >= 2 &&
              pts.first.latitude == pts.last.latitude &&
              pts.first.longitude == pts.last.longitude) {
            pts.removeLast();
          }
        }
      } catch (e) {
        debugPrint('Error parsing geojson: $e');
      }
    }

    if (pts.isEmpty) {
      void addCorner(double? lat, double? lng) {
        if (lat != null && lng != null) {
          pts.add(LatLng(lat, lng));
        }
      }

      addCorner(plot.centerLat, plot.centerLng);
      addCorner(plot.corner1Lat, plot.corner1Lng);
      addCorner(plot.corner2Lat, plot.corner2Lng);
      addCorner(plot.corner3Lat, plot.corner3Lng);
      addCorner(plot.corner4Lat, plot.corner4Lng);
    }

    if (pts.isEmpty) {
      await _checkLocationAndProceed();
      return;
    }

    setState(() {
      _points.clear();
      _points.addAll(pts);
      _markers.clear();
      for (int i = 0; i < _points.length; i++) {
        _markers.add(Marker(
          markerId: MarkerId('p${i + 1}'),
          position: _points[i],
          icon: BitmapDescriptor.defaultMarkerWithHue(
            i == 0 ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueRed,
          ),
        ));
      }
      _updateShape();
      _loading = false;
      _currentLatLng = _points.first;
    });

    final controller = await _mapController.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _currentLatLng, zoom: 18),
      ),
    );
  }

  // ═════════ MAP LOGIC ═════════

  void _onMapTap(LatLng position) {
    if (_isViewOnly) return; // cannot add points in view-only mode
    setState(() {
      _points.add(position);
      _markers.add(Marker(
        markerId: MarkerId('p${_points.length}'),
        position: position,
        icon: BitmapDescriptor.defaultMarkerWithHue(
          _points.length == 1
              ? BitmapDescriptor.hueGreen
              : BitmapDescriptor.hueRed,
        ),
      ));
      _updateShape();
    });
  }

  void _updateShape() {
    _polylines.clear();
    _polygons.clear();
    if (_points.length >= 2) {
      _polylines.add(Polyline(
        polylineId: const PolylineId('outline'),
        points: _points,
        color: AppTheme.infoColor,
        width: 3,
      ));
    }
    if (_points.length >= 3) {
      _polygons.add(Polygon(
        polygonId: const PolygonId('area'),
        points: _points,
        fillColor: AppTheme.infoColor.withOpacity(0.25),
        strokeColor: AppTheme.infoColor,
        strokeWidth: 3,
      ));
      _calculate();
    } else {
      _areaSqMeters = 0;
      _perimeterMeters = 0;
    }
  }

  void _calculate() {
    final pts =
    _points.map((p) => mp.LatLng(p.latitude, p.longitude)).toList();
    _areaSqMeters = mp.SphericalUtil.computeArea(pts).toDouble().abs();
    double peri = 0;
    for (int i = 0; i < pts.length; i++) {
      peri += mp.SphericalUtil
          .computeDistanceBetween(pts[i], pts[(i + 1) % pts.length])
          .toDouble();
    }
    _perimeterMeters = peri;
  }

  void _undoLastPoint() {
    if (_isViewOnly) return;
    if (_points.isEmpty) return;
    setState(() {
      _points.removeLast();
      _markers.clear();
      for (int i = 0; i < _points.length; i++) {
        _markers.add(Marker(
          markerId: MarkerId('p${i + 1}'),
          position: _points[i],
          icon: BitmapDescriptor.defaultMarkerWithHue(
            i == 0 ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueRed,
          ),
        ));
      }
      _updateShape();
    });
  }

  void _clearAll() {
    if (_isViewOnly) return;
    setState(() {
      _points.clear();
      _markers.clear();
      _polygons.clear();
      _polylines.clear();
      _areaSqMeters = 0;
      _perimeterMeters = 0;
    });
  }

  String _fmtArea() {
    double v = _areaSqMeters * _selectedAreaUnit.factor;
    if (v == 0) return '0';
    if (v < 0.0001) return v.toStringAsExponential(2);
    if (v < 1) return v.toStringAsFixed(4);
    return v.toStringAsFixed(2);
  }

  String _fmtPerimeter() {
    if (_perimeterMeters == 0) return '0';
    return _perimeterMeters.toStringAsFixed(2);
  }

  LatLng _computeCenter() {
    double latSum = 0, lngSum = 0;
    for (final p in _points) {
      latSum += p.latitude;
      lngSum += p.longitude;
    }
    return LatLng(latSum / _points.length, lngSum / _points.length);
  }

  Map<String, dynamic> _buildGeoJson() {
    final coordinates =
    _points.map((p) => [p.longitude, p.latitude]).toList();
    coordinates.add([_points.first.longitude, _points.first.latitude]);

    return {
      'type': 'Feature',
      'geometry': {
        'type': 'Polygon',
        'coordinates': [coordinates],
      },
      'properties': {
        'area_sq_meters': _areaSqMeters,
        'perimeter_meters': _perimeterMeters,
        'num_points': _points.length,
      },
    };
  }

  void proceedToPlotForm() {
    if (_points.length < 3) return;

    final center = _computeCenter();
    final areaAcres = _areaSqMeters * AreaUnit.acres.factor;
    final geojson = _buildGeoJson();

    final result = MeasurementResult(
      points: List.from(_points),
      areaSqMeters: _areaSqMeters,
      areaAcres: areaAcres,
      perimeterMeters: _perimeterMeters,
      center: center,
      geojson: geojson,
    );

    Navigator.pop(context, result);
  }

  // ═════════ BUILD ═════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(
        child:
        CircularProgressIndicator(color: AppTheme.primaryColor),
      )
          : Stack(
        children: [
          GoogleMap(
            initialCameraPosition:
            CameraPosition(target: _currentLatLng, zoom: 18),
            mapType: _currentMapType,
            myLocationEnabled: !_isViewOnly,
            myLocationButtonEnabled: !_isViewOnly,
            zoomControlsEnabled: false,
            compassEnabled: true,
            onMapCreated: (c) => _mapController.complete(c),
            onTap: _isViewOnly ? null : _onMapTap,
            markers: _markers,
            polygons: _polygons,
            polylines: _polylines,
            scrollGesturesEnabled: true,
            zoomGesturesEnabled: true,
            rotateGesturesEnabled: true,
            tiltGesturesEnabled: true,
          ),

          // Top bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 4,
                left: 8,
                right: 8,
                bottom: 6,
              ),
              decoration: AppTheme.headerGradient,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 22),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StaticText(
                          _isViewOnly
                              ? 'view_plot_boundary_title'
                              : 'measure_land_title',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_isAddPlotMode)
                          Text(
                            'Farmer: ${widget.farmerName ?? "ID ${widget.farmerId}"}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Measurement card
          Positioned(
            top: MediaQuery.of(context).padding.top + 44,
            left: 8,
            right: 60,
            child: Card(
              elevation: 4,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () =>
                    setState(() => _cardExpanded = !_cardExpanded),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.straighten,
                              size: 18,
                              color: AppTheme.surfaceDark),
                          const SizedBox(width: 6),
                          const StaticText(
                            'measurement_title',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.surfaceDark,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${_points.length} pts',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.surfaceDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            _cardExpanded
                                ? Icons.expand_less
                                : Icons.expand_more,
                            size: 22,
                            color: AppTheme.textSecondary,
                          ),
                        ],
                      ),
                      if (!_cardExpanded) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              'A: ${_fmtArea()} ${_selectedAreaUnit.short}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'P: ${_fmtPerimeter()} m',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_cardExpanded) ...[
                        const Divider(height: 12, thickness: 0.5),
                        Row(
                          children: [
                            const Icon(Icons.crop_square,
                                size: 16,
                                color: AppTheme.surfaceDark),
                            const SizedBox(width: 6),
                            const StaticText(
                              'area_label_plain',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _fmtArea(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.surfaceDark,
                              ),
                            ),
                            const Spacer(),
                            SizedBox(
                              height: 34,
                              child: Container(
                                padding:
                                const EdgeInsets.symmetric(
                                    horizontal: 8),
                                decoration: BoxDecoration(
                                  color: AppTheme.dividerColor,
                                  borderRadius:
                                  BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppTheme.borderColor,
                                    width: 0.5,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<AreaUnit>(
                                    value: _selectedAreaUnit,
                                    isDense: true,
                                    icon: const Icon(
                                      Icons.arrow_drop_down,
                                      size: 18,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.surfaceDark,
                                    ),
                                    items: AreaUnit.values
                                        .map(
                                          (u) =>
                                          DropdownMenuItem(
                                            value: u,
                                            child: Text(
                                              u.label,
                                              style:
                                              const TextStyle(
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                    )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() =>
                                        _selectedAreaUnit =
                                            v);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.timeline,
                                size: 16,
                                color: AppTheme.surfaceDark),
                            const SizedBox(width: 6),
                            const StaticText(
                              'perimeter_label_plain',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${_fmtPerimeter()} m',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.surfaceDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Right FABs
          Positioned(
            right: 10,
            top: MediaQuery.of(context).padding.top + 48,
            child: Column(
              children: [
                _miniFab(
                  icon: Icons.layers,
                  heroTag: 'layers',
                  onPressed: _showMapTypePicker,
                ),
                const SizedBox(height: 8),
                _miniFab(
                  icon: Icons.my_location,
                  heroTag: 'loc',
                  onPressed:
                  _isViewOnly ? null : _getCurrentLocation,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: Colors.white, boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, -2),
            ),
          ]),
          child: Row(
            children: [
              _bottomBtn(
                Icons.undo,
                StaticText('undo_label',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    )),
                _isViewOnly ? null : _undoLastPoint,
              ),
              const SizedBox(width: 8),
              _bottomBtn(
                Icons.delete_outline,
                StaticText('clear_label',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    )),
                _isViewOnly ? null : _clearAll,
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                    ),
                    onPressed: (_isViewOnly || _points.length < 3)
                        ? null
                        : proceedToPlotForm,
                    icon: const Icon(Icons.arrow_forward, size: 20),
                    label: const StaticText(
                      'next_plot_form_label',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniFab({
    required IconData icon,
    required String heroTag,
    required VoidCallback? onPressed,
  }) {
    final disabled = onPressed == null;
    return SizedBox(
      width: 40,
      height: 40,
      child: FloatingActionButton(
        heroTag: heroTag,
        mini: true,
        backgroundColor: disabled ? Colors.grey.shade300 : Colors.white,
        elevation: disabled ? 0 : 3,
        onPressed: disabled ? null : onPressed,
        child: Icon(
          icon,
          size: 18,
          color: disabled ? Colors.grey : AppTheme.surfaceDark,
        ),
      ),
    );
  }

  Widget _bottomBtn(
      IconData icon,
      Widget label,
      VoidCallback? onPressed,
      ) {
    final disabled = onPressed == null;
    return Expanded(
      child: SizedBox(
        height: 50,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(
            icon,
            size: 19,
            color: disabled ? Colors.grey : AppTheme.primaryColor,
          ),
          label: label,
          style: OutlinedButton.styleFrom(
            foregroundColor:
            disabled ? Colors.grey : AppTheme.primaryColor,
            side: BorderSide(
              color: disabled ? Colors.grey : AppTheme.primaryColor,
              width: 1.5,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }

  void _showMapTypePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StaticText(
                'map_view_title',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _mapTypes.entries.map((e) {
                  final isSelected = _currentMapType == e.value;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _currentMapType = e.value);
                      Navigator.pop(context);
                    },
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : AppTheme.borderColor,
                              width: isSelected ? 2.5 : 1,
                            ),
                            color: isSelected
                                ? AppTheme.primaryColor
                                .withOpacity(0.1)
                                : AppTheme.dividerColor,
                          ),
                          child: Icon(
                            e.key == 'Normal'
                                ? Icons.map
                                : e.key == 'Satellite'
                                ? Icons.satellite_alt
                                : e.key == 'Hybrid'
                                ? Icons.layers
                                : Icons.terrain,
                            size: 28,
                            color: isSelected
                                ? AppTheme.surfaceDark
                                : AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          e.key,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? AppTheme.surfaceDark
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
