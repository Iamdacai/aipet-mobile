/// 养育方案列表页面
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/care_plan_api.dart';
import '../services/api.dart';
import '../widgets/pet_card.dart';
import 'care_plan_detail_screen.dart';

class CarePlanListScreen extends StatefulWidget {
  static const String routeName = '/care-plans';
  
  const CarePlanListScreen({super.key});

  @override
  State<CarePlanListScreen> createState() => _CarePlanListScreenState();
}

class _CarePlanListScreenState extends State<CarePlanListScreen> {
  List<CarePlan> _plans = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = context.read<ApiService>().carePlan;
      final plans = await api.getPlans(userId: 1); // TODO: 使用真实用户 ID
      
      setState(() {
        _plans = plans;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('养育方案'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: 创建新方案
              _showCreatePlanDialog();
            },
          ),
        ],
      ),
      body: _buildBody(),
      onRefresh: _loadPlans,
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              '加载失败',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPlans,
              child: const Text('重试'),
            ),
          ],
        ),
      );
    }

    if (_plans.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _plans.length,
      itemBuilder: (context, index) {
        final plan = _plans[index];
        return _buildPlanCard(plan);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            '暂无养育方案',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '为宠物创建专属养育方案',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showCreatePlanDialog,
            icon: const Icon(Icons.add),
            label: const Text('创建方案'),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(CarePlan plan) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            CarePlanDetailScreen.routeName,
            arguments: plan.id,
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题行
              Row(
                children: [
                  _buildTypeIcon(plan.planType),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.planName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${plan.breed ?? plan.species} · ${plan.stageName}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(plan.status),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // 进度条
              _buildProgressBar(plan),
              
              const SizedBox(height: 16),
              
              // 任务统计
              Row(
                children: [
                  _buildStatChip(
                    icon: Icons.check_circle_outline,
                    label: '已完成',
                    value: '${plan.tasks?.where((t) => t.isCompleted).length ?? 0}/${plan.tasks?.length ?? 0}',
                  ),
                  const SizedBox(width: 16),
                  _buildStatChip(
                    icon: Icons.pending,
                    label: '待完成',
                    value: '${plan.pendingTaskCount}',
                  ),
                  const Spacer(),
                  Text(
                    '创建于 ${_formatDate(plan.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeIcon(String planType) {
    IconData icon;
    Color color;

    switch (planType) {
      case 'puppy':
        icon = Icons.pets;
        color = Colors.orange;
        break;
      case 'senior':
        icon = Icons.favorite;
        color = Colors.red;
        break;
      case 'health':
        icon = Icons.medical_services;
        color = Colors.blue;
        break;
      case 'behavior':
        icon = Icons.psychology;
        color = Colors.purple;
        break;
      default:
        icon = Icons.list_alt;
        color = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status) {
      case 'active':
        color = Colors.green;
        label = '进行中';
        break;
      case 'archived':
        color = Colors.grey;
        label = '已归档';
        break;
      case 'draft':
        color = Colors.orange;
        label = '草稿';
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildProgressBar(CarePlan plan) {
    final progress = plan.completionRate;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(
            progress >= 0.8 ? Colors.green : Colors.blue,
          ),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 4),
        Text(
          '完成度 ${(progress * 100).toStringAsFixed(0)}%',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _showCreatePlanDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('创建养育方案'),
        content: const Text('请选择要创建方案的宠物'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: 导航到宠物选择页面
            },
            child: const Text('选择宠物'),
          ),
        ],
      ),
    );
  }
}
