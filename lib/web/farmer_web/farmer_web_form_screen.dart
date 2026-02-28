import 'dart:io';

import 'package:bananabi/theme/app_theme.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../acres_input_formatter.dart';
import '../../farmer/farmer_model.dart';
import '../../farmer/farmer_service.dart';
import '../../localizations/static_localizations.dart';
import '../../location_service/location_provider.dart';
import '../../location_service/location_service.dart';
import '../../provider/language_provider.dart';


class FarmerWebFormScreen extends StatefulWidget {
  final Farmer? farmer;
  final String? initialStateName;
  final String? initialDistrictName;
  final String? initialTalukaName;
  final String? initialVillageName;

  const FarmerWebFormScreen({
    super.key,
    this.farmer,
    this.initialStateName,
    this.initialDistrictName,
    this.initialTalukaName,
    this.initialVillageName,
  });

  @override
  State<FarmerWebFormScreen> createState() => FarmerWebFormScreenState();
}

class FarmerWebFormScreenState extends State<FarmerWebFormScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool isLoading = false;

  late final TextEditingController clusterNameCtrl;
  late final TextEditingController farmerNameCtrl;
  late final TextEditingController contactNoCtrl;
  late final TextEditingController plantationCountCtrl;
  late final TextEditingController plantationDateCtrl;
  late final TextEditingController harvestingDateCtrl;
  late final TextEditingController remarkCtrl;
  late final TextEditingController acreageCtrl;

  bool get isEditing => widget.farmer != null;

  StateModel? initialState;
  DistrictModel? initialDistrict;
  TalukaModel? initialTaluka;
  VillageModel? initialVillage;

  @override
  void initState() {
    super.initState();
    final f = widget.farmer;

    clusterNameCtrl = TextEditingController(text: f?.clusterName ?? '');
    farmerNameCtrl = TextEditingController(text: f?.farmerName ?? '');
    contactNoCtrl = TextEditingController(text: f?.contactNo ?? '');
    plantationCountCtrl = TextEditingController(
      text: f?.totalPlantationCount != null
          ? f!.totalPlantationCount.toString()
          : '',
    );
    plantationDateCtrl =
        TextEditingController(text: f?.plantationDate ?? '');
    harvestingDateCtrl =
        TextEditingController(text: f?.tentativeHarvestingDate ?? '');
    remarkCtrl = TextEditingController(text: f?.remark ?? '');
    acreageCtrl = TextEditingController(
      text: f?.acreage != null ? f!.acreage.toString() : '',
    );

    if (isEditing) {
      if ((widget.initialStateName ?? '').isNotEmpty) {
        initialState = StateModel(
          id: 0,
          code: '',
          nameEn: widget.initialStateName!,
          nameLocal: widget.initialStateName!,
        );
      }
      if ((widget.initialDistrictName ?? '').isNotEmpty) {
        initialDistrict = DistrictModel(
          id: 0,
          code: '',
          nameEn: widget.initialDistrictName!,
          nameLocal: widget.initialDistrictName!,
          state: 0,
        );
      }
      if ((widget.initialTalukaName ?? '').isNotEmpty) {
        initialTaluka = TalukaModel(
          id: 0,
          code: '',
          nameEn: widget.initialTalukaName!,
          nameLocal: widget.initialTalukaName!,
          district: 0,
        );
      }
      if ((widget.initialVillageName ?? '').isNotEmpty) {
        initialVillage = VillageModel(
          id: 0,
          code: '',
          nameEn: widget.initialVillageName!,
          nameLocal: widget.initialVillageName!,
          taluka: 0,
        );
      }
    }
  }

  @override
  void dispose() {
    clusterNameCtrl.dispose();
    farmerNameCtrl.dispose();
    contactNoCtrl.dispose();
    plantationCountCtrl.dispose();
    plantationDateCtrl.dispose();
    harvestingDateCtrl.dispose();
    remarkCtrl.dispose();
    acreageCtrl.dispose();
    super.dispose();
  }

  Future<void> pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text =
      '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    final loc = context.read<LocationProvider>();

    if (loc.selectedState == null ||
        loc.selectedDistrict == null ||
        loc.selectedTaluka == null ||
        loc.selectedVillage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
          Text('Please select State, District, Taluka and Village'),
        ),
      );
      return;
    }

    final farmer = Farmer(
      clusterName: clusterNameCtrl.text.trim(),
      farmerName: farmerNameCtrl.text.trim(),
      contactNo: contactNoCtrl.text.trim(),
      farmerVillage: loc.selectedVillage!.nameEn,
      farmerTaluka: loc.selectedTaluka!.nameEn,
      farmerDistrict: loc.selectedDistrict!.nameEn,
      farmerState: loc.selectedState!.nameEn,
      totalPlantationCount:
      int.tryParse(plantationCountCtrl.text.trim()) ?? 0,
      plantationDate: plantationDateCtrl.text.trim(),
      tentativeHarvestingDate: harvestingDateCtrl.text.trim(),
      remark: remarkCtrl.text.trim(),
      acreage: double.tryParse(acreageCtrl.text.trim()) ?? 0.0,
    );

    setState(() => isLoading = true);

    try {
      if (isEditing) {
        await FarmerService.updateFarmer(widget.farmer!.id!, farmer);
      } else {
        await FarmerService.createFarmer(farmer);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text(isEditing ? 'Farmer updated!' : 'Farmer created!'),
        ),
      );
      Navigator.pop(context, true);
    } on SocketException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
          Text('Network is offline. Please check your internet.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  InputDecoration _dropdownDecoration(String labelKey) {
    return InputDecoration(
      label: StaticText(labelKey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildField(
      String labelKey,
      TextEditingController controller,
      IconData icon, {
        TextInputType? keyboard,
        int? maxLength,
        int maxLines = 1,
        bool required = true,
        List<TextInputFormatter>? inputFormatters,
      }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLength: maxLength,
      maxLines: maxLines,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        label: StaticText(labelKey),
        prefixIcon: Icon(icon),
        counterText: "",
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      validator: required
          ? (value) {
        if (value == null || value.trim().isEmpty) {
          return 'This field is required';
        }
        return null;
      }
          : null,
    );
  }

  Widget _buildDateField(
      String labelKey,
      TextEditingController controller,
      ) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        label: StaticText(labelKey),
        prefixIcon: const Icon(Icons.calendar_today),
        suffixIcon: IconButton(
          icon: const Icon(Icons.date_range),
          onPressed: () => pickDate(controller),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onTap: () => pickDate(controller),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'This field is required';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocationProvider>();
    final lang = context.watch<LanguageProvider>(); // still used for StaticText localization if needed
    final bool isMarathi = lang.isMarathi;

    if (loc.error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF3F4F6),
        body: Center(
          child: Text(
            loc.error!,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F4F6),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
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
                      // Header row like a web page title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEditing ? 'Edit Farmer' : 'Create Farmer',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Fill the details below to manage farmer records.',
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
                          child: Form(
                            key: formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Basic Information',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Basic info grid
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final isWide = constraints.maxWidth > 700;
                                    if (isWide) {
                                      return Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets.only(right: 12, bottom: 14),
                                              child: _buildField(
                                                'farmer_name_label',
                                                farmerNameCtrl,
                                                Icons.person,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets.only(left: 12, bottom: 14),
                                              child: _buildField(
                                                'cluster_name_label',
                                                clusterNameCtrl,
                                                Icons.grid_view,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    }
                                    return Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 14),
                                          child: _buildField(
                                            'farmer_name_label',
                                            farmerNameCtrl,
                                            Icons.person,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 14),
                                          child: _buildField(
                                            'cluster_name_label',
                                            clusterNameCtrl,
                                            Icons.grid_view,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),

                                Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: _buildField(
                                    'contact_no_label',
                                    contactNoCtrl,
                                    Icons.phone,
                                    keyboard: TextInputType.phone,
                                    maxLength: 10,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 16),
                                const Text(
                                  'Location',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Location grid (State/District/Taluka/Village)
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final isWide = constraints.maxWidth > 900;
                                    final isMedium = constraints.maxWidth > 600;

                                    if (isWide) {
                                      // 2 x 2 grid
                                      return Column(
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.only(
                                                      right: 12, bottom: 12),
                                                  child: DropdownSearch<StateModel>(
                                                    items: loc.states,
                                                    selectedItem: loc.selectedState ??
                                                        initialState,
                                                    itemAsString: (s) => isMarathi
                                                        ? s.nameLocal
                                                        : s.nameEn,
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
                                                    onChanged: (value) {
                                                      initialState = null;
                                                      loc.selectState(value);
                                                    },
                                                    validator: (value) => value ==
                                                        null
                                                        ? 'State is required'
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.only(
                                                      left: 12, bottom: 12),
                                                  child: DropdownSearch<
                                                      DistrictModel>(
                                                    items: loc.districts,
                                                    selectedItem:
                                                    loc.selectedDistrict ??
                                                        initialDistrict,
                                                    itemAsString: (d) => isMarathi
                                                        ? d.nameLocal
                                                        : d.nameEn,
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
                                                    onChanged: (value) {
                                                      initialDistrict = null;
                                                      loc.selectDistrict(value);
                                                    },
                                                    validator: (value) => value ==
                                                        null
                                                        ? 'District is required'
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.only(
                                                      right: 12, bottom: 12),
                                                  child: DropdownSearch<
                                                      TalukaModel>(
                                                    items: loc.talukas,
                                                    selectedItem:
                                                    loc.selectedTaluka ??
                                                        initialTaluka,
                                                    itemAsString: (t) => isMarathi
                                                        ? t.nameLocal
                                                        : t.nameEn,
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
                                                    onChanged: (value) {
                                                      initialTaluka = null;
                                                      loc.selectTaluka(value);
                                                    },
                                                    validator: (value) => value ==
                                                        null
                                                        ? 'Taluka is required'
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.only(
                                                      left: 12, bottom: 12),
                                                  child: DropdownSearch<
                                                      VillageModel>(
                                                    items: loc.villages,
                                                    selectedItem:
                                                    loc.selectedVillage ??
                                                        initialVillage,
                                                    itemAsString: (v) => isMarathi
                                                        ? v.nameLocal
                                                        : v.nameEn,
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
                                                      initialVillage = null;
                                                      loc.selectVillage(value);
                                                    },
                                                    validator: (value) => value ==
                                                        null
                                                        ? 'Village is required'
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      );
                                    }

                                    if (isMedium) {
                                      // two per row
                                      return Column(
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.only(
                                                      right: 12, bottom: 12),
                                                  child: DropdownSearch<StateModel>(
                                                    items: loc.states,
                                                    selectedItem: loc.selectedState ??
                                                        initialState,
                                                    itemAsString: (s) => isMarathi
                                                        ? s.nameLocal
                                                        : s.nameEn,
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
                                                    onChanged: (value) {
                                                      initialState = null;
                                                      loc.selectState(value);
                                                    },
                                                    validator: (value) => value ==
                                                        null
                                                        ? 'State is required'
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.only(
                                                      left: 12, bottom: 12),
                                                  child: DropdownSearch<
                                                      DistrictModel>(
                                                    items: loc.districts,
                                                    selectedItem:
                                                    loc.selectedDistrict ??
                                                        initialDistrict,
                                                    itemAsString: (d) => isMarathi
                                                        ? d.nameLocal
                                                        : d.nameEn,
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
                                                    onChanged: (value) {
                                                      initialDistrict = null;
                                                      loc.selectDistrict(value);
                                                    },
                                                    validator: (value) => value ==
                                                        null
                                                        ? 'District is required'
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.only(
                                                      right: 12, bottom: 12),
                                                  child: DropdownSearch<
                                                      TalukaModel>(
                                                    items: loc.talukas,
                                                    selectedItem:
                                                    loc.selectedTaluka ??
                                                        initialTaluka,
                                                    itemAsString: (t) => isMarathi
                                                        ? t.nameLocal
                                                        : t.nameEn,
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
                                                    onChanged: (value) {
                                                      initialTaluka = null;
                                                      loc.selectTaluka(value);
                                                    },
                                                    validator: (value) => value ==
                                                        null
                                                        ? 'Taluka is required'
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.only(
                                                      left: 12, bottom: 12),
                                                  child: DropdownSearch<
                                                      VillageModel>(
                                                    items: loc.villages,
                                                    selectedItem:
                                                    loc.selectedVillage ??
                                                        initialVillage,
                                                    itemAsString: (v) => isMarathi
                                                        ? v.nameLocal
                                                        : v.nameEn,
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
                                                      initialVillage = null;
                                                      loc.selectVillage(value);
                                                    },
                                                    validator: (value) => value ==
                                                        null
                                                        ? 'Village is required'
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      );
                                    }

                                    // single column (mobile / narrow)
                                    return Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 12),
                                          child: DropdownSearch<StateModel>(
                                            items: loc.states,
                                            selectedItem:
                                            loc.selectedState ??
                                                initialState,
                                            itemAsString: (s) => isMarathi
                                                ? s.nameLocal
                                                : s.nameEn,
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
                                            onChanged: (value) {
                                              initialState = null;
                                              loc.selectState(value);
                                            },
                                            validator: (value) =>
                                            value == null
                                                ? 'State is required'
                                                : null,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 12),
                                          child: DropdownSearch<DistrictModel>(
                                            items: loc.districts,
                                            selectedItem:
                                            loc.selectedDistrict ??
                                                initialDistrict,
                                            itemAsString: (d) => isMarathi
                                                ? d.nameLocal
                                                : d.nameEn,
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
                                            onChanged: (value) {
                                              initialDistrict = null;
                                              loc.selectDistrict(value);
                                            },
                                            validator: (value) =>
                                            value == null
                                                ? 'District is required'
                                                : null,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 12),
                                          child: DropdownSearch<TalukaModel>(
                                            items: loc.talukas,
                                            selectedItem:
                                            loc.selectedTaluka ??
                                                initialTaluka,
                                            itemAsString: (t) => isMarathi
                                                ? t.nameLocal
                                                : t.nameEn,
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
                                            onChanged: (value) {
                                              initialTaluka = null;
                                              loc.selectTaluka(value);
                                            },
                                            validator: (value) =>
                                            value == null
                                                ? 'Taluka is required'
                                                : null,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 12),
                                          child: DropdownSearch<VillageModel>(
                                            items: loc.villages,
                                            selectedItem:
                                            loc.selectedVillage ??
                                                initialVillage,
                                            itemAsString: (v) => isMarathi
                                                ? v.nameLocal
                                                : v.nameEn,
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
                                              initialVillage = null;
                                              loc.selectVillage(value);
                                            },
                                            validator: (value) =>
                                            value == null
                                                ? 'Village is required'
                                                : null,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),

                                const SizedBox(height: 24),
                                const Text(
                                  'Plantation Details',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final isWide = constraints.maxWidth > 700;
                                    if (isWide) {
                                      return Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets.only(right: 12, bottom: 14),
                                              child: _buildField(
                                                'acreage_label',
                                                acreageCtrl,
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
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets.only(left: 12, bottom: 14),
                                              child: _buildField(
                                                'total_plantation_label',
                                                plantationCountCtrl,
                                                Icons.park,
                                                keyboard: TextInputType.number,
                                                inputFormatters: [
                                                  FilteringTextInputFormatter
                                                      .digitsOnly,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    }
                                    return Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 14),
                                          child: _buildField(
                                            'acreage_label',
                                            acreageCtrl,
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
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 14),
                                          child: _buildField(
                                            'total_plantation_label',
                                            plantationCountCtrl,
                                            Icons.park,
                                            keyboard: TextInputType.number,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),

                                Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: _buildDateField(
                                    'plantation_date_label',
                                    plantationDateCtrl,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: _buildDateField(
                                    'harvesting_date_label',
                                    harvestingDateCtrl,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 24),
                                  child: _buildField(
                                    'remark_label',
                                    remarkCtrl,
                                    Icons.note,
                                    required: false,
                                    maxLines: 3,
                                  ),
                                ),

                                Align(
                                  alignment: Alignment.centerRight,
                                  child: SizedBox(
                                    width: 200,
                                    height: 46,
                                    child: ElevatedButton(
                                      onPressed: isLoading ? null : submit,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primaryColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: isLoading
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
                                        isEditing
                                            ? 'Update Farmer'
                                            : 'Create Farmer',
                                        style:
                                        const TextStyle(fontSize: 16),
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
}
