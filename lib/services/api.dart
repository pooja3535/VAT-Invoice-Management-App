import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/supply_model.dart';
class ApiService {
  static const String baseUrl = 'https://dummyjson.com';

  Future<List<SupplierModel>> fetchSuppliers() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/users?limit=30'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
            
        final List users = data['users'] ?? [];
        print('Fetched======================= ${users.length} suppliers from API.');
        return users.map((e) => SupplierModel.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load suppliers: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection. Please check and retry.');
    } on HttpException {
      throw Exception('Server error. Please try again.');
    } catch (e) {
      throw Exception('Something went wrong: $e');
    }
  }
}