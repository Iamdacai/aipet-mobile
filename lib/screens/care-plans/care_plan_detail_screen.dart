/// 养育方案详情页面
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/care_plan_api.dart';
import '../services/api.dart';

class CarePlanDetailScreen extends StatefulWidget {
  static const String routeName = '/care-plans/:id';
  
  final int planId;
  
  const CarePlanDetailScreen({
    super.key,
    required this.planId,
  });

  @override
  State<CarePlanDetailScreen> createState() => _CarePlanDetailScreenState();
}

class _CarePlanDetailScreenState extends State<CarePlanDetailScreen> with SingleTickerProviderStateMixin {
  CarePlan? _plan;
  bool _isLoading = true;
  String? _error;
  late TabController _tabController;
  int _selectedFilter = 0; // 0: 全部，1: 待完成，2: 已完成

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadPlan();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPlan() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = context.read<ApiService>().carePlan;
      final plan = await api.getPlanDetail(widget.planId, userId: 1);
      
      setState(() {
        _plan = plan;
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
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null || _plan == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('方案详情')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text('加载失败', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(_error ?? '方案不存在', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadPlan,
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            _buildAppBar(),
          ];
        },
        body: _buildBody(),
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: _showAddNoteDialog,
              icon: const Icon(Icons.add),
              label: const Text('记录'),
            )
          : null,
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      actions: [
        PopupMenuButton<String>(
          onSelected: (value) => _handleMenuAction(value),
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('编辑方案')),
            const PopupMenuItem(value: 'archive', child: Text('归档方案')),
            const PopupMenuItem(value: 'delete', child: Text('删除方案')),
          ],
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _getPlanColor(_plan!.planType).withOpacity(0.8),
                _getPlanColor(_plan!.planType),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      _buildPlanIcon(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _plan!.planName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_plan!.breed ?? _plan!.species} · ${_plan!.stageName}',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildQuickStats(),
                ],
              ),
            ),
          ),
        ),
      ),
      bottom: TabBar(
        controller: _tabController,
        tabs: const [
          Tab(icon: Icon(Icons.list), text: '任务'),
          Tab(icon: Icon(Icons.note), text: '笔记'),
          Tab(icon: Icon(Icons.info), text: '详情'),
          Tab(icon: Icon(Icons.settings), text: '设置'),
        ],
      ),
    );
  }

  Widget _buildPlanIcon() {
    IconData icon;
    switch (_plan!.planType) {
      case 'puppy':
        icon = Icons.pets;
      case 'senior':
        icon = Icons.favorite;
      case 'health':
        icon = Icons.medical_services;
      case 'behavior':
        icon = Icons.psychology;
      default:
        icon = Icons.list_alt;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Colors.white, size: 32),
    );
  }

  Widget _buildQuickStats() {
    final total = _plan!.tasks?.length ?? 0;
    final completed = _plan!.tasks?.where((t) => t.isCompleted).length ?? 0;
    final pending = total - completed;
    final progress = total > 0 ? completed / total : 0.0;

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '完成率',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(progress * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '待完成',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$pending',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '总任务',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildTasksTab(),
        _buildNotesTab(),
        _buildInfoTab(),
        _buildSettingsTab(),
      ],
    );
  }

  Widget _buildTasksTab() {
    if (_plan!.tasks == null || _plan!.tasks!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('暂无任务', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('方案生成后会自动创建任务', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );
    }

    final tasks = _plan!.tasks!;
    List<CarePlanTask> filteredTasks;

    switch (_selectedFilter) {
      case 1:
        filteredTasks = tasks.where((t) => !t.isCompleted).toList();
        break;
      case 2:
        filteredTasks = tasks.where((t) => t.isCompleted).toList();
        break;
      default:
        filteredTasks = tasks;
    }

    filteredTasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.sortOrder.compareTo(b.sortOrder);
    });

    return Column(
      children: [
        _buildTaskFilter(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              return _buildTaskCard(filteredTasks[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTaskFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildFilterChip('全部', 0),
          const SizedBox(width: 8),
          _buildFilterChip('待完成', 1),
          const SizedBox(width: 8),
          _buildFilterChip('已完成', 2),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int value) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = value;
        });
      },
    );
  }

  Widget _buildTaskCard(CarePlanTask task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: Key(task.id.toString()),
        direction: task.isCompleted ? DismissDirection.none : DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Colors.green,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.check, color: Colors.white),
        ),
        onDismissed: (_) => _completeTask(task),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getTaskTypeColor(task.taskType).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getTaskTypeIcon(task.taskType),
                      color: _getTaskTypeColor(task.taskType),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.taskName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                            color: task.isCompleted ? Colors.grey : null,
                          ),
                        ),
                        if (task.taskDescription != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            task.taskDescription!,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Checkbox(
                    value: task.isCompleted,
                    onChanged: (_) => _completeTask(task),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildTaskInfoChip(
                    icon: Icons.repeat,
                    label: task.frequencyDescription,
                  ),
                  if (task.durationMinutes != null) ...[
                    const SizedBox(width: 8),
                    _buildTaskInfoChip(
                      icon: Icons.timer,
                      label: '${task.durationMinutes}分钟',
                    ),
                  ],
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getPriorityColor(task.priority).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _getPriorityLabel(task.priority),
                      style: TextStyle(
                        color: _getPriorityColor(task.priority),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              if (task.instructions != null && task.instructions!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '💡 操作指引',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue[800],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        task.instructions!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue[900],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesTab() {
    if (_plan!.notes == null || _plan!.notes!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.note_add, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('暂无笔记', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('点击右下角按钮添加记录', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _plan!.notes!.length,
      itemBuilder: (context, index) {
        final note = _plan!.notes![index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      note.noteTypeName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      DateFormat('MM-dd HH:mm').format(note.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                if (note.title != null && note.title!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    note.title!,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  note.content,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildInfoCard(
          title: '方案信息',
          children: [
            _buildInfoRow('方案类型', _plan!.planTypeName),
            _buildInfoRow('宠物品种', _plan!.breed ?? '未知'),
            _buildInfoRow('生命阶段', _plan!.stageName),
            _buildInfoRow('物种', _plan!.species == 'dog' ? '狗狗' : '猫咪'),
            _buildInfoRow('状态', _getStatusLabel(_plan!.status)),
          ],
        ),
        const SizedBox(height: 16),
        _buildInfoCard(
          title: '时间信息',
          children: [
            _buildInfoRow('开始日期', DateFormat('yyyy-MM-dd').format(_plan!.startsAt)),
            if (_plan!.expiresAt != null)
              _buildInfoRow('到期日期', DateFormat('yyyy-MM-dd').format(_plan!.expiresAt!)),
            if (_plan!.nextReviewAt != null)
              _buildInfoRow('下次评估', DateFormat('yyyy-MM-dd').format(_plan!.nextReviewAt!)),
            _buildInfoRow('创建日期', DateFormat('yyyy-MM-dd').format(_plan!.createdAt)),
          ],
        ),
        if (_plan!.healthConditions != null && _plan!.healthConditions!.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildInfoCard(
            title: '健康状况',
            children: _plan!.healthConditions!
                .map((c) => _buildInfoRow('•', c))
                .toList(),
          ),
        ],
        if (_plan!.behaviorIssues != null && _plan!.behaviorIssues!.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildInfoCard(
            title: '行为问题',
            children: _plan!.behaviorIssues!
                .map((b) => _buildInfoRow('•', b))
                .toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoCard({required String title, required List<Widget> children}) {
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
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          leading: const Icon(Icons.edit),
          title: const Text('编辑方案'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            // TODO: 编辑方案
          },
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.archive),
          title: const Text('归档方案'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _confirmArchive(),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.delete, color: Colors.red),
          title: const Text('删除方案', style: TextStyle(color: Colors.red)),
          trailing: const Icon(Icons.chevron_right, color: Colors.red),
          onTap: () => _confirmDelete(),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            '创建于 ${DateFormat('yyyy-MM-dd HH:mm').format(_plan!.createdAt)}',
            style: TextStyle(color: Colors.grey[500], fontSize: 12),
          ),
        ),
      ],
    );
  }

  Future<void> _completeTask(CarePlanTask task) async {
    try {
      final api = context.read<ApiService>().carePlan;
      await api.completeTask(widget.planId, task.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('任务已完成 ✓')),
        );
        _loadPlan();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('完成失败：$e')),
        );
      }
    }
  }

  Future<void> _showAddNoteDialog() async {
    final _formKey = GlobalKey<FormState>();
    final _titleController = TextEditingController();
    final _contentController = TextEditingController();
    String _selectedType = 'progress';

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('添加记录'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: const InputDecoration(labelText: '类型'),
                  items: const [
                    DropdownMenuItem(value: 'progress', child: Text('📊 进展')),
                    DropdownMenuItem(value: 'observation', child: Text('👀 观察')),
                    DropdownMenuItem(value: 'vet_visit', child: Text('🏥 就医')),
                    DropdownMenuItem(value: 'modification', child: Text('📝 调整')),
                  ],
                  onChanged: (value) => _selectedType = value!,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: '标题'),
                  validator: (v) => v?.isEmpty == true ? '请输入标题' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _contentController,
                  decoration: const InputDecoration(labelText: '内容'),
                  maxLines: 4,
                  validator: (v) => v?.isEmpty == true ? '请输入内容' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                try {
                  final api = context.read<ApiService>().carePlan;
                  await api.addNote(
                    planId: widget.planId,
                    noteType: _selectedType,
                    title: _titleController.text,
                    content: _contentController.text,
                    createdBy: 1, // TODO: 使用真实用户 ID
                  );
                  
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('记录已添加')),
                    );
                    _loadPlan();
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('添加失败：$e')),
                  );
                }
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'edit':
        // TODO: 编辑方案
        break;
      case 'archive':
        _confirmArchive();
        break;
      case 'delete':
        _confirmDelete();
        break;
    }
  }

  Future<void> _confirmArchive() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认归档'),
        content: const Text('归档后将不再显示在活跃列表中，可随时恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确认'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final api = context.read<ApiService>().carePlan;
        await api.archivePlan(widget.planId);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('方案已归档')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('归档失败：$e')),
          );
        }
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('删除后无法恢复，确定要删除吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final api = context.read<ApiService>().carePlan;
        await api.deletePlan(widget.planId);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('方案已删除')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('删除失败：$e')),
          );
        }
      }
    }
  }

  Color _getPlanColor(String planType) {
    switch (planType) {
      case 'puppy':
        return Colors.orange;
      case 'senior':
        return Colors.red;
      case 'health':
        return Colors.blue;
      case 'behavior':
        return Colors.purple;
      default:
        return Colors.green;
    }
  }

  Color _getTaskTypeColor(String taskType) {
    switch (taskType) {
      case 'feeding':
        return Colors.orange;
      case 'exercise':
        return Colors.blue;
      case 'grooming':
        return Colors.pink;
      case 'health_check':
        return Colors.red;
      case 'training':
        return Colors.purple;
      case 'medication':
      case 'supplement':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  IconData _getTaskTypeIcon(String taskType) {
    switch (taskType) {
      case 'feeding':
        return Icons.restaurant;
      case 'exercise':
        return Icons.directions_run;
      case 'grooming':
        return Icons.content_cut;
      case 'health_check':
        return Icons.medical_services;
      case 'training':
        return Icons.school;
      case 'medication':
      case 'supplement':
        return Icons.medication;
      default:
        return Icons.task;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getPriorityLabel(String priority) {
    switch (priority) {
      case 'high':
        return '高优先级';
      case 'medium':
        return '中优先级';
      case 'low':
        return '低优先级';
      default:
        return priority;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'active':
        return '进行中';
      case 'archived':
        return '已归档';
      case 'draft':
        return '草稿';
      default:
        return status;
    }
  }
}
