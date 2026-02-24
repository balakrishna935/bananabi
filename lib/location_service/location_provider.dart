import 'package:flutter/foundation.dart';
import 'location_service.dart';

class LocationProvider extends ChangeNotifier {
  final LocationService _service;

  LocationProvider(this._service) {
    debugPrint('LocationProvider created, calling _init()');
    _init();
  }

  List<StateModel> states = [];
  List<DistrictModel> allDistricts = [];
  List<DistrictModel> districts = [];
  List<TalukaModel> talukas = [];
  List<VillageModel> villages = [];

  StateModel? selectedState;
  DistrictModel? selectedDistrict;
  TalukaModel? selectedTaluka;
  VillageModel? selectedVillage;

  bool loadingStates = false;
  bool loadingDistricts = false;
  bool loadingTalukas = false;
  bool loadingVillages = false;

  String? error;

  Future<void> _init() async {
    await loadStates();
    await loadAllDistricts();
  }

  Future<void> loadStates() async {
    try {
      loadingStates = true;
      error = null;
      notifyListeners();
      states = await _service.getStates();
    } catch (e, st) {
      error = e.toString();
      debugPrint('loadStates error: $e\n$st');
    } finally {
      loadingStates = false;
      notifyListeners();
    }
  }

  Future<void> loadAllDistricts() async {
    try {
      loadingDistricts = true;
      error = null;
      notifyListeners();
      allDistricts = await _service.getDistricts();
    } catch (e, st) {
      error = e.toString();
      debugPrint('loadAllDistricts error: $e\n$st');
    } finally {
      loadingDistricts = false;
      notifyListeners();
    }
  }

  void selectState(StateModel? state) {
    selectedState = state;
    selectedDistrict = null;
    selectedTaluka = null;
    selectedVillage = null;
    talukas = [];
    villages = [];

    if (state == null) {
      districts = [];
    } else {
      districts = allDistricts.where((d) => d.state == state.id).toList();
    }
    notifyListeners();
  }

  Future<void> selectDistrict(DistrictModel? district) async {
    selectedDistrict = district;
    selectedTaluka = null;
    selectedVillage = null;
    talukas = [];
    villages = [];
    notifyListeners();

    if (district == null) return;

    try {
      loadingTalukas = true;
      error = null;
      notifyListeners();
      talukas = await _service.getTalukas(districtCode: district.code);
    } catch (e, st) {
      error = e.toString();
      debugPrint('selectDistrict error: $e\n$st');
    } finally {
      loadingTalukas = false;
      notifyListeners();
    }
  }

  Future<void> selectTaluka(TalukaModel? taluka) async {
    selectedTaluka = taluka;
    selectedVillage = null;
    villages = [];
    notifyListeners();

    if (taluka == null) return;

    try {
      loadingVillages = true;
      error = null;
      notifyListeners();
      villages = await _service.getVillages(talukaCode: taluka.code);
    } catch (e, st) {
      error = e.toString();
      debugPrint('selectTaluka error: $e\n$st');
    } finally {
      loadingVillages = false;
      notifyListeners();
    }
  }

  void selectVillage(VillageModel? village) {
    selectedVillage = village;
    notifyListeners();
  }
}
