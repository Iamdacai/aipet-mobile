import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../services/api.dart';
import 'pet_edit_screen.dart';

/// 宠物详情页面
class PetDetailScreen extends StatefulWidget {
  final int petId;

  const PetDetailScreen({super.key, required this.petId});

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  Map<String, dynamic>? _pet;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPet();
  }

  Future<void> _loadPet() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = context.read<ApiService>();
      final result = await api.getPetDetail(widget.petId);

      if (result['success']) {
        setState(() {
          _pet = result['data'];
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
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _pet == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('宠物详情')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text('加载失败：$_error'),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadPet,
                icon: const Icon(Icons.refresh),
                label: const Text('重试'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_pet!['name']),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PetEditScreen(petId: widget.petId),
                ),
              );

              if (result == true) {
                _loadPet();
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadPet,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 头像
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.orange.shade100,
                backgroundImage: _pet!['avatar'] != null
                    ? NetworkImage(_pet!['avatar'])
                    : null,
                child: _pet!['avatar'] == null
                    ? Icon(
                        _pet!['species'] == 'cat' ? Icons.pets : Icons.pets,
                        size: 60,
                        color: Colors.orange.shade700,
                      )
                    : null,
              ),
              const SizedBox(height: 16),

              // 基本信息卡片
              _buildInfoCard('基本信息', [
                _buildInfoRow('昵称', _pet!['name']),
                _buildInfoRow('物种', _getSpeciesName(_pet!['species'])),
                _buildInfoRow('品种', _pet!['breed']),
                _buildInfoRow('性别', _pet!['gender'] == 'male' ? '♂ 公' : '♀ 母'),
                _buildInfoRow('生日', _formatDate(_pet!['birthday'])),
                _buildInfoRow('年龄', _calculateAge(_pet!['birthday'])),
                if (_pet!['weight'] != null)
                  _buildInfoRow('体重', '${_pet!['weight']} kg'),
                _buildInfoRow('绝育', _pet!['is_neutered'] == 1 ? '是' : '否'),
              ]),

              const SizedBox(height: 16),

              // 详细信息卡片
              _buildInfoCard('详细信息', [
                if (_pet!['color'] != null && _pet!['color'].isNotEmpty)
                  _buildInfoRow('毛色', _pet!['color']),
                if (_pet!['markings'] != null && _pet!['markings'].isNotEmpty)
                  _buildInfoRow('特殊标记', _pet!['markings']),
                if (_pet!['adopt_date'] != null)
                  _buildInfoRow('领养日期', _formatDate(_pet!['adopt_date'])),
                _buildInfoRow('来源', _getSourceName(_pet!['source'])),
                _buildInfoRow('主宠物', _pet!['is_primary'] == 1 ? '是' : '否'),
              ]),

              const SizedBox(height: 16),

              // 统计信息卡片
              _buildInfoCard('统计信息', [
                _buildInfoRow('档案创建', _formatDate(_pet!['created_at'])),
                _buildInfoRow('最后更新', _formatDate(_pet!['updated_at'])),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSpeciesName(String? species) {
    switch (species) {
      case 'cat':
        return '🐱 猫';
      case 'dog':
        return '🐶 狗';
      case 'other':
        return '🐰 其他';
      default:
        return '未知';
    }
  }

  String _getSourceName(String? source) {
    switch (source) {
      case 'purchase':
        return '购买';
      case 'adopt':
        return '领养';
      case 'rescue':
        return '流浪救助';
      default:
        return '其他';
    }
  }

  String _formatDate(int? timestamp) {
    if (timestamp == null) return '-';
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return '${date.year}年${date.month}月${date.day}日';
  }

  String _calculateAge(int? birthdayTimestamp) {
    if (birthdayTimestamp == null) return '-';

    final birthday =
        DateTime.fromMillisecondsSinceEpoch(birthdayTimestamp * 1000);
    final now = DateTime.now();
    int age = now.year - birthday.year;

    if (now.month < birthday.month ||
        (now.month == birthday.month && now.day < birthday.day)) {
      age--;
    }

    if (age < 1) {
      final months = ((now.millisecondsSinceEpoch -
                  birthday.millisecondsSinceEpoch) /
              (1000 * 60 * 60 * 24 * 30))
          .floor();
      return '$months 个月';
    }

    return '$age 岁';
  }
}
