import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'attendance_repository.dart';

class AttendanceProvider extends ChangeNotifier {
  String _volunteerName = '';
  bool _wantsNormalTea = false;
  bool _wantsGreenTea = false;
  bool _wantsLunch = false;
  
  bool _isSubmitting = false;
  String? _errorMessage;

  String _searchQuery = '';
  String _newPermanentName = '';
  
  bool _isAdminMode = false;
  bool _showArchived = false;

  // New selected date & time state
  String _selectedDateString = "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";
  TimeOfDay _manualArrivalTime = TimeOfDay.now();

  // New profile fields state
  String _gender = '';
  String _age = '';
  String _center = '';
  String _family = '';
  String _phone = '';
  String _shirtSize = '';
  String _participantType = '';
  String _serviceStartDate = '';
  String _dob = '';
  String _location = '';

  // Getters
  String get volunteerName => _volunteerName;
  bool get wantsNormalTea => _wantsNormalTea;
  bool get wantsGreenTea => _wantsGreenTea;
  bool get wantsLunch => _wantsLunch;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get newPermanentName => _newPermanentName;
  bool get isAdminMode => _isAdminMode;
  bool get showArchived => _showArchived;
  String get selectedDateString => _selectedDateString;
  TimeOfDay get manualArrivalTime => _manualArrivalTime;

  // Profile getters
  String get gender => _gender;
  String get age => _age;
  String get center => _center;
  String get family => _family;
  String get phone => _phone;
  String get shirtSize => _shirtSize;
  String get participantType => _participantType;
  String get serviceStartDate => _serviceStartDate;
  String get dob => _dob;
  String get location => _location;

  // Setters for selected date & time
  void setSelectedDateString(String date) {
    _selectedDateString = date;
    notifyListeners();
  }

  void setManualArrivalTime(TimeOfDay time) {
    _manualArrivalTime = time;
    notifyListeners();
  }

  // Profile setters
  void setGender(String val) { _gender = val; notifyListeners(); }
  void setAge(String val) { _age = val; notifyListeners(); }
  void setCenter(String val) { _center = val; notifyListeners(); }
  void setFamily(String val) { _family = val; notifyListeners(); }
  void setPhone(String val) { _phone = val; notifyListeners(); }
  void setShirtSize(String val) { _shirtSize = val; notifyListeners(); }
  void setParticipantType(String val) { _participantType = val; notifyListeners(); }
  void setServiceStartDate(String val) { _serviceStartDate = val; notifyListeners(); }
  void setDob(String val) { _dob = val; notifyListeners(); }
  void setLocation(String val) { _location = val; notifyListeners(); }

  void clearProfileFields() {
    _gender = '';
    _age = '';
    _center = '';
    _family = '';
    _phone = '';
    _shirtSize = '';
    _participantType = '';
    _serviceStartDate = '';
    _dob = '';
    _location = '';
    notifyListeners();
  }

  // Setters & state mutators
  void setVolunteerName(String name) {
    _volunteerName = name;
    _errorMessage = null; // Clear error on change
    notifyListeners();
  }

  void setWantsNormalTea(bool value) {
    _wantsNormalTea = value;
    notifyListeners();
  }

  void setWantsGreenTea(bool value) {
    _wantsGreenTea = value;
    notifyListeners();
  }

  void setWantsLunch(bool value) {
    _wantsLunch = value;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setNewPermanentName(String name) {
    _newPermanentName = name;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Reset form fields (usually after a successful check-in)
  void resetForm() {
    _volunteerName = '';
    _wantsNormalTea = false;
    _wantsGreenTea = false;
    _wantsLunch = false;
    _manualArrivalTime = TimeOfDay.now();
    _errorMessage = null;
    notifyListeners();
  }

  /// Submit the registration form. Returns true if successful.
  Future<bool> submitCheckIn(AttendanceRepository repository) async {
    final cleanName = _volunteerName.trim();
    if (cleanName.isEmpty) {
      _errorMessage = 'Please enter a volunteer name.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final dateParts = _selectedDateString.split('-');
      final year = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final day = int.parse(dateParts[2]);
      final arrivalDateTime = DateTime(
        year,
        month,
        day,
        _manualArrivalTime.hour,
        _manualArrivalTime.minute,
      );

      await repository.checkInVolunteer(
        name: cleanName,
        wantsNormalTea: _wantsNormalTea,
        wantsGreenTea: _wantsGreenTea,
        wantsLunch: _wantsLunch,
        arrivalTime: arrivalDateTime,
        date: _selectedDateString,
      );
      resetForm();
      return true;
    } on UnregisteredVolunteerException catch (e) {
      _errorMessage = e.message;
      return false;
    } on DuplicateVolunteerException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: ${e.toString()}';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Register a volunteer permanently. Returns true if successful.
  Future<bool> submitPermanentRegistration(AttendanceRepository repository) async {
    final cleanName = _newPermanentName.trim();
    if (cleanName.isEmpty) {
      _errorMessage = 'Please enter a volunteer name.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.registerPermanentVolunteer(
        name: cleanName,
        gender: _gender.trim().isEmpty ? null : _gender.trim(),
        age: _age.trim().isEmpty ? null : _age.trim(),
        center: _center.trim().isEmpty ? null : _center.trim(),
        family: _family.trim().isEmpty ? null : _family.trim(),
        phone: _phone.trim().isEmpty ? null : _phone.trim(),
        shirtSize: _shirtSize.trim().isEmpty ? null : _shirtSize.trim(),
        participantType: _participantType.trim().isEmpty ? null : _participantType.trim(),
        serviceStartDate: _serviceStartDate.trim().isEmpty ? null : _serviceStartDate.trim(),
        dob: _dob.trim().isEmpty ? null : _dob.trim(),
        location: _location.trim().isEmpty ? null : _location.trim(),
      );
      _newPermanentName = '';
      clearProfileFields();
      return true;
    } on DuplicateVolunteerException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: ${e.toString()}';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Update an existing permanent volunteer. Returns true if successful.
  Future<bool> submitPermanentUpdate({
    required AttendanceRepository repository,
    required int id,
    required String name,
    required String gender,
    required String age,
    required String center,
    required String family,
    required String phone,
    required String shirtSize,
    required String participantType,
    required String serviceStartDate,
    required String dob,
    required String location,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      _errorMessage = 'Please enter a volunteer name.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.updatePermanentVolunteer(
        id: id,
        name: cleanName,
        gender: gender.trim().isEmpty ? null : gender.trim(),
        age: age.trim().isEmpty ? null : age.trim(),
        center: center.trim().isEmpty ? null : center.trim(),
        family: family.trim().isEmpty ? null : family.trim(),
        phone: phone.trim().isEmpty ? null : phone.trim(),
        shirtSize: shirtSize.trim().isEmpty ? null : shirtSize.trim(),
        participantType: participantType.trim().isEmpty ? null : participantType.trim(),
        serviceStartDate: serviceStartDate.trim().isEmpty ? null : serviceStartDate.trim(),
        dob: dob.trim().isEmpty ? null : dob.trim(),
        location: location.trim().isEmpty ? null : location.trim(),
      );
      return true;
    } on DuplicateVolunteerException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: ${e.toString()}';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Pick an Excel file and import volunteers. Returns a success message.
  Future<String> importFromExcel(AttendanceRepository repository) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        throw Exception('No file selected.');
      }

      final file = result.files.first;
      final bytes = file.bytes;
      if (bytes == null) {
        throw Exception('Could not read file data. Please try again.');
      }

      final count = await repository.importRegistryFromExcel(bytes);
      return 'Successfully registered/updated $count volunteers from ${file.name}!';
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String> exportToExcel(AttendanceRepository repository) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final bytes = await repository.exportRegistryToExcel();
      
      String? outputPath;
      bool savedNatively = false;
      bool isCancelled = false;
      try {
        outputPath = await FilePicker.saveFile(
          fileName: 'volunteer_attendance_report.xlsx',
          bytes: bytes,
        );
        if (outputPath != null) {
          savedNatively = true;
        } else {
          isCancelled = true;
        }
      } catch (e) {
        outputPath = null;
      }

      if (isCancelled) {
        return 'Export cancelled by user.';
      }

      if (outputPath == null) {
        Directory? dir;
        try {
          if (Platform.isAndroid) {
            dir = Directory('/storage/emulated/0/Download');
            if (!await dir.exists()) {
              dir = await getExternalStorageDirectory();
            }
          }
        } catch (_) {}
        dir ??= await getApplicationDocumentsDirectory();
        
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        outputPath = '${dir.path}/attendance_report_$timestamp.xlsx';
        
        final outFile = File(outputPath);
        await outFile.writeAsBytes(bytes);
        return 'Report saved to default location: ${outFile.path}';
      }

      if (!Platform.isAndroid) {
        try {
          final outFile = File(outputPath);
          await outFile.writeAsBytes(bytes);
        } catch (_) {}
      }
      
      return 'Report successfully saved to: $outputPath';
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
  void setShowArchived(bool value) {
    _showArchived = value;
    notifyListeners();
  }

  bool unlockAdmin(String pin) {
    if (pin.trim() == '8888') {
      _isAdminMode = true;
      _errorMessage = null;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lockAdmin() {
    _isAdminMode = false;
    _showArchived = false;
    notifyListeners();
  }
}
