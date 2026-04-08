import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../main.dart';
import '../../services/api.dart';

/// 创建/编辑提醒页面
class ReminderCreateScreen extends StatefulWidget {
  final String? petId;
  final String? petName;

  const ReminderCreateScreen({
    super.key,
    this.petId,
    this.petName,
  });

  @override
  State<ReminderCreateScreen> createState() => _ReminderCreateScreenState();
}

class _ReminderCreateScreenState extends State<ReminderCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  
  String _selectedType = 'vaccine';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedRepeat = 'none';
  String? _selectedPetId;
  List<dynamic> _pets = [];
  bool _isLoading = false;

  final List<Map<String, dynamic>> _reminderTypes = [
    {'id': 'vaccine', 'name': '疫苗接种', 'icon': Icons.medical_services, 'color': Colors.blue},
    {'id': 'checkup', 'name': '体检', 'icon': Icons.local_hospital, 'color': Colors.green},
    {'id': 'deworming_internal', 'name': '体内驱虫', 'icon': Icons.bug_report, 'color': Colors.orange},
    {'id': 'deworming_external', 'name': '体外驱虫', 'icon': Icons.bug_report, 'color': Colors.purple},
    {'id': 'grooming', 'name': '美容洗澡', 'icon': Icons.cleaning_services, 'color': Colors.pink},
    {'id': 'custom', 'name': '自定义', 'icon': Icons.edit, 'color': Colors.grey},
  ];

  final List<Map<String, String>> _repeatOptions = [
    {'id': 'none', 'name': '不重复'},
    {'id': 'daily', 'name': '每天'},
    {'id': 'weekly', 'name': '每周'},
    {'id': 'monthly', 'name': '每月'},
    {'id': 'yearly', 'name': '每年'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedPetId = widget.petId;
    _loadPets();
    
    // 根据类型设置默认名称
    _updateDefaultName();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadPets() async {
    try {
      final userProvider = context.read<UserProvider>();
      final userId = userProvider.userId;
      
      if (userId == null) return;
      
      final api = context.read<ApiService>();
      final result = await api.getPetList(userId);
      
      if (result['success']) {
        setState(() {
          _pets = result['data']['list'];
          if (_pets.isNotEmpty && _selectedPetId == null) {
            _selectedPetId = _pets.first['id'];
          }
        });
      }
    } catch (e) {
      // 忽略错误
    }
  }

  void _updateDefaultName() {
    final type = _reminderTypes.firstWhere(
      (t) => t['id'] == _selectedType,
      orElse: () => {'name': '提醒'},
    );
    _nameController.text = '${type['name']}提醒';
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.orange,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.orange,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _saveReminder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择宠物')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final dueDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final userProvider = context.read<UserProvider>();
      final userId = userProvider.userId;

      final api = ApiService();
      final result = await api.createReminder({
        'pet_id': _selectedPetId,
        'user_id': userId,
        'name': _nameController.text,
        'type': _selectedType,
        'due_date': (dueDateTime.millisecondsSinceEpoch / 1000).round(),
        'repeat_cycle': _selectedRepeat,
        'completed': false,
      });

      if (result['success']) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('提醒创建成功'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('创建失败：${result['message']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('创建失败：$e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedTypeInfo = _reminderTypes.firstWhere(
      (t) => t['id'] == _selectedType,
      orElse: () => {'name': '提醒', 'color': Colors.grey},
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('创建提醒'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveReminder,
            child: const Text(
              '保存',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 宠物选择
                  if (_pets.length > 1) ...[
                    const Text('选择宠物', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedPetId,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      items: _pets.map((pet) {
                        return DropdownMenuItem<String>(
                          value: pet['id'] as String,
                          child: Text(pet['name'] as String),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedPetId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                  
                  // 提醒名称
                  const Text('提醒名称', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: '输入提醒名称',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '请输入提醒名称';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // 提醒类型
                  const Text('提醒类型', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: _reminderTypes.length,
                    itemBuilder: (context, index) {
                      final type = _reminderTypes[index];
                      final isSelected = _selectedType == type['id'];
                      
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedType = type['id'];
                          });
                          _updateDefaultName();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? (type['color'] as Color).withOpacity(0.1)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected 
                                  ? type['color'] as Color 
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                type['icon'] as IconData,
                                size: 32,
                                color: isSelected 
                                    ? type['color'] as Color 
                                    : Colors.grey,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                type['name'] as String,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected 
                                      ? type['color'] as Color 
                                      : Colors.grey,
                                  fontWeight: isSelected ? FontWeight.bold : null,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // 日期选择
                  const Text('提醒日期', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _selectDate,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today, color: Colors.orange),
                          const SizedBox(width: 12),
                          Text(
                            DateFormat('yyyy 年 M 月 d 日').format(_selectedDate),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 时间选择
                  InkWell(
                    onTap: _selectTime,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.access_time, color: Colors.orange),
                          const SizedBox(width: 12),
                          Text(
                            _selectedTime.format(context),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 重复设置
                  const Text('重复提醒', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ..._repeatOptions.map((option) {
                    final isSelected = _selectedRepeat == option['id'];
                    return ListTile(
                      leading: Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                        color: isSelected ? Colors.orange : Colors.grey,
                      ),
                      title: Text(option['name']!),
                      onTap: () {
                        setState(() {
                          _selectedRepeat = option['id']!;
                        });
                      },
                    );
                  }),
                  const SizedBox(height: 32),

                  // 保存按钮
                  FilledButton.icon(
                    onPressed: _saveReminder,
                    icon: const Icon(Icons.save),
                    label: const Text('创建提醒'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
