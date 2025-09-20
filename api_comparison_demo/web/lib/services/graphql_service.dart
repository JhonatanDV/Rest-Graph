import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class GraphQLResponse {
  final List<Product> products;
  final int responseSize;
  final bool isGraphQL;
  final String usedQuery;
  final String endpoint;

  GraphQLResponse({
    required this.products,
    required this.responseSize,
    required this.isGraphQL,
    required this.usedQuery,
    required this.endpoint,
  });
}

class GraphQLService {
  static const String graphqlUrl = 'https://graphqlzero.almansi.me/api';
  static const String fallbackUrl = 'https://fakestoreapi.com/products';

  Future<GraphQLResponse> getProductsWithQuery(String query) async {
    try {
      // Use GraphQLZero for real GraphQL demonstration
      final Map<String, dynamic> graphqlQuery = {
        'query': '''
          query {
            posts(options: { paginate: { limit: 10 } }) {
              data {
                id
                title
                body
                user {
                  name
                }
              }
            }
          }
        ''',
      };

      final response = await http.post(
        Uri.parse(graphqlUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(graphqlQuery),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        if (jsonData['data'] != null && jsonData['data']['posts'] != null) {
          final List<dynamic> posts = jsonData['data']['posts']['data'];
          final products = posts.map((post) => Product(
            id: post['id'] ?? 0,
            title: _escapeHtml(post['title'] ?? 'No title'),
            price: ((post['id'] ?? 1) * 12.99).toDouble(),
            description: _escapeHtml(post['body'] ?? 'No description'),
            category: 'demo-category',
            image: 'https://via.placeholder.com/150x150/667eea/ffffff?text=Item+${post['id'] ?? 0}',
          )).toList();
          
          return GraphQLResponse(
            products: products,
            responseSize: response.body.length,
            isGraphQL: true,
            usedQuery: query,
            endpoint: 'GraphQL (GraphQLZero API)',
          );
        }
      }
      
      // Fallback to REST API with clear indication
      return await _fetchFromRestAPI(query);
    } catch (e) {
      // Fallback to REST API if GraphQL endpoint is not available
      return await _fetchFromRestAPI(query);
    }
  }

  Future<GraphQLResponse> _fetchFromRestAPI(String originalQuery) async {
    try {
      final response = await http.get(
        Uri.parse(fallbackUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final products = jsonData.map((json) {
          final product = Product.fromJson(json);
          return Product(
            id: product.id,
            title: _escapeHtml(product.title),
            price: product.price,
            description: _escapeHtml(product.description),
            category: _escapeHtml(product.category),
            image: product.image,
          );
        }).toList();
        
        return GraphQLResponse(
          products: products,
          responseSize: response.body.length,
          isGraphQL: false,
          usedQuery: originalQuery,
          endpoint: 'REST Fallback (FakeStoreAPI)',
        );
      } else {
        throw Exception('Failed to load products from REST API: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products from REST API: $e');
    }
  }

  String _escapeHtml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;');
  }

  String generateQuery(List<String> fields) {
    return '''
      query GetPosts {
        posts(options: { paginate: { limit: 10 } }) {
          data {
            ${fields.contains('id') ? 'id' : ''}
            ${fields.contains('title') ? 'title' : ''}
            ${fields.contains('description') ? 'body' : ''}
            ${fields.contains('user') ? 'user { name }' : ''}
          }
        }
      }
    ''';
  }
}