import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  Map<String, dynamic> _userData = {};

  bool get isAuth => _token != null;
  String get role => _userData['role'] ?? 'RUNNER';
  int get userId => _userData['id'] ?? 0;
  int get points => _userData['total_points'] ?? 0;
  String get username => _userData['username'] ?? '';
  
  String get firstName => _userData['first_name'] ?? '';
  String get lastName => _userData['last_name'] ?? '';
  String get email => _userData['email'] ?? '';

 
  Map<String, String> get _headers => 
      {'Authorization': 'Bearer $_token', 'Content-Type': 'application/json'};

  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('token')) return false;
    _token = prefs.getString('token');
    
    final success = await fetchUserData();
    if (!success) await logout();
    notifyListeners();
    return success;
  }

  Future<void> logout() async {
    _token = null;
    _userData = {};
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login/'),
        body: {'username': username, 'password': password},
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _token = data['access'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', _token!);
        
        await fetchUserData();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint(e.toString());
    }
    return false;
  }

  Future<String> register(String u, String e, String p, String r) async {
    final res = await http.post(Uri.parse('$baseUrl/register/'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'username': u, 'email': e, 'password': p, 'role': r}));
    return res.statusCode == 201 ? "OK" : "Błąd: ${res.body}";
  }

  Future<bool> fetchUserData() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/users/me/'), headers: _headers);
      if (res.statusCode == 200) {
        _userData = json.decode(res.body);
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint(e.toString());
    }
    return false;
  }

  Future<bool> updateProfile(String f, String l, String e) async {
    final res = await http.put(
      Uri.parse('$baseUrl/users/update_profile/'), 
      headers: _headers,
      body: json.encode({'first_name': f, 'last_name': l, 'email': e})
    );
    if (res.statusCode == 200) {
      await fetchUserData();
      return true;
    }
    return false;
  }

  Future<bool> changePassword(String oldP, String newP) async {
    final res = await http.post(
      Uri.parse('$baseUrl/users/change_password/'), 
      headers: _headers,
      body: json.encode({'old_password': oldP, 'new_password': newP})
    );
    return res.statusCode == 200;
  }

  // --- API CALLS ---
  Future<List> getMyStudents() async {
    final res = await http.get(Uri.parse('$baseUrl/users/my_students/'), headers: _headers);
    return res.statusCode == 200 ? json.decode(res.body) : [];
  }
  
  Future<List> getAllRunners() async {
    final res = await http.get(Uri.parse('$baseUrl/users/all_runners/'), headers: _headers);
    return res.statusCode == 200 ? json.decode(res.body) : [];
  }

  Future<bool> assignStudent(int id) async {
    final res = await http.post(Uri.parse('$baseUrl/users/$id/assign_student/'), headers: _headers);
    return res.statusCode == 200;
  }

  Future<bool> removeStudent(int id) async {
    final res = await http.post(Uri.parse('$baseUrl/users/$id/remove_student/'), headers: _headers);
    return res.statusCode == 200;
  }

  Future<List> getTrainings({int? userId}) async {
    String url = '$baseUrl/trainings/';
    if (userId != null) url += '?user_id=$userId';
    final res = await http.get(Uri.parse(url), headers: _headers);
    return res.statusCode == 200 ? json.decode(res.body) : [];
  }

  Future<bool> addTraining(Map<String, dynamic> data) async {
    final res = await http.post(Uri.parse('$baseUrl/trainings/'), headers: _headers, body: json.encode(data));
    return res.statusCode == 201;
  }

  // --- NAPRAWIONO: Dodano deleteTraining ---
  Future<bool> deleteTraining(int id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/trainings/$id/'), headers: _headers);
      return res.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<void> completeTraining(int id) async {
    await http.post(Uri.parse('$baseUrl/trainings/$id/complete/'), headers: _headers, body: json.encode({'feeling': 5}));
    await fetchUserData();
    notifyListeners();
  }
  
  Future<Map<String, dynamic>> getStats() async {
    final res = await http.get(Uri.parse('$baseUrl/users/stats/'), headers: _headers);
    return res.statusCode == 200 ? json.decode(res.body) : {};
  }
}