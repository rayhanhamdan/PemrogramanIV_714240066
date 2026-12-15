import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../model/contact_model.dart';
import '../model/login_model.dart';

class ApiServices {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://contactsapi-production.up.railway.app',
      connectTimeout: const Duration(seconds: 25),
      receiveTimeout: const Duration(seconds: 25),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  Future<LoginResponse?> login(LoginInput login) async {
    try {
      final response = await _dio.post(
        '/login',
        data: login.toJson(),
      );
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return LoginResponse.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      // Server membalas dengan JSON error (misal 401 / 500)
      if (e.response?.data is Map<String, dynamic>) {
        return LoginResponse.fromJson(e.response!.data as Map<String, dynamic>);
      }
      // Tidak ada respon (tidak ada internet, timeout, server mati)
      debugPrint('Login error: ${e.message}');
      return null;
    }
  }

  Future<Iterable<ContactsModel>?> getAllContact() async {
    try {
      final response = await _dio.get('/contacts');
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final rawList = response.data['data'];
        if (rawList is List) {
          final List<ContactsModel> items = [];
          for (final item in rawList) {
            if (item is Map<String, dynamic>) {
              items.add(ContactsModel.fromJson(item));
            }
          }
          return items;
        }
      }
      debugPrint('getAllContact unexpected status: ${response.statusCode}');
      return null;
    } on DioException catch (e) {
      debugPrint('getAllContact DioException: ${e.type} | ${e.message}');
      return null;
    }
  }

  Future<ContactsModel?> getSingleContact(String id) async {
    try {
      final response = await _dio.get('/contacts/$id');
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final payload = response.data['data'] is Map<String, dynamic>
            ? response.data['data'] as Map<String, dynamic>
            : response.data as Map<String, dynamic>;
        return ContactsModel.fromJson(payload);
      }
      debugPrint('getSingleContact unexpected status: ${response.statusCode}');
      return null;
    } on DioException catch (e) {
      debugPrint('getSingleContact DioException: ${e.type} | ${e.message}');
      return null;
    }
  }

  Future<ContactResponse?> postContact(ContactInput ct) async {
    try {
      final response = await _dio.post('/insert', data: ct.toJson());
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data is Map<String, dynamic>) {
        return ContactResponse.fromJson(response.data as Map<String, dynamic>);
      }
      debugPrint('postContact unexpected status: ${response.statusCode}');
      return null;
    } on DioException catch (e) {
      debugPrint(
        'postContact DioException: ${e.type} | status=${e.response?.statusCode} | data=${e.response?.data} | ${e.message}',
      );
      return null;
    }
  }

  Future<ContactResponse?> putContact(String id, ContactInput ct) async {
    try {
      final response = await _dio.put('/update/$id', data: ct.toJson());
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data is Map<String, dynamic>) {
        return ContactResponse.fromJson(response.data as Map<String, dynamic>);
      }
      debugPrint('putContact unexpected status: ${response.statusCode}');
      return null;
    } on DioException catch (e) {
      debugPrint(
        'putContact DioException: ${e.type} | status=${e.response?.statusCode} | data=${e.response?.data} | ${e.message}',
      );
      return null;
    }
  }

  Future<ContactResponse?> deleteContact(String id) async {
    try {
      final response = await _dio.delete('/delete/$id');
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data is Map<String, dynamic>) {
        return ContactResponse.fromJson(response.data as Map<String, dynamic>);
      }
      debugPrint('deleteContact unexpected status: ${response.statusCode}');
      return null;
    } on DioException catch (e) {
      debugPrint(
        'deleteContact DioException: ${e.type} | status=${e.response?.statusCode} | data=${e.response?.data} | ${e.message}',
      );
      return null;
    }
  }
}