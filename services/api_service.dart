import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../models/user.dart';
import '../models/watch.dart';

class ApiService {
  // Use 10.0.2.2 for Android emulator, localhost for web/desktop
  static const String _base = "http://10.0.2.2:3000/api";
  static const String baseUrl = "$_base/watches";
  static const String authBase = "$_base/auth";

  // Store token in memory after login
  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }

  static Map<String, String> get _authHeaders => {
    "Content-Type": "application/json",
    if (_token != null) "Authorization": "Bearer $_token",
  };

  // Sign Up
  static Future<User?> signUp(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse("$authBase/signup"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "name": name,
              "email": email,
              "password": password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["user"] != null && data["token"] != null) {
          final user = User.fromJson(data["user"], data["token"]);
          setToken(user.token);
          return user;
        }
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data["msg"] ?? "Sign up failed");
      }
    } on TimeoutException {
      throw Exception("Server not responding. Please try again.");
    } catch (e) {
      rethrow;
    }
    return null;
  }

  // Login
  static Future<User?> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse("$authBase/login"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"email": email, "password": password}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data["user"] != null && data["token"] != null) {
          final user = User.fromJson(data["user"], data["token"]);
          setToken(user.token); // Save token for future requests
          return user;
        }
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data["msg"] ?? "Login failed");
      }
    } on TimeoutException {
      throw Exception("Server not responding. Please try again.");
    } catch (e) {
      rethrow;
    }
    return null;
  }

  // Upload Watch (requires auth token)
  static Future<Watch?> uploadWatch({
    required String name,
    required String brand,
    required double price,
    required String description,
    required int stock,
    required XFile imageFile,
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/add'));

    // Add auth token
    if (_token != null) {
      request.headers['Authorization'] = 'Bearer $_token';
    }

    request.fields['name'] = name;
    request.fields['brand'] = brand;
    request.fields['price'] = price.toString();
    request.fields['description'] = description;
    request.fields['stock'] = stock.toString();
    request.files.add(
      await http.MultipartFile.fromPath('image', imageFile.path),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 201) {
      return Watch.fromJson(jsonDecode(response.body));
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data["error"] ?? "Failed to upload watch");
    }
  }

  // Get All Watches (public)
  static Future<List<Watch>> getAllWatches() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((e) => Watch.fromJson(e)).toList();
      }
    } catch (e) {
      throw Exception("Failed to load watches: $e");
    }
    return [];
  }

  // Delete Watch (requires auth token)
  static Future<bool> deleteWatch(String id) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/$id"),
      headers: _authHeaders,
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data["error"] ?? "Delete failed");
    }
  }

  // Update Watch (requires auth token)
  static Future<Watch?> updateWatch(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: _authHeaders,
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return Watch.fromJson(jsonDecode(response.body));
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body["error"] ?? "Update failed");
    }
  }

  // Change Password (requires auth token)
  static Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final response = await http.post(
      Uri.parse("$authBase/change-password"),
      headers: _authHeaders,
      body: jsonEncode({
        "currentPassword": currentPassword,
        "newPassword": newPassword,
      }),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data["msg"] ?? "Failed to change password");
    }
  }

  static Future<Map<String, dynamic>> createPaypalOrder({
    required List<Map<String, dynamic>> items,
    required double totalAmount,
  }) async {
    final response = await http.post(
      Uri.parse("$_base/paypal/create-order"),
      headers: _authHeaders,
      body: jsonEncode({
        "items": items
            .map(
              (item) => {
                "name": item["name"],
                "brand": item["brand"] ?? "",
                "price": (item["price"] as num).toDouble(),
                "quantity": item["quantity"] as int? ?? 1,
                "image": item["image"] ?? "",
              },
            )
            .toList(),
        "totalAmount": totalAmount,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data["msg"] ?? "Failed to create PayPal order");
    }
  }

  static Future<Map<String, dynamic>> capturePaypalOrder(
    String paypalOrderId,
  ) async {
    final response = await http.post(
      Uri.parse("$_base/paypal/capture-order"),
      headers: _authHeaders,
      body: jsonEncode({"paypalOrderId": paypalOrderId}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data["msg"] ?? "Failed to capture PayPal order");
    }
  }

  //Get Order History
  static Future<List<dynamic>> getOrders() async {
    final response = await http.get(
      Uri.parse("$_base/paypal/orders"),
      headers: _authHeaders,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return [];
  }

  //Add Watch with URL
  static Future<Watch?> addWatchWithUrl({
    required String name,
    required String brand,
    required double price,
    required String description,
    required int stock,
    required String imageUrl,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/add-url"),
      headers: _authHeaders,
      body: jsonEncode({
        "name": name,
        "brand": brand,
        "price": price,
        "description": description,
        "stock": stock,
        "image": imageUrl,
      }),
    );

    if (response.statusCode == 201) {
      return Watch.fromJson(jsonDecode(response.body));
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data["error"] ?? "Failed to add watch");
    }
  }
}
