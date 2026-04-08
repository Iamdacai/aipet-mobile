import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../services/api.dart';
import 'pet_edit_screen.dart';

/// 宠物列表页面
class PetListScreen extends StatefulWidget {
  const PetListScreen({super.key});

  @override
  State<PetListScreen> createState() => _PetListScreenState();
}

// 用于从外部触发刷新的全局 Key
final petListScreenKey = GlobalKey<_PetListScreenState>();

class _PetListScreenState extends State<PetListScreen> {
  List<dynamic> _pets = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  // 静态方法供外部调用刷新
  static void refresh(BuildContext context) {
    final state = petListScreenKey.currentState;
    if (state != null && state.mounted) {
      state._loadPets();
    }
  }

  Future<void> _loadPets() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final userId = userProvider.userId;
      
      if (userId == null) {
        setState(() {
          _error = '用户未登录';
        });
        return;
      }
      
      final api = context.read<ApiService>();
      final result = await api.getPetList(userId);
      
      if (result['success']) {
        setState(() {
          _pets = result['data']['list'];
        });
      } else {
        setState(() {
          _error = result['message'];
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: petListScreenKey,
      appBar: AppBar(
        title: const Text('我的宠物'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPets,
            tooltip: '刷新',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PetEditScreen(),
                ),
              );
              
              if (result == true) {
                _loadPets();
              }
            },
            tooltip: '添加宠物',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorView()
              : _pets.isEmpty
                  ? _buildEmptyView()
                  : _buildPetList(),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text('加载失败：$_error'),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _loadPets,
            icon: const Icon(Icons.refresh),
            label: const Text('重试'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.pets_outlined,
            size: 64,
            color: Colors.orange,
          ),
          const SizedBox(height: 16),
          const Text(
            '还没有宠物档案',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            '点击右上角添加你的毛孩子',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PetEditScreen(),
                ),
              );
              
              if (result == true) {
                _loadPets();
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('添加宠物'),
          ),
        ],
      ),
    );
  }

  Widget _buildPetList() {
    return RefreshIndicator(
      onRefresh: _loadPets,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _pets.length,
        itemBuilder: (context, index) {
          final pet = _pets[index];
          return _PetCard(pet: pet);
        },
      ),
    );
  }
}

// 宠物卡片
class _PetCard extends StatefulWidget {
  final dynamic pet;

  const _PetCard({required this.pet});

  @override
  State<_PetCard> createState() => _PetCardState();
}

class _PetCardState extends State<_PetCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PetEditScreen(petId: widget.pet['id']),
            ),
          );
          
          if (result == true && mounted) {
            _PetListScreenState.refresh(context);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.orange.shade100,
                backgroundImage: widget.pet['avatar'] != null
                    ? NetworkImage(widget.pet['avatar'])
                    : null,
                child: widget.pet['avatar'] == null
                    ? Icon(
                        widget.pet['species'] == 'cat' ? Icons.pets : Icons.pets,
                        color: Colors.orange.shade700,
                        size: 32,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.pet['name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getPetInfo(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    color: Colors.grey,
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PetEditScreen(petId: widget.pet['id']),
                        ),
                      );
                      
                      if (result == true && mounted) {
                        _PetListScreenState.refresh(context);
                      }
                    },
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getPetInfo() {
    final breed = widget.pet['breed'] ?? '';
    final gender = widget.pet['gender'] == 'male' ? '♂' : '♀';
    final age = _calculateAge();
    return '$breed $gender $age';
  }

  String _calculateAge() {
    final birthdayTimestamp = widget.pet['birthday'] as int?;
    if (birthdayTimestamp == null) return '';
    
    final birthday = DateTime.fromMillisecondsSinceEpoch(birthdayTimestamp * 1000);
    final now = DateTime.now();
    int age = now.year - birthday.year;
    
    if (now.month < birthday.month ||
        (now.month == birthday.month && now.day < birthday.day)) {
      age--;
    }
    
    if (age < 1) {
      final months = ((now.millisecondsSinceEpoch - birthday.millisecondsSinceEpoch) /
              (1000 * 60 * 60 * 24 * 30))
          .floor();
      return '${months}个月';
    }
    
    return '$age 岁';
  }
}
