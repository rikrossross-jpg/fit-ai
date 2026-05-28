// lib/services/workout_history_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/workout_history.dart';
import '../models/user.dart';
import '../models/workout_item.dart';
import 'auth_service.dart';
import 'calorie_calculator.dart';

class WorkoutHistoryService {
  static Uri _u(String path) => Uri.parse('${ApiConfig.apiBaseUrl}$path');

  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw StateError('not authenticated');
    }
    return {
      'Content-Type': 'application/json; charset=utf-8',
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };
  }

  static List<Map<String, dynamic>> _exercisesPayload(List<WorkoutItem> workout) {
    return workout
        .map(
          (w) => {
            'exerciseName': w.exercise.name,
            'sets': w.sets,
            'reps': w.reps,
            'durationSeconds': w.durationSeconds,
          },
        )
        .toList();
  }

  static Future<bool> saveWorkout(
    User user,
    List<WorkoutItem> workout,
    int totalMinutes,
  ) async {
    try {
      final headers = await _headers();
      final totalCalories = CalorieCalculator.calculateTotalCalories(workout, user);
      final res = await http.post(
        _u('/api/workouts'),
        headers: headers,
        body: jsonEncode({
          'totalMinutes': totalMinutes,
          'totalCalories': totalCalories,
          'exercises': _exercisesPayload(workout),
        }),
      );
      return res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  static Future<List<WorkoutHistory>> getWorkoutHistory() async {
    try {
      final headers = await _headers();
      final res = await http.get(_u('/api/workouts'), headers: headers);
      if (res.statusCode != 200) {
        return [];
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final list = data['workouts'] as List<dynamic>? ?? [];
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        return WorkoutHistory.fromApiJson(m);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> getStatistics(User user, {int days = 7}) async {
    try {
      final headers = await _headers();
      final uri = _u('/api/workouts/statistics').replace(
        queryParameters: {'days': '$days'},
      );
      final res = await http.get(uri, headers: headers);
      if (res.statusCode != 200) {
        return _emptyStats(days);
      }
      final raw = jsonDecode(res.body) as Map<String, dynamic>;
      final recent = raw['recentHistory'] as List<dynamic>? ?? [];
      final history = recent
          .map((e) => WorkoutHistory.fromApiJson(e as Map<String, dynamic>))
          .toList();
      return {
        'totalMinutes': _asInt(raw['totalMinutes']),
        'totalCalories': _asInt(raw['totalCalories']),
        'workoutCount': _asInt(raw['workoutCount']),
        'caloriesByDay': raw['caloriesByDay'] ?? {},
        'minutesByDay': raw['minutesByDay'] ?? {},
        'recentHistory': history,
      };
    } catch (_) {
      return _emptyStats(days);
    }
  }

  static Map<String, dynamic> _emptyStats(int days) {
    return {
      'totalMinutes': 0,
      'totalCalories': 0,
      'workoutCount': 0,
      'caloriesByDay': <String, int>{},
      'minutesByDay': <String, int>{},
      'recentHistory': <WorkoutHistory>[],
    };
  }

  static int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.round();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }
}
