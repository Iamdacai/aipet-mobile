import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../services/api.dart';
import 'reminder_create_screen.dart';

/// 提醒列表页面
class ReminderListScreen extends StatefulWidget {
  const ReminderListScreen({super.key});

  @override
  State<ReminderListScreen> createState() => _ReminderListScreenState();
}

class _ReminderListScreenState extends State<ReminderListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _reminders = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadReminders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadReminders({bool? completed}) async {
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
      final result = await api.getReminderList(
        userId: userId,
        completed: completed,
      );

      if (result['success']) {
        setState(() {
          _reminders = result['data']['list'];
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
      appBar: AppBar(
        title: const Text('提醒'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '待完成'),
            Tab(text: '已完成'),
          ],
          onTap: (index) {
            _loadReminders(completed: index == 1);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ReminderCreateScreen(),
                ),
              );
              
              if (result == true) {
                // 重新加载列表
                _loadReminders(
                  completed: _tabController.index == 0 ? false : true,
                );
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorView()
              : _reminders.isEmpty
                  ? _buildEmptyView()
                  : _buildReminderList(),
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
            onPressed: _loadReminders,
            icon: const Icon(Icons.refresh),
            label: const Text('重试'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    final isCompletedTab = _tabController.index == 1;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isCompletedTab ? Icons.check_circle_outline : Icons.notifications_none,
            size: 64,
            color: Colors.orange,
          ),
          const SizedBox(height: 16),
          Text(
            isCompletedTab ? '还没有完成的提醒' : '没有待办提醒',
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            '保持良好的养宠习惯',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderList() {
    return RefreshIndicator(
      onRefresh: () => _loadReminders(
        completed: _tabController.index == 1,
      ),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _reminders.length,
        itemBuilder: (context, index) {
          final reminder = _reminders[index];
          return _ReminderCard(
            reminder: reminder,
            onToggle: () => _toggleReminder(reminder),
          );
        },
      ),
    );
  }

  Future<void> _toggleReminder(dynamic reminder) async {
    try {
      final api = ApiService();
      final result = await api.updateReminder(
        reminder['id'],
        {'completed': !reminder['completed']},
      );

      if (result['success']) {
        // 重新加载列表
        _loadReminders(
          completed: _tabController.index == 1,
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              reminder['completed'] ? '已标记为未完成' : '已标记为完成',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('操作失败：$e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// 提醒卡片
class _ReminderCard extends StatelessWidget {
  final dynamic reminder;
  final VoidCallback onToggle;

  const _ReminderCard({
    required this.reminder,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = reminder['completed'] == true;
    final isUrgent = _isUrgent(reminder['due_date']);

    return Card(
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // 状态图标
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.green.withOpacity(0.1)
                      : isUrgent
                          ? Colors.red.withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isCompleted
                      ? Icons.check_circle
                      : reminder['type'] == 'vaccine'
                          ? Icons.medical_services
                          : reminder['type'] == 'checkup'
                              ? Icons.local_hospital
                              : Icons.bug_report,
                  color: isCompleted
                      ? Colors.green
                      : isUrgent
                          ? Colors.red
                          : Colors.orange,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              
              // 信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder['name']?.toString() ?? '未命名提醒',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                        color: isCompleted ? Colors.grey : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${reminder['pet_name']?.toString() ?? '未知宠物'} · ${_getTypeName(reminder['type']?.toString() ?? '')}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              
              // 日期
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatDate(reminder['due_date']),
                    style: TextStyle(
                      fontSize: 12,
                      color: isUrgent && !isCompleted ? Colors.red : Colors.grey,
                      fontWeight: isUrgent && !isCompleted ? FontWeight.bold : null,
                    ),
                  ),
                  if (isCompleted)
                    const Text(
                      '已完成',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green,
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

  String _getTypeName(String type) {
    switch (type) {
      case 'vaccine':
        return '疫苗';
      case 'checkup':
        return '体检';
      case 'deworming_internal':
        return '体内驱虫';
      case 'deworming_external':
        return '体外驱虫';
      default:
        return '自定义';
    }
  }

  String _formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final reminderDate = DateTime(date.year, date.month, date.day);

    if (reminderDate == today) {
      return '今天';
    } else if (reminderDate == tomorrow) {
      return '明天';
    } else {
      return '${date.month}/${date.day}';
    }
  }

  bool _isUrgent(int timestamp) {
    final dueDate = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    final now = DateTime.now();
    final diff = dueDate.difference(now).inDays;
    return diff <= 3 && diff >= 0;
  }
}
