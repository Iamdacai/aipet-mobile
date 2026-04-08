import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../services/api.dart';
import '../home/home_screen.dart';

/// 登录页面
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  
  bool _isCodeSent = false;
  bool _isLoading = false;
  int _countdown = 0;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  /// 发送验证码
  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final api = context.read<ApiService>();
      final result = await api.sendCode(_phoneController.text);

      if (result['success']) {
        setState(() {
          _isCodeSent = true;
          _countdown = 60;
        });

        // 倒计时
        _startCountdown();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('验证码已发送，请查看手机'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        _showError(result['message'] ?? '发送失败');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// 登录
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final api = context.read<ApiService>();
      final result = await api.login(
        _phoneController.text,
        _codeController.text,
      );

      if (result['success']) {
        // 保存用户信息
        final user = result['data']['user'];
        final token = result['data']['token'];
        
        context.read<UserProvider>().setUser(user, token);

        if (mounted) {
          // 跳转到首页
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const HomeScreen(),
            ),
          );
        }
      } else {
        _showError(result['message'] ?? '登录失败');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// 开始倒计时
  void _startCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      
      setState(() {
        _countdown--;
      });

      if (_countdown > 0) {
        _startCountdown();
      }
    });
  }

  /// 显示错误提示
  void _showError(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  const Icon(
                    Icons.pets,
                    size: 80,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  
                  // 标题
                  const Text(
                    'Ai 宠',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '让每一只宠物都得到科学照顾',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 48),

                  // 手机号输入框
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: '手机号',
                      hintText: '请输入手机号',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '请输入手机号';
                      }
                      if (!RegExp(r'^1[3-9]\d{9}$').hasMatch(value)) {
                        return '请输入正确的手机号';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // 验证码输入框
                  if (_isCodeSent) ...[
                    TextFormField(
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        labelText: '验证码',
                        hintText: '请输入验证码',
                        prefixIcon: const Icon(Icons.security),
                        suffixIcon: _countdown > 0
                            ? Text(
                                '${_countdown}s 后重发',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              )
                            : TextButton(
                                onPressed: _sendCode,
                                child: const Text('重新发送'),
                              ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入验证码';
                        }
                        if (value.length != 6) {
                          return '验证码为 6 位数字';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                  ],

                  // 发送验证码/登录按钮
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: _isLoading ? null : (_isCodeSent ? _login : _sendCode),
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(_isCodeSent ? Icons.login : Icons.send),
                      label: Text(
                        _isLoading
                            ? '加载中...'
                            : _isCodeSent
                                ? '登录'
                                : '发送验证码',
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  
                  // 提示文字
                  Text(
                    _isCodeSent
                        ? '未收到验证码？检查手机短信或重新发送'
                        : '点击发送验证码即表示同意《用户协议》和《隐私政策》',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
