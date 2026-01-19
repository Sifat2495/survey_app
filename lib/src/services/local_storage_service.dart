import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:survey/src/models/survey.dart';

class LocalStorageService {
  static const _surveysKey = 'surveys_v1';
  static const _responsesKey = 'responses_v1';
  final SharedPreferences _prefs;
  LocalStorageService._(this._prefs);

  static Future<LocalStorageService> getInstance() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService._(prefs);
  }

  List<Survey> loadSurveys() {
    final raw = _prefs.getString(_surveysKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => Survey.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveSurveys(List<Survey> surveys) async {
    final raw = jsonEncode(surveys.map((s) => s.toJson()).toList());
    await _prefs.setString(_surveysKey, raw);
  }

  List<ResponseEntry> loadResponses() {
    final raw = _prefs.getString(_responsesKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => ResponseEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addResponse(ResponseEntry resp) async {
    final list = loadResponses();
    list.add(resp);
    final raw = jsonEncode(list.map((r) => r.toJson()).toList());
    await _prefs.setString(_responsesKey, raw);
  }
}
