import 'dart:html';
import 'lib/services/rest_api_service.dart';
import 'lib/services/graphql_service.dart';
import 'lib/models/product.dart';

class ApiComparisonDemo {
  final RestApiService restService = RestApiService();
  final GraphQLService graphqlService = GraphQLService();
  
  Map<String, int> performanceMetrics = {
    'restResponseTime': 0,
    'graphqlResponseTime': 0,
    'restDataSize': 0,
    'graphqlDataSize': 0,
  };

  RestResponse? lastRestResponse;
  GraphQLResponse? lastGraphQLResponse;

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
    _setTextContent('#rest-results', '''
      📡 REST API Demo
      
      Haz clic en "Cargar con REST API" para ver productos usando REST
      
      La API REST tradicional obtiene toda la información del producto en cada petición.
      Utiliza endpoints fijos que devuelven una estructura de datos predefinida.
    ''');
    
    _setTextContent('#graphql-results', '''
      🔍 GraphQL Demo
      
      Haz clic en "Cargar con GraphQL" para ver productos usando GraphQL
      
      GraphQL permite seleccionar exactamente los campos que necesitas,
      reduciendo la transferencia de datos y mejorando el rendimiento.
    ''');
  }

  void _setTextContent(String selector, String content) {
    final element = querySelector(selector);
    if (element != null) {
      element.text = content;
      element.style.whiteSpace = 'pre-line';
      element.style.textAlign = 'center';
      element.style.padding = '2rem';
      element.style.color = '#666';
    }
  }

  Future<void> loadRestData() async {
    _showLoading('rest');
    final startTime = DateTime.now().millisecondsSinceEpoch;
    
    try {
      final response = await restService.getProducts();
      final endTime = DateTime.now().millisecondsSinceEpoch;
      
      lastRestResponse = response;
      performanceMetrics['restResponseTime'] = endTime - startTime;
      performanceMetrics['restDataSize'] = response.responseSize;
      
      _hideLoading('rest');
      _displayRestResults(response);
      _updatePerformanceMetrics();
    } catch (e) {
      _hideLoading('rest');
      _displayError('rest', 'Error cargando con REST API: $e');
    }
  }

  Future<void> loadGraphQLData() async {
    _showLoading('graphql');
    final startTime = DateTime.now().millisecondsSinceEpoch;
    
    try {
      // Request only specific fields to demonstrate GraphQL advantages
      final query = graphqlService.generateQuery(['id', 'title', 'description']);
      final response = await graphqlService.getProductsWithQuery(query);
      final endTime = DateTime.now().millisecondsSinceEpoch;
      
      lastGraphQLResponse = response;
      performanceMetrics['graphqlResponseTime'] = endTime - startTime;
      performanceMetrics['graphqlDataSize'] = response.responseSize;
      
      _hideLoading('graphql');
      _displayGraphQLResults(response);
      _updatePerformanceMetrics();
    } catch (e) {
      _hideLoading('graphql');
      _displayError('graphql', 'Error cargando con GraphQL: $e');
    }
  }

  Future<void> compareAPIs() async {
    querySelector('#performance-metrics')?.text = 'Ejecutando comparación simultánea...';
    
    final startTime = DateTime.now().millisecondsSinceEpoch;
    
    // Execute both API calls in parallel for fair timing comparison
    final results = await Future.wait([
      _loadRestDataForComparison(),
      _loadGraphQLDataForComparison(),
    ]);
    
    final endTime = DateTime.now().millisecondsSinceEpoch;
    print('Total parallel execution time: ${endTime - startTime}ms');
    
    _displayComparisonAnalysis();
  }

  Future<RestResponse> _loadRestDataForComparison() async {
    _showLoading('rest');
    final startTime = DateTime.now().millisecondsSinceEpoch;
    
    try {
      final response = await restService.getProducts();
      final endTime = DateTime.now().millisecondsSinceEpoch;
      
      lastRestResponse = response;
      performanceMetrics['restResponseTime'] = endTime - startTime;
      performanceMetrics['restDataSize'] = response.responseSize;
      
      _hideLoading('rest');
      _displayRestResults(response);
      return response;
    } catch (e) {
      _hideLoading('rest');
      _displayError('rest', 'Error cargando con REST API: $e');
      rethrow;
    }
  }

  Future<GraphQLResponse> _loadGraphQLDataForComparison() async {
    _showLoading('graphql');
    final startTime = DateTime.now().millisecondsSinceEpoch;
    
    try {
      final query = graphqlService.generateQuery(['id', 'title', 'description']);
      final response = await graphqlService.getProductsWithQuery(query);
      final endTime = DateTime.now().millisecondsSinceEpoch;
      
      lastGraphQLResponse = response;
      performanceMetrics['graphqlResponseTime'] = endTime - startTime;
      performanceMetrics['graphqlDataSize'] = response.responseSize;
      
      _hideLoading('graphql');
      _displayGraphQLResults(response);
      return response;
    } catch (e) {
      _hideLoading('graphql');
      _displayError('graphql', 'Error cargando con GraphQL: $e');
      rethrow;
    }
  }

  void _displayRestResults(RestResponse response) {
    final element = querySelector('#rest-results');
    if (element == null) return;
    
    element.children.clear();
    
    // Header
    final header = DivElement()
      ..style.marginBottom = '1rem'
      ..style.padding = '1rem'
      ..style.background = '#e8f4fd'
      ..style.borderRadius = '8px';
    
    final headerTitle = HeadingElement.h4()
      ..text = 'REST API Response'
      ..style.margin = '0'
      ..style.color = '#1976d2';
    
    final headerInfo = ParagraphElement()
      ..text = 'Endpoint: GET /products\nCaracterísticas: Obtiene todos los campos de todos los productos'
      ..style.margin = '0.5rem 0'
      ..style.fontSize = '0.9rem'
      ..style.whiteSpace = 'pre-line';
    
    header.children.addAll([headerTitle, headerInfo]);
    element.children.add(header);
    
    // Products
    for (var product in response.products.take(5)) {
      final productCard = DivElement()
        ..className = 'product-card';
      
      final title = HeadingElement.h4()
        ..text = product.title;
      
      final price = DivElement()
        ..className = 'price'
        ..text = '\$${product.price.toStringAsFixed(2)}';
      
      final category = DivElement()
        ..className = 'category'
        ..text = product.category;
      
      final description = ParagraphElement()
        ..text = product.description.length > 100 
            ? '${product.description.substring(0, 100)}...' 
            : product.description
        ..style.fontSize = '0.9rem'
        ..style.color = '#666'
        ..style.marginTop = '0.5rem';
      
      final imageInfo = DivElement()
        ..text = 'Imagen: ${product.image.length > 50 ? "${product.image.substring(0, 50)}..." : product.image}'
        ..style.fontSize = '0.8rem'
        ..style.color = '#999'
        ..style.marginTop = '0.5rem';
      
      productCard.children.addAll([title, price, category, description, imageInfo]);
      element.children.add(productCard);
    }
    
    // Footer
    final footer = DivElement()
      ..text = 'Mostrando 5 de ${response.products.length} productos\nREST API retorna TODOS los campos para TODOS los productos'
      ..style.textAlign = 'center'
      ..style.marginTop = '1rem'
      ..style.color = '#666'
      ..style.fontSize = '0.8rem'
      ..style.whiteSpace = 'pre-line';
    
    element.children.add(footer);
  }

  void _displayGraphQLResults(GraphQLResponse response) {
    final element = querySelector('#graphql-results');
    if (element == null) return;
    
    element.children.clear();
    
    // Header
    final header = DivElement()
      ..style.marginBottom = '1rem'
      ..style.padding = '1rem'
      ..style.background = response.isGraphQL ? '#f3e5f5' : '#fff3e0'
      ..style.borderRadius = '8px';
    
    final headerTitle = HeadingElement.h4()
      ..text = response.isGraphQL ? 'GraphQL Response' : 'GraphQL Fallback to REST'
      ..style.margin = '0'
      ..style.color = response.isGraphQL ? '#7b1fa2' : '#f57c00';
    
    final queryPre = PreElement()
      ..text = response.usedQuery
      ..style.fontSize = '0.8rem'
      ..style.background = '#fff'
      ..style.padding = '0.5rem'
      ..style.borderRadius = '4px'
      ..style.overflowX = 'auto';
    
    final headerInfo = ParagraphElement()
      ..text = response.isGraphQL 
          ? 'Fuente: ${response.endpoint}\nCaracterísticas: Solo obtiene los campos solicitados'
          : 'Fuente: ${response.endpoint}\nNota: GraphQL no disponible, usando REST como fallback'
      ..style.margin = '0.5rem 0'
      ..style.fontSize = '0.9rem'
      ..style.whiteSpace = 'pre-line';
    
    header.children.addAll([headerTitle, queryPre, headerInfo]);
    element.children.add(header);
    
    // Products
    for (var product in response.products.take(5)) {
      final productCard = DivElement()
        ..className = 'product-card';
      
      final title = HeadingElement.h4()
        ..text = product.title;
      
      final price = DivElement()
        ..className = 'price'
        ..text = '\$${product.price.toStringAsFixed(2)}';
      
      final category = DivElement()
        ..className = 'category'
        ..text = product.category;
      
      final benefit = DivElement()
        ..text = response.isGraphQL 
            ? '✓ GraphQL real: Solo campos solicitados (id, title, description)'
            : '⚠ Fallback: Todos los campos (igual que REST)'
        ..style.fontSize = '0.8rem'
        ..style.color = response.isGraphQL ? '#7b1fa2' : '#f57c00'
        ..style.marginTop = '0.5rem';
      
      productCard.children.addAll([title, price, category, benefit]);
      element.children.add(productCard);
    }
    
    // Footer
    final footer = DivElement()
      ..text = 'Mostrando 5 de ${response.products.length} productos\n${response.isGraphQL ? "GraphQL permite seleccionar EXACTAMENTE los campos necesarios" : "Usando REST como fallback - mismo uso de datos que REST"}'
      ..style.textAlign = 'center'
      ..style.marginTop = '1rem'
      ..style.color = '#666'
      ..style.fontSize = '0.8rem'
      ..style.whiteSpace = 'pre-line';
    
    element.children.add(footer);
  }

  void _displayComparisonAnalysis() {
    final element = querySelector('#performance-metrics');
    if (element == null) return;
    
    element.children.clear();
    
    final restTime = performanceMetrics['restResponseTime']!;
    final graphqlTime = performanceMetrics['graphqlResponseTime']!;
    final restSize = performanceMetrics['restDataSize']!;
    final graphqlSize = performanceMetrics['graphqlDataSize']!;
    
    final timeDifference = (restTime - graphqlTime).abs();
    final sizeDifference = (restSize - graphqlSize).abs();
    final sizePercent = restSize > 0 ? ((sizeDifference / restSize) * 100).toStringAsFixed(1) : '0';
    
    // Metrics
    final metrics = [
      ['Tiempo de Respuesta REST:', '${restTime}ms'],
      ['Tiempo de Respuesta GraphQL:', '${graphqlTime}ms'],
      ['Diferencia de Tiempo:', '${timeDifference}ms (${restTime > graphqlTime ? 'GraphQL más rápido' : 'REST más rápido'})'],
      ['Tamaño de Datos REST:', '$restSize bytes'],
      ['Tamaño de Datos GraphQL:', '$graphqlSize bytes'],
      ['Diferencia de Tamaño:', '${sizeDifference} bytes ($sizePercent% ${restSize > graphqlSize ? 'ahorro' : 'incremento'})'],
    ];
    
    for (var metric in metrics) {
      final metricDiv = DivElement()
        ..className = 'metric';
      
      final label = Element.tag('strong')
        ..text = metric[0];
      
      final value = SpanElement()
        ..text = metric[1];
      
      metricDiv.children.addAll([label, value]);
      element.children.add(metricDiv);
    }
    
    // Analysis
    final analysisDiv = DivElement()
      ..style.marginTop = '1.5rem'
      ..style.padding = '1rem'
      ..style.background = '#f8f9fa'
      ..style.borderRadius = '8px';
    
    final analysisTitle = HeadingElement.h4()
      ..text = 'Análisis de Resultados:'
      ..style.margin = '0 0 1rem 0'
      ..style.color = '#333';
    
    final isRealGraphQL = lastGraphQLResponse?.isGraphQL ?? false;
    
    final analysisList = UListElement()
      ..style.margin = '0'
      ..style.paddingLeft = '1.5rem'
      ..style.color = '#666';
    
    final points = [
      'REST API: Obtiene todos los campos disponibles, mayor transferencia de datos',
      isRealGraphQL 
          ? 'GraphQL: Solo obtiene campos específicos, menor transferencia de datos'
          : 'GraphQL (Fallback): Usando REST como fallback - misma transferencia que REST',
      isRealGraphQL 
          ? 'Ventaja GraphQL: Flexibilidad para solicitar exactamente lo que necesitas'
          : 'GraphQL no disponible: Demostración usando datos simulados',
      'Ventaja REST: Simplicidad y caching más directo',
    ];
    
    for (var point in points) {
      final listItem = LIElement()
        ..text = point;
      analysisList.children.add(listItem);
    }
    
    analysisDiv.children.addAll([analysisTitle, analysisList]);
    element.children.add(analysisDiv);
  }

  void clearResults() {
    querySelector('#rest-results')?.children.clear();
    querySelector('#graphql-results')?.children.clear();
    querySelector('#performance-metrics')?.children.clear();
    
    _displayWelcomeMessage();
    
    performanceMetrics = {
      'restResponseTime': 0,
      'graphqlResponseTime': 0,
      'restDataSize': 0,
      'graphqlDataSize': 0,
    };
    
    lastRestResponse = null;
    lastGraphQLResponse = null;
  }

  void _showLoading(String apiType) {
    querySelector('#${apiType}-loading')?.classes.remove('hidden');
    querySelector('#${apiType}-results')?.children.clear();
  }

  void _hideLoading(String apiType) {
    querySelector('#${apiType}-loading')?.classes.add('hidden');
  }

  void _displayError(String apiType, String message) {
    final element = querySelector('#${apiType}-results');
    if (element == null) return;
    
    element.children.clear();
    
    final errorDiv = DivElement()
      ..text = 'Error: $message'
      ..style.textAlign = 'center'
      ..style.padding = '2rem'
      ..style.color = '#d32f2f'
      ..style.background = '#ffebee'
      ..style.borderRadius = '8px';
    
    element.children.add(errorDiv);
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