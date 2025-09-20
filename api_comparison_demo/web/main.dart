import 'dart:html';
import 'dart:math';
import '../lib/services/rest_api_service.dart';
import '../lib/services/graphql_service.dart';
import '../lib/models/product.dart';

class ApiComparisonDemo {
  final RestApiService restService = RestApiService();
  final GraphQLService graphqlService = GraphQLService();
  
  Map<String, int> performanceMetrics = {
    'restResponseTime': 0,
    'graphqlResponseTime': 0,
    'restDataSize': 0,
    'graphqlDataSize': 0,
  };

  void init() {
    _setupEventListeners();
    _displayWelcomeMessage();
  }

  void _setupEventListeners() {
    querySelector('#loadRest')?.onClick.listen((_) => loadRestData());
    querySelector('#loadGraphQL')?.onClick.listen((_) => loadGraphQLData());
    querySelector('#compare')?.onClick.listen((_) => compareAPIs());
    querySelector('#clear')?.onClick.listen((_) => clearResults());
  }

  void _displayWelcomeMessage() {
    querySelector('#rest-results')?.innerHtml = '''
      <div style="text-align: center; padding: 2rem; color: #666;">
        <p>Haz clic en "Cargar con REST API" para ver productos usando REST</p>
        <p>La API REST tradicional obtiene toda la información del producto</p>
      </div>
    ''';
    
    querySelector('#graphql-results')?.innerHtml = '''
      <div style="text-align: center; padding: 2rem; color: #666;">
        <p>Haz clic en "Cargar con GraphQL" para ver productos usando GraphQL</p>
        <p>GraphQL permite seleccionar solo los campos necesarios</p>
      </div>
    ''';
  }

  void loadRestData() async {
    _showLoading('rest');
    final startTime = DateTime.now().millisecondsSinceEpoch;
    
    try {
      final products = await restService.getProducts();
      final endTime = DateTime.now().millisecondsSinceEpoch;
      
      performanceMetrics['restResponseTime'] = endTime - startTime;
      performanceMetrics['restDataSize'] = _calculateDataSize(products);
      
      _hideLoading('rest');
      _displayRestResults(products);
      _updatePerformanceMetrics();
    } catch (e) {
      _hideLoading('rest');
      _displayError('rest', 'Error cargando con REST API: \$e');
    }
  }

  void loadGraphQLData() async {
    _showLoading('graphql');
    final startTime = DateTime.now().millisecondsSinceEpoch;
    
    try {
      // Simulate GraphQL field selection - only requesting specific fields
      final query = graphqlService.generateQuery(['id', 'title', 'price', 'category']);
      final products = await graphqlService.getProductsWithQuery(query);
      final endTime = DateTime.now().millisecondsSinceEpoch;
      
      performanceMetrics['graphqlResponseTime'] = endTime - startTime;
      performanceMetrics['graphqlDataSize'] = _calculateDataSize(products);
      
      _hideLoading('graphql');
      _displayGraphQLResults(products, query);
      _updatePerformanceMetrics();
    } catch (e) {
      _hideLoading('graphql');
      _displayError('graphql', 'Error cargando con GraphQL: \$e');
    }
  }

  void compareAPIs() async {
    querySelector('#performance-metrics')?.innerHtml = '''
      <div style="text-align: center; padding: 1rem; color: #667eea;">
        <p>Ejecutando comparación simultánea...</p>
      </div>
    ''';
    
    // Load both APIs simultaneously for comparison
    await Future.wait([
      loadRestData(),
      loadGraphQLData(),
    ]);
    
    _displayComparisonAnalysis();
  }

  void _displayRestResults(List<Product> products) {
    final resultsHtml = StringBuffer();
    resultsHtml.write('''
      <div style="margin-bottom: 1rem; padding: 1rem; background: #e8f4fd; border-radius: 8px;">
        <h4 style="margin: 0; color: #1976d2;">REST API Response</h4>
        <p style="margin: 0.5rem 0; font-size: 0.9rem;">
          <strong>Endpoint:</strong> GET /products<br>
          <strong>Características:</strong> Obtiene todos los campos de todos los productos
        </p>
      </div>
    ''');
    
    for (var product in products.take(5)) {
      resultsHtml.write('''
        <div class="product-card">
          <h4>\${product.title}</h4>
          <div class="price">\$\${product.price.toStringAsFixed(2)}</div>
          <div class="category">\${product.category}</div>
          <p style="font-size: 0.9rem; color: #666; margin-top: 0.5rem;">
            \${product.description.length > 100 ? product.description.substring(0, 100) + '...' : product.description}
          </p>
          <div style="font-size: 0.8rem; color: #999; margin-top: 0.5rem;">
            <strong>Imagen:</strong> \${product.image.length > 50 ? product.image.substring(0, 50) + '...' : product.image}
          </div>
        </div>
      ''');
    }
    
    resultsHtml.write('''
      <div style="text-align: center; margin-top: 1rem; color: #666;">
        <p>Mostrando 5 de \${products.length} productos</p>
        <p style="font-size: 0.8rem;">REST API retorna TODOS los campos para TODOS los productos</p>
      </div>
    ''');
    
    querySelector('#rest-results')?.innerHtml = resultsHtml.toString();
  }

  void _displayGraphQLResults(List<Product> products, String query) {
    final resultsHtml = StringBuffer();
    resultsHtml.write('''
      <div style="margin-bottom: 1rem; padding: 1rem; background: #f3e5f5; border-radius: 8px;">
        <h4 style="margin: 0; color: #7b1fa2;">GraphQL Query</h4>
        <pre style="font-size: 0.8rem; background: #fff; padding: 0.5rem; border-radius: 4px; overflow-x: auto;">\$query</pre>
        <p style="margin: 0.5rem 0; font-size: 0.9rem;">
          <strong>Características:</strong> Solo obtiene los campos solicitados (id, title, price, category)
        </p>
      </div>
    ''');
    
    for (var product in products.take(5)) {
      resultsHtml.write('''
        <div class="product-card">
          <h4>\${product.title}</h4>
          <div class="price">\$\${product.price.toStringAsFixed(2)}</div>
          <div class="category">\${product.category}</div>
          <div style="font-size: 0.8rem; color: #7b1fa2; margin-top: 0.5rem;">
            ✓ Solo campos solicitados: ID, Título, Precio, Categoría
          </div>
          <div style="font-size: 0.8rem; color: #999; margin-top: 0.25rem;">
            ✗ Descripción e imagen no solicitadas (ahorro de datos)
          </div>
        </div>
      ''');
    }
    
    resultsHtml.write('''
      <div style="text-align: center; margin-top: 1rem; color: #666;">
        <p>Mostrando 5 de \${products.length} productos</p>
        <p style="font-size: 0.8rem;">GraphQL permite seleccionar EXACTAMENTE los campos necesarios</p>
      </div>
    ''');
    
    querySelector('#graphql-results')?.innerHtml = resultsHtml.toString();
  }

  void _displayComparisonAnalysis() {
    final restTime = performanceMetrics['restResponseTime']!;
    final graphqlTime = performanceMetrics['graphqlResponseTime']!;
    final restSize = performanceMetrics['restDataSize']!;
    final graphqlSize = performanceMetrics['graphqlDataSize']!;
    
    final timeDifference = (restTime - graphqlTime).abs();
    final sizeDifference = (restSize - graphqlSize).abs();
    
    querySelector('#performance-metrics')?.innerHtml = '''
      <div class="metric">
        <strong>Tiempo de Respuesta REST:</strong>
        <span>\${restTime}ms</span>
      </div>
      <div class="metric">
        <strong>Tiempo de Respuesta GraphQL:</strong>
        <span>\${graphqlTime}ms</span>
      </div>
      <div class="metric">
        <strong>Diferencia de Tiempo:</strong>
        <span>\${timeDifference}ms (\${restTime > graphqlTime ? 'GraphQL más rápido' : 'REST más rápido'})</span>
      </div>
      <div class="metric">
        <strong>Tamaño de Datos REST:</strong>
        <span>~\${restSize} caracteres</span>
      </div>
      <div class="metric">
        <strong>Tamaño de Datos GraphQL:</strong>
        <span>~\${graphqlSize} caracteres</span>
      </div>
      <div class="metric">
        <strong>Ahorro de Datos:</strong>
        <span>\${sizeDifference} caracteres (\${((sizeDifference / restSize) * 100).toStringAsFixed(1)}% menos)</span>
      </div>
      
      <div style="margin-top: 1.5rem; padding: 1rem; background: #f8f9fa; border-radius: 8px;">
        <h4 style="margin: 0 0 1rem 0; color: #333;">Análisis de Resultados:</h4>
        <ul style="margin: 0; padding-left: 1.5rem; color: #666;">
          <li><strong>REST API:</strong> Obtiene todos los campos disponibles, mayor transferencia de datos</li>
          <li><strong>GraphQL:</strong> Solo obtiene campos específicos, menor transferencia de datos</li>
          <li><strong>Ventaja GraphQL:</strong> Flexibilidad para solicitar exactamente lo que necesitas</li>
          <li><strong>Ventaja REST:</strong> Simplicidad y caching más directo</li>
        </ul>
      </div>
    ''';
  }

  void clearResults() {
    querySelector('#rest-results')?.innerHtml = '';
    querySelector('#graphql-results')?.innerHtml = '';
    querySelector('#performance-metrics')?.innerHtml = '';
    _displayWelcomeMessage();
    
    performanceMetrics = {
      'restResponseTime': 0,
      'graphqlResponseTime': 0,
      'restDataSize': 0,
      'graphqlDataSize': 0,
    };
  }

  void _showLoading(String apiType) {
    querySelector('#\${apiType}-loading')?.classes.remove('hidden');
    querySelector('#\${apiType}-results')?.innerHtml = '';
  }

  void _hideLoading(String apiType) {
    querySelector('#\${apiType}-loading')?.classes.add('hidden');
  }

  void _displayError(String apiType, String message) {
    querySelector('#\${apiType}-results')?.innerHtml = '''
      <div style="text-align: center; padding: 2rem; color: #d32f2f; background: #ffebee; border-radius: 8px;">
        <p><strong>Error:</strong></p>
        <p>\$message</p>
      </div>
    ''';
  }

  int _calculateDataSize(List<Product> products) {
    // Rough estimation of data size by converting to JSON string length
    final sample = products.take(5).toList();
    return sample.fold(0, (sum, product) => 
      sum + product.toJson().toString().length);
  }

  void _updatePerformanceMetrics() {
    final restTime = performanceMetrics['restResponseTime']!;
    final graphqlTime = performanceMetrics['graphqlResponseTime']!;
    
    if (restTime > 0 && graphqlTime > 0) {
      _displayComparisonAnalysis();
    }
  }
}

void main() {
  final demo = ApiComparisonDemo();
  demo.init();
  
  print('API Comparison Demo inicializado correctamente');
  print('Demostrando diferencias entre REST y GraphQL con Dart');
}
