import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FFAppState extends ChangeNotifier {
  static FFAppState _instance = FFAppState._internal();

  factory FFAppState() {
    return _instance;
  }

  FFAppState._internal();

  static void reset() {
    _instance = FFAppState._internal();
  }

  Future initializePersistedState() async {
    prefs = await SharedPreferences.getInstance();
    _isPasscodeEnabled = prefs.getBool('ff_isPasscodeEnabled') ?? false;
    _appPasscode = prefs.getString('ff_appPasscode') ?? '';
  }

  void update(VoidCallback callback) {
    callback();
    notifyListeners();
  }

  late SharedPreferences prefs;

  String _currentMood = 'Peaceful';
  String get currentMood => _currentMood;
  set currentMood(String value) {
    _currentMood = value;
  }

  String _relationshipStartDate = '2021-10-14';
  String get relationshipStartDate => _relationshipStartDate;
  set relationshipStartDate(String value) {
    _relationshipStartDate = value;
  }

  String _anniversaryDate = '2024-10-14';
  String get anniversaryDate => _anniversaryDate;
  set anniversaryDate(String value) {
    _anniversaryDate = value;
  }

  String _activeMemoryFilter = 'All';
  String get activeMemoryFilter => _activeMemoryFilter;
  set activeMemoryFilter(String value) {
    _activeMemoryFilter = value;
  }

  String _chatDraft = '';
  String get chatDraft => _chatDraft;
  set chatDraft(String value) {
    _chatDraft = value;
  }

  bool _isPasscodeEnabled = false;
  bool get isPasscodeEnabled => _isPasscodeEnabled;
  set isPasscodeEnabled(bool value) {
    _isPasscodeEnabled = value;
    prefs.setBool('ff_isPasscodeEnabled', value);
  }

  String _appPasscode = '';
  String get appPasscode => _appPasscode;
  set appPasscode(String value) {
    _appPasscode = value;
    prefs.setString('ff_appPasscode', value);
  }

  bool _isAppUnlocked = false;
  bool get isAppUnlocked => _isAppUnlocked;
  set isAppUnlocked(bool value) {
    _isAppUnlocked = value;
    notifyListeners();
  }
}
