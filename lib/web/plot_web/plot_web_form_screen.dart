// lib/plot/plot_web_form_screen.dart
import 'package:bananabi/plot/plot_model.dart';
import 'package:bananabi/theme/app_theme.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../farmer/farmer_model.dart';
import '../../farmer/farmer_service.dart';
import '../../land_measure_screen.dart';
import '../../localizations/static_localizations.dart';
import '../../location_service/location_provider.dart';
import '../../location_service/location_service.dart';
import '../../plot/plot_service.dart';
import '../../provider/language_provider.dart';


// Same formatter (copied as‑is)
class AcresInputFormatter extends TextInputFormatter {
  final int maxTotalDigits;
  final int maxDecimalDigits;

  AcresInputFormatter({
    this.maxTotalDigits = 9,
    this.maxDecimalDigits = 2,
  });

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final text = newValue.text;

    if (text.isEmpty) return newValue;
    if (!RegExp(r'^\d*\.?\d*$').hasMatch(text)) {
      return oldValue;
    }

    final digitsOnly = text.replaceAll('.', '');
    if (digitsOnly.length > maxTotalDigits) {
      return oldValue;
    }

    final parts = text.split('.');
    if (parts.length > 1 && parts[1].length > maxDecimalDigits) {
      return oldValue;
    }

    return newValue;
  }
}

class PlotWebFormScreen extends StatefulWidget {
  final Plot? plot;
  final int? preselectedFarmerId;

  const PlotWebFormScreen({
    super.key,
    this.plot,
    this.preselectedFarmerId,
  });

  @override
  State<PlotWebFormScreen> createState() => _PlotWebFormScreenState();
}

class _PlotWebFormScreenState extends State<PlotWebFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  late final TextEditingController _plantationDateCtrl;
  DateTime? _selectedPlantationDate;

  final ValueNotifier<List<Farmer>> _farmersNotifier =
  ValueNotifier<List<Farmer>>([]);
  final ValueNotifier<int?> _selectedFarmerIdNotifier =
  ValueNotifier<int?>(null);

  final TextEditingController _farmerSearchController =
  TextEditingController();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _villageCtrl;
  late final TextEditingController _talukaCtrl;
  late final TextEditingController _districtCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _plantationCtrl;
  late final TextEditingController _centerLatCtrl;
  late final TextEditingController _centerLngCtrl;
  late final TextEditingController _c1LatCtrl;
  late final TextEditingController _c1LngCtrl;
  late final TextEditingController _c2LatCtrl;
  late final TextEditingController _c2LngCtrl;
  late final TextEditingController _c3LatCtrl;
  late final TextEditingController _c3LngCtrl;
  late final TextEditingController _c4LatCtrl;
  late final TextEditingController _c4LngCtrl;

  Map<String, dynamic>? _boundaryGeojson;

  bool get _isEditing => widget.plot != null;
  bool _manualAreaMode = true;

  final List<String> _shortNames = [];

  @override
  void initState() {
    super.initState();
    final p = widget.plot;

    _selectedFarmerIdNotifier.value = p?.farmer ?? widget.preselectedFarmerId;

    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _villageCtrl = TextEditingController(text: p?.village ?? '');
    _talukaCtrl = TextEditingController(text: p?.taluka ?? '');
    _districtCtrl = TextEditingController(text: p?.district ?? '');
    _plantationCtrl =
        TextEditingController(text: p?.plantationCount?.toString() ?? '');
    _areaCtrl = TextEditingController(text: p?.areaAcres ?? '');
    _plantationDateCtrl =
        TextEditingController(text: p?.plantationDate ?? '');

    _centerLatCtrl =
        TextEditingController(text: p?.centerLat?.toString() ?? '');
    _centerLngCtrl =
        TextEditingController(text: p?.centerLng?.toString() ?? '');
    _c1LatCtrl = TextEditingController(text: p?.corner1Lat?.toString() ?? '');
    _c1LngCtrl = TextEditingController(text: p?.corner1Lng?.toString() ?? '');
    _c2LatCtrl = TextEditingController(text: p?.corner2Lat?.toString() ?? '');
    _c2LngCtrl = TextEditingController(text: p?.corner2Lng?.toString() ?? '');
    _c3LatCtrl = TextEditingController(text: p?.corner3Lat?.toString() ?? '');
    _c3LngCtrl = TextEditingController(text: p?.corner3Lng?.toString() ?? '');
    _c4LatCtrl = TextEditingController(text: p?.corner4Lat?.toString() ?? '');
    _c4LngCtrl = TextEditingController(text: p?.corner4Lng?.toString() ?? '');
    _boundaryGeojson = p?.boundaryGeojson;

    _manualAreaMode = _centerLatCtrl.text.isEmpty;

    _loadFarmers();

    if (p?.plantationDate != null && p!.plantationDate!.trim().isNotEmpty) {
      try {
        _selectedPlantationDate = DateTime.parse(p.plantationDate!.trim());
      } catch (_) {
        _selectedPlantationDate = null;
      }
    }
  }

  Future<void> _loadFarmers() async {
    try {
      final farmers = await FarmerService.listFarmers();
      _farmersNotifier.value = farmers;

      _shortNames
        ..clear()
        ..addAll(
          farmers
              .map((f) => f.farmerName.trim())
              .where((name) => name.isNotEmpty && name.length <= 4)
              .map((name) => name.toLowerCase()),
        );
    } catch (e) {
      debugPrint('Error loading farmers: $e');
    }
  }

  @override
  void dispose() {
    _farmersNotifier.dispose();
    _selectedFarmerIdNotifier.dispose();
    _farmerSearchController.dispose();

    _nameCtrl.dispose();
    _villageCtrl.dispose();
    _talukaCtrl.dispose();
    _districtCtrl.dispose();
    _areaCtrl.dispose();
    _plantationCtrl.dispose();
    _plantationDateCtrl.dispose();
    _centerLatCtrl.dispose();
    _centerLngCtrl.dispose();
    _c1LatCtrl.dispose();
    _c1LngCtrl.dispose();
    _c2LatCtrl.dispose();
    _c2LngCtrl.dispose();
    _c3LatCtrl.dispose();
    _c3LngCtrl.dispose();
    _c4LatCtrl.dispose();
    _c4LngCtrl.dispose();
    super.dispose();
  }

  double? _parseDouble(String text) {
    if (text.trim().isEmpty) return null;
    return double.tryParse(text.trim());
  }

  int? _parseInt(String text) {
    if (text.trim().isEmpty) return null;
    return int.tryParse(text.trim());
  }

  String? _validatePlantationDate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }

    DateTime picked;
    try {
      picked = DateTime.parse(text);
    } catch (_) {
      return 'Invalid date format (use YYYY-MM-DD)';
    }

    final today = DateTime.now();
    final todayDateOnly = DateTime(today.year, today.month, today.day);
    final pickedDateOnly =
    DateTime(picked.year, picked.month, picked.day);

    if (pickedDateOnly.isAfter(todayDateOnly)) {
      return 'Plantation date cannot be in the future';
    }

    return null;
  }

  Future<void> _selectPlantationDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime initial =
    _selectedPlantationDate != null &&
        !_selectedPlantationDate!.isAfter(now)
        ? _selectedPlantationDate!
        : now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final DateTime today = DateTime.now();
      final DateTime todayOnly =
      DateTime(today.year, today.month, today.day);
      DateTime pickedDateOnly =
      DateTime(picked.year, picked.month, picked.day);

      if (pickedDateOnly.isAfter(todayOnly)) {
        pickedDateOnly = todayOnly;
      }

      setState(() {
        _selectedPlantationDate = pickedDateOnly;
        _plantationDateCtrl.text =
        '${pickedDateOnly.year}-${pickedDateOnly.month.toString().padLeft(2, '0')}-${pickedDateOnly.day.toString().padLeft(2, '0')}';
      });
    }
  }

  String _normalizeArea(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return trimmed;
    final value = double.tryParse(trimmed);
    if (value == null) return trimmed;
    return value.toStringAsFixed(2);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final farmerId = _selectedFarmerIdNotifier.value;
    if (farmerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a farmer')),
      );
      return;
    }

    final loc = context.read<LocationProvider>();
    if (loc.selectedState == null ||
        loc.selectedDistrict == null ||
        loc.selectedTaluka == null ||
        loc.selectedVillage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select State, District, Taluka and Village'),
        ),
      );
      return;
    }

    _villageCtrl.text = loc.selectedVillage!.nameEn;
    _talukaCtrl.text = loc.selectedTaluka!.nameEn;
    _districtCtrl.text = loc.selectedDistrict!.nameEn;

    setState(() => _isLoading = true);

    final plot = Plot(
      farmer: farmerId,
      name: _nameCtrl.text.trim(),
      village: _villageCtrl.text.trim(),
      taluka: _talukaCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      areaAcres: _normalizeArea(_areaCtrl.text),
      plantationCount: _parseInt(_plantationCtrl.text),
      plantationDate: _plantationDateCtrl.text.trim().isEmpty
          ? null
          : _plantationDateCtrl.text.trim(),
      centerLat: _manualAreaMode ? null : _parseDouble(_centerLatCtrl.text),
      centerLng: _manualAreaMode ? null : _parseDouble(_centerLngCtrl.text),
      corner1Lat: _manualAreaMode ? null : _parseDouble(_c1LatCtrl.text),
      corner1Lng: _manualAreaMode ? null : _parseDouble(_c1LngCtrl.text),
      corner2Lat: _manualAreaMode ? null : _parseDouble(_c2LatCtrl.text),
      corner2Lng: _manualAreaMode ? null : _parseDouble(_c2LngCtrl.text),
      corner3Lat: _manualAreaMode ? null : _parseDouble(_c3LatCtrl.text),
      corner3Lng: _manualAreaMode ? null : _parseDouble(_c3LngCtrl.text),
      corner4Lat: _manualAreaMode ? null : _parseDouble(_c4LatCtrl.text),
      corner4Lng: _manualAreaMode ? null : _parseDouble(_c4LngCtrl.text),
      boundaryGeojson: _manualAreaMode ? null : _boundaryGeojson,
    );

    try {
      if (_isEditing) {
        await PlotService.updatePlot(widget.plot!.id!, plot);
      } else {
        await PlotService.createPlot(plot);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Plot updated!' : 'Plot created!'),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _goToMeasureScreen() async {
    final farmers = _farmersNotifier.value;
    final farmerId = _selectedFarmerIdNotifier.value;
    final farmer = farmers
        .where((f) => f.id == farmerId)
        .cast<Farmer?>()
        .firstWhere((f) => f != null, orElse: () => Farmer.empty());

    final result = await Navigator.push<MeasurementResult?>(
      context,
      MaterialPageRoute(
        builder: (_) => LandMeasureScreen(
          farmerId: farmerId,
          farmerName: farmer?.farmerName,
          existingPlot: widget.plot,
        ),
      ),
    );

    if (result == null) return;

    setState(() {
      _manualAreaMode = false;
      _areaCtrl.text = result.areaAcres.toStringAsFixed(4);
      _centerLatCtrl.text = result.center.latitude.toStringAsFixed(7);
      _centerLngCtrl.text = result.center.longitude.toStringAsFixed(7);

      _c1LatCtrl.text = result.points.isNotEmpty
          ? result.points[0].latitude.toStringAsFixed(7)
          : '';
      _c1LngCtrl.text = result.points.isNotEmpty
          ? result.points[0].longitude.toStringAsFixed(7)
          : '';
      _c2LatCtrl.text = result.points.length > 1
          ? result.points[1].latitude.toStringAsFixed(7)
          : '';
      _c2LngCtrl.text = result.points.length > 1
          ? result.points[1].longitude.toStringAsFixed(7)
          : '';
      _c3LatCtrl.text = result.points.length > 2
          ? result.points[2].latitude.toStringAsFixed(7)
          : '';
      _c3LngCtrl.text = result.points.length > 2
          ? result.points[2].longitude.toStringAsFixed(7)
          : '';
      _c4LatCtrl.text = result.points.length > 3
          ? result.points[3].latitude.toStringAsFixed(7)
          : '';
      _c4LngCtrl.text = result.points.length > 3
          ? result.points[3].longitude.toStringAsFixed(7)
          : '';
      _boundaryGeojson = result.geojson;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocationProvider>();
    final lang = context.watch<LanguageProvider>();
    final bool isMarathi = lang.isMarathi;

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
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 32,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header like web form
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isEditing ? 'Edit Plot' : 'Create Plot',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Add or update plot details below.',
                                style: TextStyle(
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
                      const SizedBox(height: 24),

                      Flexible(
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const StaticText(
                                  'plot_info',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Farmer dropdown
                                ValueListenableBuilder<List<Farmer>>(
                                  valueListenable: _farmersNotifier,
                                  builder: (context, farmers, _) {
                                    return ValueListenableBuilder<int?>(
                                      valueListenable:
                                      _selectedFarmerIdNotifier,
                                      builder: (context, selectedId, __) {
                                        final selectedFarmer = farmers
                                            .where((f) => f.id == selectedId)
                                            .cast<Farmer?>()
                                            .firstWhere(
                                              (f) => f != null,
                                          orElse: () => null,
                                        );

                                        return DropdownSearch<Farmer>(
                                          items: farmers,
                                          selectedItem: selectedFarmer,
                                          itemAsString: (f) => f.farmerName,
                                          filterFn: (farmer, filter) {
                                            final q = (filter ?? '')
                                                .trim()
                                                .toLowerCase();
                                            if (q.isEmpty) {
                                              return false;
                                            }

                                            final isDigitsOnly =
                                            RegExp(r'^[0-9]+$')
                                                .hasMatch(q);

                                            if (isDigitsOnly) {
                                              if (q.length < 5) return false;
                                              return farmer.contactNo
                                                  .toLowerCase()
                                                  .contains(q);
                                            } else {
                                              final name = farmer.farmerName
                                                  .toLowerCase();

                                              if (q.length < 5) {
                                                final exactShortExists =
                                                _shortNames.contains(q);
                                                if (!exactShortExists) {
                                                  return false;
                                                }
                                                return name == q;
                                              }

                                              return name.contains(q);
                                            }
                                          },
                                          popupProps: PopupProps.menu(
                                            showSearchBox: true,
                                            itemBuilder: (context, farmer,
                                                isSelected) {
                                              return ListTile(
                                                title: Text(
                                                    farmer.farmerName),
                                                subtitle: Text(
                                                  '${farmer.contactNo} • ${farmer.farmerVillage}',
                                                ),
                                              );
                                            },
                                            searchFieldProps:
                                            TextFieldProps(
                                              controller:
                                              _farmerSearchController,
                                              decoration:
                                              const InputDecoration(
                                                label: StaticText(
                                                  'search_farmer_hint',
                                                ),
                                              ),
                                            ),
                                          ),
                                          dropdownDecoratorProps:
                                          const DropDownDecoratorProps(
                                            dropdownSearchDecoration:
                                            InputDecoration(
                                              prefixIcon: Icon(Icons.person),
                                              label: StaticText(
                                                  'select_farmer'),
                                            ),
                                          ),
                                          onChanged: (f) {
                                            _selectedFarmerIdNotifier
                                                .value = f?.id;
                                          },
                                          validator: (f) {
                                            if (_selectedFarmerIdNotifier
                                                .value ==
                                                null) {
                                              return 'Please select a farmer';
                                            }
                                            return null;
                                          },
                                        );
                                      },
                                    );
                                  },
                                ),

                                const SizedBox(height: 20),

                                // Location section
                                const StaticText(
                                  'location_section',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                if (loc.loadingStates)
                                  const Center(
                                    child:
                                    CircularProgressIndicator(),
                                  )
                                else
                                  DropdownSearch<StateModel>(
                                    items: loc.states,
                                    selectedItem: loc.selectedState,
                                    itemAsString: (s) =>
                                    isMarathi ? s.nameLocal : s.nameEn,
                                    popupProps:
                                    const PopupProps.menu(
                                      showSearchBox: true,
                                    ),
                                    dropdownDecoratorProps:
                                    DropDownDecoratorProps(
                                      dropdownSearchDecoration:
                                      _dropdownDecoration(
                                          'state_label'),
                                    ),
                                    onChanged: (value) =>
                                        loc.selectState(value),
                                    validator: (value) =>
                                    value == null
                                        ? 'State is required'
                                        : null,
                                  ),

                                const SizedBox(height: 12),

                                if (loc.loadingDistricts &&
                                    loc.states.isEmpty)
                                  const Center(
                                    child:
                                    CircularProgressIndicator(),
                                  )
                                else
                                  DropdownSearch<DistrictModel>(
                                    items: loc.districts,
                                    selectedItem: loc.selectedDistrict,
                                    itemAsString: (d) =>
                                    isMarathi ? d.nameLocal : d.nameEn,
                                    popupProps:
                                    const PopupProps.menu(
                                      showSearchBox: true,
                                    ),
                                    dropdownDecoratorProps:
                                    DropDownDecoratorProps(
                                      dropdownSearchDecoration:
                                      _dropdownDecoration(
                                          'district_label'),
                                    ),
                                    onChanged: (value) =>
                                        loc.selectDistrict(value),
                                    validator: (value) =>
                                    value == null
                                        ? 'District is required'
                                        : null,
                                  ),

                                const SizedBox(height: 12),

                                if (loc.loadingTalukas)
                                  const Center(
                                    child:
                                    CircularProgressIndicator(),
                                  )
                                else
                                  DropdownSearch<TalukaModel>(
                                    items: loc.talukas,
                                    selectedItem: loc.selectedTaluka,
                                    itemAsString: (t) =>
                                    isMarathi ? t.nameLocal : t.nameEn,
                                    popupProps:
                                    const PopupProps.menu(
                                      showSearchBox: true,
                                    ),
                                    dropdownDecoratorProps:
                                    DropDownDecoratorProps(
                                      dropdownSearchDecoration:
                                      _dropdownDecoration(
                                          'taluka_label'),
                                    ),
                                    onChanged: (value) =>
                                        loc.selectTaluka(value),
                                    validator: (value) =>
                                    value == null
                                        ? 'Taluka is required'
                                        : null,
                                  ),

                                const SizedBox(height: 12),

                                if (loc.loadingVillages)
                                  const Center(
                                    child:
                                    CircularProgressIndicator(),
                                  )
                                else
                                  DropdownSearch<VillageModel>(
                                    items: loc.villages,
                                    selectedItem: loc.selectedVillage,
                                    itemAsString: (v) =>
                                    isMarathi ? v.nameLocal : v.nameEn,
                                    popupProps:
                                    const PopupProps.menu(
                                      showSearchBox: true,
                                    ),
                                    dropdownDecoratorProps:
                                    DropDownDecoratorProps(
                                      dropdownSearchDecoration:
                                      _dropdownDecoration(
                                          'village_label'),
                                    ),
                                    onChanged: (value) {
                                      loc.selectVillage(value);
                                      if (value != null) {
                                        _villageCtrl.text =
                                            value.nameEn;
                                      }
                                    },
                                    validator: (value) =>
                                    value == null
                                        ? 'Village is required'
                                        : null,
                                  ),

                                const SizedBox(height: 20),

                                const StaticText(
                                  'area_plantation_section',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                Row(
                                  children: [
                                    Expanded(
                                      child: RadioListTile<bool>(
                                        value: true,
                                        groupValue: _manualAreaMode,
                                        dense: true,
                                        contentPadding:
                                        EdgeInsets.zero,
                                        title: const StaticText(
                                          'enter_acres_manually',
                                          style:
                                          TextStyle(fontSize: 14),
                                        ),
                                        onChanged: (v) {
                                          if (v == null) return;
                                          setState(() =>
                                          _manualAreaMode = v);
                                        },
                                      ),
                                    ),
                                    Expanded(
                                      child: RadioListTile<bool>(
                                        value: false,
                                        groupValue: _manualAreaMode,
                                        dense: true,
                                        contentPadding:
                                        EdgeInsets.zero,
                                        title: const StaticText(
                                          'measure_from_map',
                                          style:
                                          TextStyle(fontSize: 14),
                                        ),
                                        onChanged: (v) {
                                          if (v == null) return;
                                          setState(() =>
                                          _manualAreaMode = v);
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),

                                _buildField(
                                  'area_label',
                                  _areaCtrl,
                                  Icons.landscape,
                                  keyboard:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  inputFormatters: [
                                    AcresInputFormatter(
                                      maxTotalDigits: 9,
                                      maxDecimalDigits: 2,
                                    ),
                                  ],
                                  readOnly: !_manualAreaMode,
                                ),

                                _buildField(
                                  'total_plantation_label',
                                  _plantationCtrl,
                                  Icons.forest,
                                  keyboard: TextInputType.number,
                                ),

                                GestureDetector(
                                  onTap: () =>
                                      _selectPlantationDate(context),
                                  child: AbsorbPointer(
                                    child: _buildField(
                                      'plantation_date_label',
                                      _plantationDateCtrl,
                                      Icons.calendar_today,
                                      required: false,
                                      readOnly: true,
                                      customValidator:
                                      _validatePlantationDate,
                                    ),
                                  ),
                                ),

                                if (!_manualAreaMode) ...[
                                  const SizedBox(height: 20),
                                  const StaticText(
                                    'gps_coordinates_from_map',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  GestureDetector(
                                    onTap: _goToMeasureScreen,
                                    child: Container(
                                      width: double.infinity,
                                      padding:
                                      const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryColor
                                            .withOpacity(0.05),
                                        borderRadius:
                                        BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppTheme.primaryColor
                                              .withOpacity(0.3),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding:
                                            const EdgeInsets.all(
                                                10),
                                            decoration: BoxDecoration(
                                              color:
                                              AppTheme.primaryColor
                                                  .withOpacity(
                                                  0.12),
                                              borderRadius:
                                              BorderRadius
                                                  .circular(12),
                                            ),
                                            child: const Icon(
                                              Icons.map_outlined,
                                              color:
                                              AppTheme.primaryColor,
                                              size: 26,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                const StaticText(
                                                  'view_or_remeasure_on_map',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight:
                                                    FontWeight.w600,
                                                    color: AppTheme
                                                        .textPrimary,
                                                  ),
                                                ),
                                                const SizedBox(
                                                    height: 4),
                                                Text(
                                                  _centerLatCtrl.text
                                                      .isNotEmpty &&
                                                      _centerLngCtrl
                                                          .text
                                                          .isNotEmpty
                                                      ? 'Center: ${_centerLatCtrl.text}, ${_centerLngCtrl.text}'
                                                      : 'Tap to open map and record GPS boundary',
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
                                          const Icon(
                                            Icons.arrow_forward_ios,
                                            size: 16,
                                            color: AppTheme
                                                .textSecondary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildCoordField(
                                          'Center Lat',
                                          _centerLatCtrl,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildCoordField(
                                          'Center Lng',
                                          _centerLngCtrl,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildCoordField(
                                          'C1 Lat',
                                          _c1LatCtrl,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildCoordField(
                                          'C1 Lng',
                                          _c1LngCtrl,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildCoordField(
                                          'C2 Lat',
                                          _c2LatCtrl,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildCoordField(
                                          'C2 Lng',
                                          _c2LngCtrl,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildCoordField(
                                          'C3 Lat',
                                          _c3LatCtrl,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildCoordField(
                                          'C3 Lng',
                                          _c3LngCtrl,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildCoordField(
                                          'C4 Lat',
                                          _c4LatCtrl,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _buildCoordField(
                                          'C4 Lng',
                                          _c4LngCtrl,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],

                                const SizedBox(height: 24),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: SizedBox(
                                    width: 220,
                                    height: 48,
                                    child: ElevatedButton(
                                      onPressed:
                                      _isLoading ? null : _submit,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                        AppTheme.primaryColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: _isLoading
                                          ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child:
                                        CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                          : Text(
                                        _isEditing
                                            ? 'Update Plot'
                                            : 'Create Plot',
                                        style: const TextStyle(
                                            fontSize: 16),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration(String labelKey) {
    return InputDecoration(
      label: StaticText(labelKey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
    );
  }

  Widget _buildField(
      String labelKey,
      TextEditingController controller,
      IconData icon, {
        TextInputType? keyboard,
        bool required = true,
        List<TextInputFormatter>? inputFormatters,
        bool readOnly = false,
        VoidCallback? onTap,
        String? Function(String?)? customValidator,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        inputFormatters: inputFormatters,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          label: StaticText(labelKey),
          prefixIcon: Icon(icon),
        ),
        validator: (value) {
          if (customValidator != null) {
            final err = customValidator(value);
            if (err != null) return err;
          }
          if (required) {
            if (value == null || value.trim().isEmpty) {
              return 'This field is required';
            }
          }
          return null;
        },
      ),
    );
  }

  Widget _buildCoordField(
      String label,
      TextEditingController controller,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        keyboardType: const TextInputType.numberWithOptions(
            decimal: true, signed: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            RegExp(r'[0-9.\-]'),
          ),
        ],
        style: const TextStyle(fontSize: 11),
        decoration: InputDecoration(
          label: Text(label),
          labelStyle: const TextStyle(fontSize: 11),
          isDense: true,
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
        ),
      ),
    );
  }
}
