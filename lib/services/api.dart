import 'package:dio/dio.dart';
import 'package:dio/browser.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// API 服务配置
class ApiService {
  // 开发环境 API 地址
  // Web 版：http://localhost:3000
  // Android 模拟器：http://10.0.2.2:3000 (访问宿主机)
  // iOS 模拟器：http://localhost:3000
  // 真机调试：http://你的电脑 IP:3000 (需同一 WiFi)
  static const String baseUrl = 'http://localhost:3000';  // Web 版测试用
  
  late final Dio _dio;

  String? _token;
  
  /// 初始化 Dio 配置
  ApiService() {
    // Web 环境需要特殊配置 CORS
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );
    
    // Web 环境启用 CORS
    _dio.httpClientAdapter = BrowserHttpClientAdapter(withCredentials: true);
  }

  /// 初始化 - 从本地存储加载 token
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    
    if (_token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $_token';
    }
  }

  void setToken(String token) {
    _token = token;
    _dio.options.headers['Authorization'] = 'Bearer $token';
    
    // 保存到本地存储
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString('token', token);
    });
  }

  void clearToken() {
    _token = null;
    _dio.options.headers.remove('Authorization');
    
    // 清除本地存储
    SharedPreferences.getInstance().then((prefs) {
      prefs.remove('token');
    });
  }

  // ==================== 用户认证 ====================

  /// 发送验证码
  Future<Map<String, dynamic>> sendCode(String phone) async {
    try {
      final response = await _dio.post(
        '/api/auth/send-code',
        data: {'phone': phone},
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 验证码登录
  Future<Map<String, dynamic>> login(String phone, String code) async {
    try {
      final response = await _dio.post(
        '/api/auth/login',
        data: {'phone': phone, 'code': code},
      );
      
      final data = response.data;
      if (data['success'] && data['data'] != null) {
        setToken(data['data']['token']);
      }
      
      return data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 获取用户信息
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get('/api/auth/profile');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== 宠物档案 ====================

  /// 获取宠物列表
  Future<Map<String, dynamic>> getPetList(int userId) async {
    try {
      final response = await _dio.get(
        '/api/pets',
        queryParameters: {'userId': userId},
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 获取宠物详情
  Future<Map<String, dynamic>> getPetDetail(int petId) async {
    try {
      final response = await _dio.get('/api/pets/$petId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 创建宠物档案
  Future<Map<String, dynamic>> createPet(Map<String, dynamic> pet) async {
    try {
      final response = await _dio.post('/api/pets', data: pet);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 更新宠物档案
  Future<Map<String, dynamic>> updatePet(
    int petId,
    Map<String, dynamic> pet,
  ) async {
    try {
      final response = await _dio.put('/api/pets/$petId', data: pet);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 删除宠物档案
  Future<Map<String, dynamic>> deletePet(int petId) async {
    try {
      final response = await _dio.delete('/api/pets/$petId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 获取品种列表
  Future<Map<String, dynamic>> getPetBreeds(String? species) async {
    try {
      final response = await _dio.get(
        '/api/pets/breeds',
        queryParameters: {
          if (species != null) 'species': species,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== 提醒管理 ====================

  /// 获取提醒列表
  Future<Map<String, dynamic>> getReminderList({
    int? userId,
    int? petId,
    bool? completed,
    String? type,
  }) async {
    try {
      final response = await _dio.get(
        '/api/reminders',
        queryParameters: {
          if (userId != null) 'userId': userId,
          if (petId != null) 'petId': petId,
          if (completed != null) 'completed': completed,
          if (type != null) 'type': type,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 创建提醒
  Future<Map<String, dynamic>> createReminder(
    Map<String, dynamic> reminder,
  ) async {
    try {
      final response = await _dio.post('/api/reminders', data: reminder);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 更新提醒
  Future<Map<String, dynamic>> updateReminder(
    int reminderId,
    Map<String, dynamic> reminder,
  ) async {
    try {
      final response = await _dio.put('/api/reminders/$reminderId', data: reminder);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 删除提醒
  Future<Map<String, dynamic>> deleteReminder(int reminderId) async {
    try {
      final response = await _dio.delete('/api/reminders/$reminderId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== 知识库 ====================

  /// 获取文章列表
  Future<Map<String, dynamic>> getArticleList({
    String? category,
    String? species,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get(
        '/api/articles',
        queryParameters: {
          if (category != null) 'category': category,
          if (species != null) 'species': species,
          'page': page,
          'limit': limit,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 获取文章详情
  Future<Map<String, dynamic>> getArticleDetail(int articleId) async {
    try {
      final response = await _dio.get('/api/articles/$articleId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 搜索文章
  Future<Map<String, dynamic>> searchArticles({
    required String query,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get(
        '/api/articles/search',
        queryParameters: {
          'q': query,
          'page': page,
          'limit': limit,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== 错误处理 ====================

  Exception _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return Exception('网络请求超时，请检查网络连接');
    }
    
    if (e.type == DioExceptionType.badResponse) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      
      if (status == 400) {
        return Exception(data?['message'] ?? '请求参数错误');
      } else if (status == 401) {
        return Exception('登录已过期，请重新登录');
      } else if (status == 404) {
        return Exception('请求的资源不存在');
      } else if (status == 500) {
        return Exception('服务器错误，请稍后重试');
      }
    }
    
    return Exception('网络请求失败：${e.message}');
  }
}
