import 'package:flutter/foundation.dart';
import '../../data/doctor_models.dart';
import '../../domain/repositories/doctor_repository.dart';

class DoctorProfileViewModel extends ChangeNotifier {
  final DoctorRepository _repository;

  DoctorProfileViewModel(this._repository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isUpdating = false;
  bool get isUpdating => _isUpdating;

  bool _isLoadingSpecialties = false;
  bool get isLoadingSpecialties => _isLoadingSpecialties;

  bool _isModifyingEducation = false;
  bool get isModifyingEducation => _isModifyingEducation;

  bool _isModifyingExperience = false;
  bool get isModifyingExperience => _isModifyingExperience;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _updateErrorMessage;
  String? get updateErrorMessage => _updateErrorMessage;

  String? _educationErrorMessage;
  String? get educationErrorMessage => _educationErrorMessage;

  String? _experienceErrorMessage;
  String? get experienceErrorMessage => _experienceErrorMessage;

  DoctorProfile? _doctorProfile;
  DoctorProfile? get doctorProfile => _doctorProfile;

  List<Map<String, dynamic>> _specialties = [];
  List<Map<String, dynamic>> get specialties => _specialties;

  Future<void> fetchDoctorProfile({
    String? doctorId,
    String? token,
    bool showLoading = true,
  }) async {
    if (showLoading) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    final targetId = (doctorId != null && doctorId.trim().isNotEmpty)
        ? doctorId.trim()
        : '38';

    final result = await _repository.getDoctorDetails(targetId, token: token);

    if (result.isSuccess && result.data != null) {
      _doctorProfile = result.data;
      _errorMessage = null;
    } else {
      _errorMessage = result.error ?? 'Failed to load doctor profile';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchSpecialties({String? token}) async {
    if (_specialties.isNotEmpty) return;
    _isLoadingSpecialties = true;
    notifyListeners();

    final result = await _repository.getSpecialties(token: token);
    if (result.isSuccess && result.data != null) {
      _specialties = result.data!;
    }

    _isLoadingSpecialties = false;
    notifyListeners();
  }

  Future<bool> updateDoctorProfile({
    required String doctorId,
    required Map<String, dynamic> data,
    String? imagePath,
    String? token,
  }) async {
    _isUpdating = true;
    _updateErrorMessage = null;
    notifyListeners();

    final targetId = doctorId.trim().isNotEmpty ? doctorId.trim() : '38';

    final result = await _repository.updateDoctorProfile(
      targetId,
      data,
      imagePath: imagePath,
      token: token,
    );

    _isUpdating = false;

    if (result.isSuccess && result.data != null) {
      _doctorProfile = result.data;
      _updateErrorMessage = null;
      notifyListeners();
      return true;
    } else {
      _updateErrorMessage = result.error ?? 'Failed to update doctor profile';
      notifyListeners();
      return false;
    }
  }

  Future<bool> addDoctorEducation({
    required Map<String, dynamic> data,
    required String doctorId,
    String? token,
  }) async {
    _isModifyingEducation = true;
    _educationErrorMessage = null;
    notifyListeners();

    final result = await _repository.addEducation(data, token: token);
    _isModifyingEducation = false;

    if (result.isSuccess) {
      _educationErrorMessage = null;
      await fetchDoctorProfile(doctorId: doctorId, showLoading: false);
      return true;
    } else {
      _educationErrorMessage = result.error ?? 'Failed to add education';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDoctorEducation({
    required dynamic id,
    required Map<String, dynamic> data,
    required String doctorId,
    String? token,
  }) async {
    _isModifyingEducation = true;
    _educationErrorMessage = null;
    notifyListeners();

    final result = await _repository.updateEducation(id, data, token: token);
    _isModifyingEducation = false;

    if (result.isSuccess) {
      _educationErrorMessage = null;
      await fetchDoctorProfile(doctorId: doctorId, showLoading: false);
      return true;
    } else {
      _educationErrorMessage = result.error ?? 'Failed to update education';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDoctorEducation({
    required dynamic id,
    required String doctorId,
    String? token,
  }) async {
    _isModifyingEducation = true;
    _educationErrorMessage = null;
    notifyListeners();

    final result = await _repository.deleteEducation(id, token: token);
    _isModifyingEducation = false;

    if (result.isSuccess) {
      _educationErrorMessage = null;
      await fetchDoctorProfile(doctorId: doctorId, showLoading: false);
      return true;
    } else {
      _educationErrorMessage = result.error ?? 'Failed to delete education';
      notifyListeners();
      return false;
    }
  }

  Future<bool> addDoctorExperience({
    required Map<String, dynamic> data,
    required String doctorId,
    String? token,
  }) async {
    _isModifyingExperience = true;
    _experienceErrorMessage = null;
    notifyListeners();

    final result = await _repository.addExperience(data, token: token);
    _isModifyingExperience = false;

    if (result.isSuccess) {
      _experienceErrorMessage = null;
      await fetchDoctorProfile(doctorId: doctorId, showLoading: false);
      return true;
    } else {
      _experienceErrorMessage = result.error ?? 'Failed to add experience';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDoctorExperience({
    required dynamic id,
    required Map<String, dynamic> data,
    required String doctorId,
    String? token,
  }) async {
    _isModifyingExperience = true;
    _experienceErrorMessage = null;
    notifyListeners();

    final result = await _repository.updateExperience(id, data, token: token);
    _isModifyingExperience = false;

    if (result.isSuccess) {
      _experienceErrorMessage = null;
      await fetchDoctorProfile(doctorId: doctorId, showLoading: false);
      return true;
    } else {
      _experienceErrorMessage = result.error ?? 'Failed to update experience';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDoctorExperience({
    required dynamic id,
    required String doctorId,
    String? token,
  }) async {
    _isModifyingExperience = true;
    _experienceErrorMessage = null;
    notifyListeners();

    final result = await _repository.deleteExperience(id, token: token);
    _isModifyingExperience = false;

    if (result.isSuccess) {
      _experienceErrorMessage = null;
      await fetchDoctorProfile(doctorId: doctorId, showLoading: false);
      return true;
    } else {
      _experienceErrorMessage = result.error ?? 'Failed to delete experience';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    _updateErrorMessage = null;
    _educationErrorMessage = null;
    _experienceErrorMessage = null;
    notifyListeners();
  }
}
