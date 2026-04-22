import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/patient_models.dart';
import 'api_service.dart';

class PatientService {
  static const String baseUrl = 'https://sarthiai.duckdns.org/api/users/relatives';

  static Future<http.Response> _sendRequest(Future<http.Response> Function(Map<String, String>) requestFunc) async {
    Map<String, String> headers = await ApiService.getAuthHeaders();
    http.Response response = await requestFunc(headers);

    bool isHtml = response.body.contains('<!DOCTYPE') || response.body.contains('<html');
    
    if (response.statusCode == 401 || isHtml) {
      // Token might be expired or backend redirected to login page. Try to refresh
      final refreshResult = await ApiService.refreshAccessToken();
      if (refreshResult['success'] == true) {
        // Try again with new headers
        headers = await ApiService.getAuthHeaders();
        response = await requestFunc(headers);
        
        // If it's STILL HTML after refresh, the refresh token might be invalid or URL is genuinely 404
        if (response.body.contains('<!DOCTYPE') || response.body.contains('<html')) {
           throw Exception('Session expired or API endpoint invalid. Please log out and log back in.');
        }
      } else {
        throw Exception('Session expired. Please log out and log back in.');
      }
    }
    return response;
  }
  
  // ===================== PATIENTS =====================
  
  /// Get all relatives/patients
  static Future<List<Patient>> getPatients() async {
    final response = await _sendRequest((headers) => 
      http.get(Uri.parse('$baseUrl/'), headers: headers)
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Patient.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load patients: ${response.statusCode} ${response.body}');
    }
  }

  /// Get a single relative/patient by ID
  static Future<Patient> getPatientById(int patientId) async {
    final response = await _sendRequest((headers) => 
      http.get(Uri.parse('$baseUrl/$patientId/'), headers: headers)
    );

    if (response.statusCode == 200) {
      return Patient.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load patient: ${response.statusCode} ${response.body}');
    }
  }

  /// Add a new relative/patient
  static Future<Patient> addPatient(Patient patient) async {
    final response = await _sendRequest((headers) => 
      http.post(
        Uri.parse('$baseUrl/'),
        headers: headers,
        body: jsonEncode(patient.toJson()),
      )
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Patient.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add patient: ${response.statusCode} ${response.body}');
    }
  }

  /// Update an existing relative/patient
  static Future<Patient> updatePatient(int patientId, Map<String, dynamic> updates) async {
    final response = await _sendRequest((headers) => 
      http.patch(
        Uri.parse('$baseUrl/$patientId/'),
        headers: headers,
        body: jsonEncode(updates),
      )
    );

    if (response.statusCode == 200) {
      return Patient.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update patient: ${response.statusCode} ${response.body}');
    }
  }

  /// Delete a relative/patient
  static Future<void> deletePatient(int patientId) async {
    final response = await _sendRequest((headers) => 
      http.delete(Uri.parse('$baseUrl/$patientId/'), headers: headers)
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete patient: ${response.statusCode} ${response.body}');
    }
  }

  // ===================== MEDICINES =====================

  /// Get all medicines for a specific patient
  static Future<List<Medicine>> getMedicines(int patientId) async {
    final response = await _sendRequest((headers) => 
      http.get(Uri.parse('$baseUrl/$patientId/medicines/'), headers: headers)
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Medicine.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load medicines: ${response.statusCode} ${response.body}');
    }
  }

  /// Add a new medicine for a specific patient
  static Future<Medicine> addMedicine(int patientId, Medicine medicine) async {
    final response = await _sendRequest((headers) => 
      http.post(
        Uri.parse('$baseUrl/$patientId/medicines/'),
        headers: headers,
        body: jsonEncode(medicine.toJson()),
      )
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Medicine.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add medicine: ${response.statusCode} ${response.body}');
    }
  }

  /// Delete a specific medicine
  static Future<void> deleteMedicine(int patientId, int medicineId) async {
    final response = await _sendRequest((headers) => 
      http.delete(
        Uri.parse('$baseUrl/$patientId/medicines/$medicineId/'),
        headers: headers,
      )
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete medicine: ${response.statusCode} ${response.body}');
    }
  }

  // ===================== SCHEDULES =====================

  /// Get schedules for a specific medicine
  static Future<List<Schedule>> getSchedules(int patientId, int medicineId) async {
    final response = await _sendRequest((headers) => 
      http.get(
        Uri.parse('$baseUrl/$patientId/medicines/$medicineId/schedules/'),
        headers: headers,
      )
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Schedule.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load schedules: ${response.statusCode} ${response.body}');
    }
  }

  /// Add a new schedule to a specific medicine
  static Future<Schedule> addSchedule(int patientId, int medicineId, Schedule schedule) async {
    final response = await _sendRequest((headers) => 
      http.post(
        Uri.parse('$baseUrl/$patientId/medicines/$medicineId/schedules/'),
        headers: headers,
        body: jsonEncode(schedule.toJson()),
      )
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Schedule.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add schedule: ${response.statusCode} ${response.body}');
    }
  }

  /// Update a schedule
  static Future<Schedule> updateSchedule(int patientId, int medicineId, int scheduleId, Map<String, dynamic> updates) async {
    final response = await _sendRequest((headers) => 
      http.patch(
        Uri.parse('$baseUrl/$patientId/medicines/$medicineId/schedules/$scheduleId/'),
        headers: headers,
        body: jsonEncode(updates),
      )
    );

    if (response.statusCode == 200) {
      return Schedule.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update schedule: ${response.statusCode} ${response.body}');
    }
  }

  /// Delete a schedule
  static Future<void> deleteSchedule(int patientId, int medicineId, int scheduleId) async {
    final response = await _sendRequest((headers) => 
      http.delete(
        Uri.parse('$baseUrl/$patientId/medicines/$medicineId/schedules/$scheduleId/'),
        headers: headers,
      )
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete schedule: ${response.statusCode} ${response.body}');
    }
  }
}
