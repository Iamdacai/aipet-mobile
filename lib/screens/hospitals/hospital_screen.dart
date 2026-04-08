import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../services/api.dart';

/// 附近医院页面
class HospitalScreen extends StatefulWidget {
  const HospitalScreen({super.key});

  @override
  State<HospitalScreen> createState() => _HospitalScreenState();
}

class _HospitalScreenState extends State<HospitalScreen> {
  final MapController _mapController = MapController();
  List<dynamic> _hospitals = [];
  bool _isLoading = true;
  String? _error;
  LatLng _currentPosition = const LatLng(39.9042, 116.4074); // 默认北京
  dynamic _selectedHospital;

  @override
  void initState() {
    super.initState();
    _loadHospitals();
  }

  Future<void> _loadHospitals() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // TODO: 调用后端 API 获取附近医院
      // 暂时使用模拟数据
      await Future.delayed(const Duration(seconds: 1));
      
      setState(() {
        _hospitals = [
          {
            'id': '1',
            'name': '北京关爱宠物医院',
            'address': '北京市朝阳区建国路 88 号',
            'distance': '1.2km',
            'rating': 4.8,
            'reviews': 256,
            'phone': '010-12345678',
            'hours': '09:00-21:00',
            'services': ['诊疗', '疫苗', '美容', '住院'],
            'lat': 39.908,
            'lng': 116.410,
          },
          {
            'id': '2',
            'name': '汪汪喵宠物医院',
            'address': '北京市海淀区中关村大街 1 号',
            'distance': '2.5km',
            'rating': 4.6,
            'reviews': 189,
            'phone': '010-87654321',
            'hours': '09:00-20:00',
            'services': ['诊疗', '疫苗', '体检'],
            'lat': 39.905,
            'lng': 116.405,
          },
          {
            'id': '3',
            'name': '宠物之家动物医院',
            'address': '北京市东城区东长安街 1 号',
            'distance': '3.1km',
            'rating': 4.9,
            'reviews': 342,
            'phone': '010-66668888',
            'hours': '24 小时',
            'services': ['诊疗', '疫苗', '美容', '住院', '急诊'],
            'lat': 39.902,
            'lng': 116.415,
          },
          {
            'id': '4',
            'name': '小动物保护协会医院',
            'address': '北京市西城区西单北大街 1 号',
            'distance': '4.0km',
            'rating': 4.7,
            'reviews': 178,
            'phone': '010-99998888',
            'hours': '09:00-22:00',
            'services': ['诊疗', '疫苗', '绝育'],
            'lat': 39.910,
            'lng': 116.400,
          },
        ];
      });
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

  void _showHospitalDetail(dynamic hospital) {
    setState(() {
      _selectedHospital = hospital;
    });

    _mapController.move(
      LatLng(hospital['lat'], hospital['lng']),
      _mapController.zoom,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _HospitalDetailSheet(hospital: hospital),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('附近医院'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              // TODO: 获取当前位置
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('定位功能开发中...')),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // 地图
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition,
              initialZoom: 13,
              onTap: (_, __) {
                setState(() {
                  _selectedHospital = null;
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.aipet.app',
              ),
              MarkerLayer(
                markers: _hospitals.map((hospital) {
                  return Marker(
                    point: LatLng(hospital['lat'], hospital['lng']),
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () => _showHospitalDetail(hospital),
                      child: const Icon(
                        Icons.local_hospital,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // 加载指示器
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),

          // 错误提示
          if (_error != null)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('加载失败：$_error'),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _loadHospitals,
                    icon: const Icon(Icons.refresh),
                    label: const Text('重试'),
                  ),
                ],
              ),
            ),

          // 医院列表 (底部)
          if (!_isLoading && _error == null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: DraggableScrollableSheet(
                initialChildSize: 0.3,
                minChildSize: 0.2,
                maxChildSize: 0.6,
                builder: (context, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // 拖动手柄
                        Container(
                          margin: const EdgeInsets.only(top: 12),
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // 标题
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              const Text(
                                '附近医院',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${_hospitals.length}家',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        // 列表
                        Expanded(
                          child: ListView.builder(
                            controller: scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: _hospitals.length,
                            itemBuilder: (context, index) {
                              final hospital = _hospitals[index];
                              return _HospitalListItem(
                                hospital: hospital,
                                onTap: () => _showHospitalDetail(hospital),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// 医院列表项
class _HospitalListItem extends StatelessWidget {
  final dynamic hospital;
  final VoidCallback onTap;

  const _HospitalListItem({
    required this.hospital,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      hospital['name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 14, color: Colors.orange),
                        const SizedBox(width: 4),
                        Text(
                          '${hospital['rating']}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      hospital['address'],
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.directions_walk, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    '距离${hospital['distance']}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    hospital['hours'],
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: (hospital['services'] as List).take(4).map((service) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      service,
                      style: const TextStyle(fontSize: 11),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 医院详情弹窗
class _HospitalDetailSheet extends StatelessWidget {
  final dynamic hospital;

  const _HospitalDetailSheet({required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 拖动手柄
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 医院名称
          Text(
            hospital['name'],
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          // 评分
          Row(
            children: [
              const Icon(Icons.star, color: Colors.orange, size: 20),
              const SizedBox(width: 4),
              Text(
                '${hospital['rating']}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ' (${hospital['reviews']}条评价)',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const Divider(height: 32),

          // 信息
          _InfoRow(
            icon: Icons.location_on,
            label: '地址',
            value: hospital['address'],
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.directions_walk,
            label: '距离',
            value: hospital['distance'],
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.access_time,
            label: '营业时间',
            value: hospital['hours'],
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.phone,
            label: '电话',
            value: hospital['phone'],
            isAction: true,
            onTap: () {
              // TODO: 拨打电话
            },
          ),
          const SizedBox(height: 20),

          // 服务项目
          const Text(
            '服务项目',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: (hospital['services'] as List).map((service) {
              return Chip(
                label: Text(service),
                backgroundColor: Colors.orange.withOpacity(0.1),
                labelStyle: const TextStyle(color: Colors.orange),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // 操作按钮
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // TODO: 导航
                  },
                  icon: const Icon(Icons.directions),
                  label: const Text('导航'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    // TODO: 预约
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('预约功能开发中...')),
                    );
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('预约'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isAction;
  final VoidCallback? onTap;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isAction = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              isAction
                  ? InkWell(
                      onTap: onTap,
                      child: Text(
                        value,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.orange,
                        ),
                      ),
                    )
                  : Text(
                      value,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
