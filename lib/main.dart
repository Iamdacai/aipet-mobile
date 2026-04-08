import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'services/api.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化 API 服务 (加载本地 token)
  final apiService = ApiService();
  await apiService.init();
  
  runApp(
    MultiProvider(
      providers: [
        // API 服务
        Provider<ApiService>.value(
          value: apiService,
        ),
        // 用户状态
        ChangeNotifierProvider(
          create: (_) => UserProvider(),
        ),
      ],
      child: const AiPetApp(),
    ),
  );
}

class AiPetApp extends StatelessWidget {
  const AiPetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return MaterialApp(
          title: 'Ai 宠',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.orange,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
            ),
            cardTheme: CardTheme(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
          // 根据登录状态决定首页
          home: userProvider.isLoggedIn
              ? const HomeScreen()
              : const LoginScreen(),
        );
      },
    );
  }
}

// 用户状态管理
class UserProvider extends ChangeNotifier {
  Map<String, dynamic>? _user;
  String? _token;

  Map<String, dynamic>? get user => _user;
  String? get token => _token;
  bool get isLoggedIn => _user != null && _token != null;
  int? get userId => _user?['id'];

  void setUser(Map<String, dynamic> user, String token) {
    _user = user;
    _token = token;
    notifyListeners();
  }

  void logout() {
    _user = null;
    _token = null;
    
    // 清除 API 服务中的 token
    try {
      // 这里不需要 await，异步清除即可
      SharedPreferences.getInstance().then((prefs) {
        prefs.remove('token');
      });
    } catch (_) {}
    
    notifyListeners();
  }
}
