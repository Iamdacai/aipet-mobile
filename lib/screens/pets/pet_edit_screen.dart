import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../main.dart';
import '../../services/api.dart';

/// 添加/编辑宠物页面
class PetEditScreen extends StatefulWidget {
  final int? petId; // 如果为 null，表示新增；否则为编辑

  const PetEditScreen({super.key, this.petId});

  @override
  State<PetEditScreen> createState() => _PetEditScreenState();
}

class _PetEditScreenState extends State<PetEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _colorController = TextEditingController();
  final _markingsController = TextEditingController();

  DateTime? _birthday;
  DateTime? _adoptDate;
  String? _species = 'cat';
  String? _breed; // 改为存储选中的品种 ID
  String? _gender = 'male';
  String? _source = 'other';
  double? _weight;
  bool _isNeutered = false;
  bool _isPrimary = false;

  File? _avatarImage;
  final _picker = ImagePicker();

  bool _isLoading = false;
  List<Map<String, dynamic>> _breeds = []; // 品种列表
  bool _isLoadingBreeds = false;

  @override
  void initState() {
    super.initState();
    _loadBreeds(); // 加载品种列表
    if (widget.petId != null) {
      _loadPetData();
    }
  }

  Future<void> _loadBreeds() async {
    setState(() => _isLoadingBreeds = true);
    try {
      final api = context.read<ApiService>();
      final result = await api.getPetBreeds(_species);
      
      if (result['success']) {
        setState(() {
          _breeds = List<Map<String, dynamic>>.from(result['data']);
        });
      }
    } catch (e) {
      debugPrint('加载品种列表失败：$e');
    } finally {
      setState(() => _isLoadingBreeds = false);
    }
  }

  Future<void> _loadPetData() async {
    setState(() => _isLoading = true);

    try {
      final api = context.read<ApiService>();
      final result = await api.getPetDetail(widget.petId!);

      if (result['success']) {
        final pet = result['data'];
        _nameController.text = pet['name'] ?? '';
        _breed = pet['breed'] ?? ''; // 存储品种 ID
        _colorController.text = pet['color'] ?? '';
        _markingsController.text = pet['markings'] ?? '';
        
        _species = pet['species'];
        _gender = pet['gender'];
        _source = pet['source'];
        _isNeutered = pet['is_neutered'] == 1;
        _isPrimary = pet['is_primary'] == 1;
        _weight = pet['weight']?.toDouble();
        
        // 重新加载对应物种的品种列表
        _loadBreeds();

        if (pet['birthday'] != null) {
          _birthday = DateTime.fromMillisecondsSinceEpoch(
            pet['birthday'] * 1000,
          );
        }

        if (pet['adopt_date'] != null) {
          _adoptDate = DateTime.fromMillisecondsSinceEpoch(
            pet['adopt_date'] * 1000,
          );
        }
      }
    } catch (e) {
      _showError('加载宠物信息失败：$e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _colorController.dispose();
    _markingsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (image != null) {
        setState(() {
          _avatarImage = File(image.path);
        });
      }
    } catch (e) {
      _showError('选择图片失败：$e');
    }
  }

  Future<void> _selectBirthday() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime.now().subtract(const Duration(days: 365)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _birthday = picked;
      });
    }
  }

  Future<void> _selectAdoptDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _adoptDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _adoptDate = picked;
      });
    }
  }

  Future<void> _savePet() async {
    if (!_formKey.currentState!.validate()) return;

    if (_birthday == null) {
      _showError('请选择宠物生日');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userProvider = context.read<UserProvider>();
      final userId = userProvider.userId;
      final api = context.read<ApiService>();

      final petData = {
        'userId': userId,
        'name': _nameController.text.trim(),
        'species': _species,
        'breed': _breed ?? '',
        'gender': _gender,
        'birthday': _birthday!.millisecondsSinceEpoch ~/ 1000,
        'weight': _weight,
        'isNeutered': _isNeutered,
        'color': _colorController.text.trim(),
        'markings': _markingsController.text.trim(),
        'source': _source,
        'isPrimary': _isPrimary,
      };

      if (_adoptDate != null) {
        petData['adoptDate'] = _adoptDate!.millisecondsSinceEpoch ~/ 1000;
      }

      Map<String, dynamic> result;

      if (widget.petId != null) {
        // 编辑
        result = await api.updatePet(widget.petId!, petData);
      } else {
        // 新增
        result = await api.createPet(petData);
      }

      if (result['success']) {
        if (mounted) {
          Navigator.pop(context, true); // 返回并刷新列表
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.petId != null ? '更新成功' : '添加成功'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        _showError(result['message'] ?? '操作失败');
      }
    } catch (e) {
      _showError('保存失败：$e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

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
    if (_isLoading && widget.petId != null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.petId != null ? '编辑宠物' : '添加宠物'),
        actions: [
          if (widget.petId != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _deletePet,
              color: Colors.red,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 头像上传
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.orange.shade100,
                  backgroundImage: _avatarImage != null
                      ? FileImage(_avatarImage!)
                      : null,
                  child: _avatarImage == null
                      ? const Icon(Icons.add_a_photo, size: 40)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.camera_alt),
                label: const Text('上传头像'),
              ),
            ),
            const SizedBox(height: 24),

            // 基本信息
            _buildSectionTitle('基本信息'),
            const SizedBox(height: 12),

            // 昵称
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '昵称 *',
                hintText: '给毛孩子起个名字',
                prefixIcon: Icon(Icons.pets),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入宠物昵称';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 物种
            DropdownButtonFormField<String>(
              value: _species,
              decoration: const InputDecoration(
                labelText: '物种 *',
                prefixIcon: Icon(Icons.category),
              ),
              items: const [
                DropdownMenuItem(value: 'cat', child: Text('🐱 猫')),
                DropdownMenuItem(value: 'dog', child: Text('🐶 狗')),
                DropdownMenuItem(value: 'rabbit', child: Text('🐰 兔子')),
                DropdownMenuItem(value: 'hamster', child: Text('🐹 仓鼠')),
                DropdownMenuItem(value: 'bird', child: Text('🐦 鸟类')),
                DropdownMenuItem(value: 'fish', child: Text('🐠 鱼类')),
                DropdownMenuItem(value: 'turtle', child: Text('🐢 龟类')),
                DropdownMenuItem(value: 'lizard', child: Text('🦎 蜥蜴')),
                DropdownMenuItem(value: 'snake', child: Text('🐍 蛇')),
                DropdownMenuItem(value: 'chinchilla', child: Text('🦦 龙猫')),
                DropdownMenuItem(value: 'hedgehog', child: Text('🦔 刺猬')),
                DropdownMenuItem(value: 'ferret', child: Text('🦨 雪貂')),
                DropdownMenuItem(value: 'guinea_pig', child: Text('🐹 豚鼠')),
                DropdownMenuItem(value: 'parrot', child: Text('🦜 鹦鹉')),
                DropdownMenuItem(value: 'other', child: Text('🐾 其他')),
              ],
              onChanged: (value) {
                setState(() {
                  _species = value;
                  _breed = null; // 重置品种选择
                });
                _loadBreeds(); // 重新加载对应物种的品种列表
              },
            ),
            const SizedBox(height: 16),

            // 品种
            _isLoadingBreeds
                ? const Center(child: CircularProgressIndicator())
                : DropdownButtonFormField<String>(
              value: _breeds.isNotEmpty && (_breed == null || _breeds.every((b) => b['id'] != _breed))
                  ? null
                  : _breed,
              decoration: const InputDecoration(
                labelText: '品种 *',
                prefixIcon: Icon(Icons.pets_outlined),
              ),
              hint: const Text('请选择品种'),
              items: [
                ..._breeds.map((breed) => DropdownMenuItem(
                  value: breed['id'],
                  child: Text('${breed['nameZh']} (${breed['nameEn']})'),
                )),
                const DropdownMenuItem(
                  value: 'other',
                  child: Text('🐾 其他'),
                ),
              ],
              onChanged: (value) {
                setState(() => _breed = value);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请选择品种';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 性别
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: const InputDecoration(
                labelText: '性别 *',
                prefixIcon: Icon(Icons.male),
              ),
              items: const [
                DropdownMenuItem(value: 'male', child: Text('♂ 公')),
                DropdownMenuItem(value: 'female', child: Text('♀ 母')),
              ],
              onChanged: (value) {
                setState(() => _gender = value);
              },
            ),
            const SizedBox(height: 16),

            // 生日
            InkWell(
              onTap: _selectBirthday,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: '生日 *',
                  prefixIcon: Icon(Icons.cake),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _birthday != null
                          ? '${_birthday!.year}年${_birthday!.month}月${_birthday!.day}日'
                          : '请选择',
                      style: TextStyle(
                        fontSize: 16,
                        color: _birthday != null
                            ? Colors.black
                            : Colors.grey,
                      ),
                    ),
                    const Icon(Icons.calendar_today, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 体重
            TextFormField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '体重 (kg)',
                hintText: '例如：4.5',
                prefixIcon: Icon(Icons.monitor_weight),
                suffixText: 'kg',
              ),
              onChanged: (value) {
                _weight = double.tryParse(value);
              },
            ),
            const SizedBox(height: 24),

            // 详细信息
            _buildSectionTitle('详细信息'),
            const SizedBox(height: 12),

            // 毛色
            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(
                labelText: '毛色',
                hintText: '例如：银渐层、金色',
                prefixIcon: Icon(Icons.palette),
              ),
            ),
            const SizedBox(height: 16),

            // 特殊标记
            TextFormField(
              controller: _markingsController,
              decoration: const InputDecoration(
                labelText: '特殊标记',
                hintText: '用于寻宠识别的特征',
                prefixIcon: Icon(Icons.bookmark),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // 领养日期
            InkWell(
              onTap: _selectAdoptDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: '领养日期',
                  prefixIcon: Icon(Icons.event),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _adoptDate != null
                          ? '${_adoptDate!.year}年${_adoptDate!.month}月${_adoptDate!.day}日'
                          : '请选择',
                      style: TextStyle(
                        fontSize: 16,
                        color: _adoptDate != null
                            ? Colors.black
                            : Colors.grey,
                      ),
                    ),
                    const Icon(Icons.calendar_today, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 来源
            DropdownButtonFormField<String>(
              value: _source,
              decoration: const InputDecoration(
                labelText: '来源',
                prefixIcon: Icon(Icons.home),
              ),
              items: const [
                DropdownMenuItem(value: 'purchase', child: Text('购买')),
                DropdownMenuItem(value: 'adopt', child: Text('领养')),
                DropdownMenuItem(value: 'rescue', child: Text('流浪救助')),
                DropdownMenuItem(value: 'other', child: Text('其他')),
              ],
              onChanged: (value) {
                setState(() => _source = value);
              },
            ),
            const SizedBox(height: 24),

            // 选项
            _buildSectionTitle('选项'),
            const SizedBox(height: 12),

            // 绝育状态
            SwitchListTile(
              title: const Text('已绝育'),
              subtitle: const Text('帮助管理健康计划'),
              value: _isNeutered,
              onChanged: (value) {
                setState(() => _isNeutered = value);
              },
            ),

            // 主宠物
            SwitchListTile(
              title: const Text('设为主宠物'),
              subtitle: const Text('多宠物时快速切换'),
              value: _isPrimary,
              onChanged: (value) {
                setState(() => _isPrimary = value);
              },
            ),
            const SizedBox(height: 32),

            // 保存按钮
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _savePet,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(_isLoading ? '保存中...' : '保存'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Future<void> _deletePet() async {
    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这个宠物档案吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);

      try {
        final api = context.read<ApiService>();
        final result = await api.deletePet(widget.petId!);

        if (result['success']) {
          if (mounted) {
            Navigator.pop(context, true);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('删除成功'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          _showError(result['message'] ?? '删除失败');
        }
      } catch (e) {
        _showError('删除失败：$e');
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }
}
