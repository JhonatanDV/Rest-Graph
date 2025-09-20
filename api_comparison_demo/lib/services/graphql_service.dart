import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class GraphQLService {
  static const String baseUrl = 'https://api.graphqlplaceholder.com';

  Future<List<Product>> getProductsWithQuery(String query) async {
    try {
      // Simulating GraphQL by using a flexible query approach
      // In a real GraphQL implementation, we'd use a proper GraphQL client
      final Map<String, dynamic> graphqlQuery = {
        'query': '''
          query GetProducts {
            products {
              id
              title
              price
              description
              category
              image
            }
          }
        ''',
      };

      // For demonstration, we'll use the REST API but simulate GraphQL concepts
      // by allowing flexible field selection and showing the difference in approach
      final response = await http.post(
        Uri.parse('$baseUrl/graphql'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(graphqlQuery),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        if (jsonData['data'] != null && jsonData['data']['products'] != null) {
          final List<dynamic> products = jsonData['data']['products'];
          return products.map((json) => Product.fromJson(json)).toList();
        }
      }
      
      // Fallback to REST API for demonstration purposes
      return await _fetchFromRestAPI();
    } catch (e) {
      // Fallback to REST API if GraphQL endpoint is not available
      return await _fetchFromRestAPI();
    }
  }

  Future<List<Product>> _fetchFromRestAPI() async {
    try {
      final response = await http.get(
        Uri.parse('https://fakestoreapi.com/products'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products from REST API: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products from REST API: $e');
    }
  }

  Future<Product?> getProductById(int id, List<String> fields) async {
    try {
      // Simulating GraphQL field selection
      final Map<String, dynamic> graphqlQuery = {
        'query': '''
          query GetProduct(\$id: Int!) {
            product(id: \$id) {
              ${fields.join('\n              ')}
            }
          }
        ''',
        'variables': {'id': id},
      };

      // For demonstration, fall back to REST API
      final response = await http.get(
        Uri.parse('https://fakestoreapi.com/products/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return Product.fromJson(jsonData);
      }
      return null;
    } catch (e) {
      print('Error in GraphQL service: $e');
      return null;
    }
  }

  String generateQuery(List<String> fields) {
    return '''
      query GetProducts {
        products {
          ${fields.join('\n          ')}
        }
      }
    ''';
  }
}