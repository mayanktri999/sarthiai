import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';

class ApiService {
  // Replace with your Django backend URL
  static const String baseUrl = 'https://sarthiai.duckdns.org/api';
  
  // Django API endpoints
  static const String signupUrl = '$baseUrl/users/signup/';
  static const String loginUrl = '$baseUrl/users/login/';
  static const String logoutUrl = '$baseUrl/users/logout/';
  static const String refreshTokenUrl = '$baseUrl/users/token/refresh/';
  static const String verifyTokenUrl = '$baseUrl/users/token/verify/';

  // Save token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Get token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Save refresh token
  static Future<void> saveRefreshToken(String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('refresh_token', refreshToken);
  }

  // Get refresh token
  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('refresh_token');
  }

  // Remove token
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Remove refresh token
  static Future<void> removeRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('refresh_token');
  }

  // Save user data
  static Future<void> saveUserData({
    required String name,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setString('user_email', email);
  }

  // Get user name
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name');
  }

  // Get user email
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_email');
  }

  // Remove user data
  static Future<void> removeUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.remove('user_email');
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Django Signup
  static Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(signupUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'phone_number': phone,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      print('Signup Response Status: ${response.statusCode}');
      print('Signup Response Body: ${response.body}');

      // Check if response is HTML (error page)
      if (response.body.contains('<!DOCTYPE') || response.body.contains('<html')) {
        return {
          'success': false,
          'message': 'Server error. Please check your API URL and Django backend.',
          'statusCode': response.statusCode,
        };
      }

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Save access token if provided
        if (data.containsKey('tokens') && data['tokens'] != null && data['tokens'].containsKey('access')) {
          await saveToken(data['tokens']['access']);
        }
        
        // Save refresh token if provided
        if (data.containsKey('tokens') && data['tokens'] != null && data['tokens'].containsKey('refresh')) {
          await saveRefreshToken(data['tokens']['refresh']);
        }
        
        // Save user data
        if (data.containsKey('user') && data['user'] != null) {
          final user = data['user'];
          await saveUserData(
            name: user['name'] ?? '',
            email: user['email'] ?? '',
          );
        }
        
        return {
          'success': true,
          'message': data['message'] ?? 'Signup successful',
          'tokens': data['tokens'],
          'user': data['user'],
        };
      } else {
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Signup failed',
            'statusCode': response.statusCode,
            'errors': data['errors'] ?? data,
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Error ${response.statusCode}: Invalid response format',
            'statusCode': response.statusCode,
          };
        }
      }
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Request timeout. Please check your internet connection.',
      };
    } catch (e) {
      print('Signup Error: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Django Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(loginUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      print('Login Response Status: ${response.statusCode}');
      print('Login Response Body: ${response.body}');

      // Check if response is HTML (error page)
      if (response.body.contains('<!DOCTYPE') || response.body.contains('<html')) {
        return {
          'success': false,
          'message': 'Server error. Please check your API URL and Django backend.',
          'statusCode': response.statusCode,
        };
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Save access token
        if (data.containsKey('tokens') && data['tokens'] != null && data['tokens'].containsKey('access')) {
          await saveToken(data['tokens']['access']);
        }
        
        // Save refresh token
        if (data.containsKey('tokens') && data['tokens'] != null && data['tokens'].containsKey('refresh')) {
          await saveRefreshToken(data['tokens']['refresh']);
        }
        
        // Save user data
        if (data.containsKey('user') && data['user'] != null) {
          final user = data['user'];
          await saveUserData(
            name: user['name'] ?? '',
            email: user['email'] ?? '',
          );
        }
        
        return {
          'success': true,
          'message': data['message'] ?? 'Login successful',
          'tokens': data['tokens'],
          'user': data['user'],
        };
      } else {
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Invalid credentials',
            'statusCode': response.statusCode,
            'errors': data['errors'] ?? data,
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Error ${response.statusCode}: Invalid response format',
            'statusCode': response.statusCode,
          };
        }
      }
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Request timeout. Please check your internet connection.',
      };
    } catch (e) {
      print('Login Error: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Django Logout
  static Future<void> logout() async {
    try {
      final token = await getToken();
      
      if (token != null) {
        final response = await http.post(
          Uri.parse(logoutUrl),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'token': token,
          }),
        ).timeout(const Duration(seconds: 10));
        
        print('Logout Response Status: ${response.statusCode}');
        print('Logout Response Body: ${response.body}');
      }
      
      // Remove local token and user data
      await removeToken();
      await removeRefreshToken();
      await removeUserData();
    } catch (e) {
      // Remove token and user data anyway
      await removeToken();
      await removeRefreshToken();
      await removeUserData();
    }
  }

  // Refresh Access Token
  static Future<Map<String, dynamic>> refreshAccessToken() async {
    try {
      final refreshToken = await getRefreshToken();
      
      if (refreshToken == null) {
        return {
          'success': false,
          'message': 'No refresh token found',
        };
      }

      final response = await http.post(
        Uri.parse(refreshTokenUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'refresh': refreshToken,
        }),
      ).timeout(const Duration(seconds: 10));

      print('Refresh Token Response Status: ${response.statusCode}');
      print('Refresh Token Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Save new access token
        if (data.containsKey('access')) {
          await saveToken(data['access']);
        }
        
        return {
          'success': true,
          'message': 'Token refreshed successfully',
          'access': data['access'],
        };
      } else {
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to refresh token',
            'statusCode': response.statusCode,
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Error ${response.statusCode}: Invalid response format',
            'statusCode': response.statusCode,
          };
        }
      }
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Request timeout. Please check your internet connection.',
      };
    } catch (e) {
      print('Refresh Token Error: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Verify Token
  static Future<Map<String, dynamic>> verifyToken({String? token}) async {
    try {
      final tokenToVerify = token ?? await getToken();
      
      if (tokenToVerify == null) {
        return {
          'success': false,
          'message': 'No token found',
        };
      }

      final response = await http.post(
        Uri.parse(verifyTokenUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'token': tokenToVerify,
        }),
      ).timeout(const Duration(seconds: 10));

      print('Verify Token Response Status: ${response.statusCode}');
      print('Verify Token Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Token is valid',
        };
      } else {
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Token is invalid',
            'statusCode': response.statusCode,
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Error ${response.statusCode}: Invalid response format',
            'statusCode': response.statusCode,
          };
        }
      }
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Request timeout. Please check your internet connection.',
      };
    } catch (e) {
      print('Verify Token Error: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get headers with token
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
