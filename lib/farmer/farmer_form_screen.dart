import 'dart:io';

import 'package:bananabi/theme/app_theme.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../acres_input_formatter.dart';
import '../localizations/static_localizations.dart';
import '../location_service/location_provider.dart';
import '../location_service/location_service.dart';
import 'farmer_model.dart';
import 'farmer_service.dart';
import '../provider/language_provider.dart';

class FarmerFormScreen extends StatefulWidget {
  final Farmer? farmer;
  final String? initialStateName;
  final String? initialDistrictName;
  final String? initialTalukaName;
  final String? initialVillageName;

  const FarmerFormScreen({
    super.key,
    this.farmer,
    this.initialStateName,
    this.initialDistrictName,
    this.initialTalukaName,
    this.initialVillageName,
  });

  @override
  State<FarmerFormScreen> createState() => FarmerFormScreenState();
}

class FarmerFormScreenState extends State<FarmerFormScreen> {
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

    // initial* are only used as fallback for editing when provider
    // has not yet selected the items. We keep nameEn as the canonical
    // value here but real Marathi comes from API models.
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

    // IMPORTANT: Always send English/Hindi (nameEn) to backend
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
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
      ),
    );
  }

  Widget _buildDateField(
      String labelKey,
      TextEditingController controller,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocationProvider>();
    final lang = context.watch<LanguageProvider>();
    final bool isMarathi = lang.isMarathi;

    if (loc.error != null) {
      return Scaffold(
        appBar: AppBar(
          title: StaticText(
            isEditing ? 'update_farmer' : 'create_farmer',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppTheme.primaryColor,
          centerTitle: true,
        ),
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
        appBar: AppBar(
          title: StaticText(
            isEditing ? 'update_farmer' : 'create_farmer',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppTheme.primaryColor,
          centerTitle: true,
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
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: lang.isTranslating
              ? const Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryColor,
            ),
          )
              : Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const StaticText(
                  'basic_info',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                _buildField(
                  'farmer_name_label',
                  farmerNameCtrl,
                  Icons.person,
                ),
                _buildField(
                  'cluster_name_label',
                  clusterNameCtrl,
                  Icons.grid_view,
                ),
                _buildField(
                  'contact_no_label',
                  contactNoCtrl,
                  Icons.phone,
                  keyboard: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
                const SizedBox(height: 16),
                const StaticText(
                  'location',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),

                // STATE
                DropdownSearch<StateModel>(
                  items: loc.states,
                  selectedItem:
                  loc.selectedState ?? initialState,
                  itemAsString: (s) =>
                  isMarathi ? s.nameLocal : s.nameEn,
                  popupProps: const PopupProps.menu(
                    showSearchBox: true,
                  ),
                  dropdownDecoratorProps: DropDownDecoratorProps(
                    dropdownSearchDecoration:
                    _dropdownDecoration('state_label'),
                  ),
                  onChanged: (value) {
                    initialState = null;
                    loc.selectState(value);
                  },
                  validator: (value) =>
                  value == null ? 'State is required' : null,
                ),
                const SizedBox(height: 12),

                // DISTRICT
                DropdownSearch<DistrictModel>(
                  items: loc.districts,
                  selectedItem:
                  loc.selectedDistrict ?? initialDistrict,
                  itemAsString: (d) =>
                  isMarathi ? d.nameLocal : d.nameEn,
                  popupProps: const PopupProps.menu(
                    showSearchBox: true,
                  ),
                  dropdownDecoratorProps: DropDownDecoratorProps(
                    dropdownSearchDecoration:
                    _dropdownDecoration('district_label'),
                  ),
                  onChanged: (value) {
                    initialDistrict = null;
                    loc.selectDistrict(value);
                  },
                  validator: (value) => value == null
                      ? 'District is required'
                      : null,
                ),
                const SizedBox(height: 12),

                // TALUKA
                DropdownSearch<TalukaModel>(
                  items: loc.talukas,
                  selectedItem:
                  loc.selectedTaluka ?? initialTaluka,
                  itemAsString: (t) =>
                  isMarathi ? t.nameLocal : t.nameEn,
                  popupProps: const PopupProps.menu(
                    showSearchBox: true,
                  ),
                  dropdownDecoratorProps: DropDownDecoratorProps(
                    dropdownSearchDecoration:
                    _dropdownDecoration('taluka_label'),
                  ),
                  onChanged: (value) {
                    initialTaluka = null;
                    loc.selectTaluka(value);
                  },
                  validator: (value) =>
                  value == null ? 'Taluka is required' : null,
                ),
                const SizedBox(height: 12),

                // VILLAGE
                DropdownSearch<VillageModel>(
                  items: loc.villages,
                  selectedItem:
                  loc.selectedVillage ?? initialVillage,
                  itemAsString: (v) =>
                  isMarathi ? v.nameLocal : v.nameEn,
                  popupProps: const PopupProps.menu(
                    showSearchBox: true,
                  ),
                  dropdownDecoratorProps: DropDownDecoratorProps(
                    dropdownSearchDecoration:
                    _dropdownDecoration('village_label'),
                  ),
                  onChanged: (value) {
                    initialVillage = null;
                    loc.selectVillage(value);
                  },
                  validator: (value) =>
                  value == null ? 'Village is required' : null,
                ),

                const SizedBox(height: 16),
                const StaticText(
                  'plantation_details',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                _buildField(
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
                _buildField(
                  'total_plantation_label',
                  plantationCountCtrl,
                  Icons.park,
                  keyboard: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
                _buildDateField(
                  'plantation_date_label',
                  plantationDateCtrl,
                ),
                _buildDateField(
                  'harvesting_date_label',
                  harvestingDateCtrl,
                ),
                _buildField(
                  'remark_label',
                  remarkCtrl,
                  Icons.note,
                  required: false,
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : StaticText(
                      isEditing
                          ? 'update_farmer'
                          : 'create_farmer',
                      style:
                      const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
