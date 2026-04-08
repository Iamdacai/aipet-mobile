/// 养育方案 API 服务
library;

import 'package:dio/dio.dart';
import 'api.dart';

/// 养育方案数据模型
class CarePlan {
  final int id;
  final int petId;
  final int userId;
  final String planType;
  final String planName;
  final String species;
  final String? breed;
  final String ageStage;
  final List<String>? healthConditions;
  final List<String>? behaviorIssues;
  final String status;
  final DateTime startsAt;
  final DateTime? expiresAt;
  final DateTime? nextReviewAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<CarePlanTask>? tasks;
  final List<CarePlanNote>? notes;

  CarePlan({
    required this.id,
    required this.petId,
    required this.userId,
    required this.planType,
    required this.planName,
    required this.species,
    this.breed,
    required this.ageStage,
    this.healthConditions,
    this.behaviorIssues,
    required this.status,
    required this.startsAt,
    this.expiresAt,
    this.nextReviewAt,
    required this.createdAt,
    required this.updatedAt,
    this.tasks,
    this.notes,
  });

  factory CarePlan.fromJson(Map<String, dynamic> json) {
    return CarePlan(
      id: json['id'],
      petId: json['pet_id'],
      userId: json['user_id'],
      planType: json['plan_type'],
      planName: json['plan_name'],
      species: json['species'],
      breed: json['breed'],
      ageStage: json['age_stage'],
      healthConditions: json['health_conditions'] != null
          ? List<String>.from(json['health_conditions'])
          : null,
      behaviorIssues: json['behavior_issues'] != null
          ? List<String>.from(json['behavior_issues'])
          : null,
      status: json['status'],
      startsAt: DateTime.fromMillisecondsSinceEpoch(json['starts_at'] * 1000),
      expiresAt: json['expires_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['expires_at'] * 1000)
          : null,
      nextReviewAt: json['next_review_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['next_review_at'] * 1000)
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['created_at'] * 1000),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updated_at'] * 1000),
      tasks: json['tasks'] != null
          ? (json['tasks'] as List)
              .map((t) => CarePlanTask.fromJson(t))
              .toList()
          : null,
      notes: json['notes'] != null
          ? (json['notes'] as List)
              .map((n) => CarePlanNote.fromJson(n))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pet_id': petId,
      'user_id': userId,
      'plan_type': planType,
      'plan_name': planName,
      'species': species,
      'breed': breed,
      'age_stage': ageStage,
      'health_conditions': healthConditions,
      'behavior_issues': behaviorIssues,
      'status': status,
      'starts_at': startsAt.millisecondsSinceEpoch ~/ 1000,
      'expires_at': expiresAt?.millisecondsSinceEpoch ~/ 1000,
      'next_review_at': nextReviewAt?.millisecondsSinceEpoch ~/ 1000,
      'created_at': createdAt.millisecondsSinceEpoch ~/ 1000,
      'updated_at': updatedAt.millisecondsSinceEpoch ~/ 1000,
      if (tasks != null) 'tasks': tasks!.map((t) => t.toJson()).toList(),
      if (notes != null) 'notes': notes!.map((n) => n.toJson()).toList(),
    };
  }

  /// 获取阶段名称 (中文)
  String get stageName {
    const stageNames = {
      'puppy': '幼年期',
      'adolescent': '青少年期',
      'adult': '成年期',
      'senior': '老年期',
    };
    return stageNames[ageStage] ?? ageStage;
  }

  /// 获取方案类型名称
  String get planTypeName {
    const typeNames = {
      'regular': '常规养育',
      'puppy': '幼犬成长',
      'senior': '老年康养',
      'health': '健康护理',
      'behavior': '行为训练',
    };
    return typeNames[planType] ?? planType;
  }

  /// 获取待完成任务数
  int get pendingTaskCount {
    if (tasks == null) return 0;
    return tasks!.where((t) => !t.isCompleted).length;
  }

  /// 获取完成率
  double get completionRate {
    if (tasks == null || tasks!.isEmpty) return 0;
    final completed = tasks!.where((t) => t.isCompleted).length;
    return completed / tasks!.length;
  }
}

/// 养育方案任务模型
class CarePlanTask {
  final int id;
  final int planId;
  final String taskType;
  final String taskName;
  final String? taskDescription;
  final String frequency;
  final String? frequencyDetail;
  final int? durationMinutes;
  final String? intensity;
  final String priority;
  final String? category;
  final String? instructions;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? completedNote;
  final bool isNotified;
  final DateTime? dueDate;
  final DateTime? nextDueDate;
  final int sortOrder;
  final bool isActive;

  CarePlanTask({
    required this.id,
    required this.planId,
    required this.taskType,
    required this.taskName,
    this.taskDescription,
    required this.frequency,
    this.frequencyDetail,
    this.durationMinutes,
    this.intensity,
    required this.priority,
    this.category,
    this.instructions,
    required this.isCompleted,
    this.completedAt,
    this.completedNote,
    required this.isNotified,
    this.dueDate,
    this.nextDueDate,
    required this.sortOrder,
    required this.isActive,
  });

  factory CarePlanTask.fromJson(Map<String, dynamic> json) {
    return CarePlanTask(
      id: json['id'],
      planId: json['plan_id'],
      taskType: json['task_type'],
      taskName: json['task_name'],
      taskDescription: json['task_description'],
      frequency: json['frequency'],
      frequencyDetail: json['frequency_detail'],
      durationMinutes: json['duration_minutes'],
      intensity: json['intensity'],
      priority: json['priority'],
      category: json['category'],
      instructions: json['instructions'],
      isCompleted: json['is_completed'] == 1 || json['is_completed'] == true,
      completedAt: json['completed_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['completed_at'] * 1000)
          : null,
      completedNote: json['completed_note'],
      isNotified: json['is_notified'] == 1 || json['is_notified'] == true,
      dueDate: json['due_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['due_date'] * 1000)
          : null,
      nextDueDate: json['next_due_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['next_due_date'] * 1000)
          : null,
      sortOrder: json['sort_order'] ?? 0,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plan_id': planId,
      'task_type': taskType,
      'task_name': taskName,
      'task_description': taskDescription,
      'frequency': frequency,
      'frequency_detail': frequencyDetail,
      'duration_minutes': durationMinutes,
      'intensity': intensity,
      'priority': priority,
      'category': category,
      'instructions': instructions,
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt?.millisecondsSinceEpoch ~/ 1000,
      'completed_note': completedNote,
      'is_notified': isNotified ? 1 : 0,
      'due_date': dueDate?.millisecondsSinceEpoch ~/ 1000,
      'next_due_date': nextDueDate?.millisecondsSinceEpoch ~/ 1000,
      'sort_order': sortOrder,
      'is_active': isActive ? 1 : 0,
    };
  }

  /// 获取任务类型名称
  String get taskTypeName {
    const names = {
      'feeding': '🍖 饮食',
      'exercise': '🏃 运动',
      'grooming': '✂️ 美容',
      'health_check': '🏥 健康检查',
      'training': '🎓 训练',
      'medication': '💊 用药',
      'supplement': '💊 营养补充',
      'custom': '📝 自定义',
    };
    return names[taskType] ?? taskType;
  }

  /// 获取频率描述
  String get frequencyDescription {
    const frequencies = {
      'daily': '每日',
      'weekly': '每周',
      'monthly': '每月',
      'quarterly': '每季度',
      'yearly': '每年',
      'once': '一次性',
      'custom': '自定义',
    };
    return '${frequencies[frequency] ?? frequency}${frequencyDetail != null ? ' ($frequencyDetail)' : ''}';
  }

  /// 获取优先级颜色
  String get priorityColor {
    switch (priority) {
      case 'high':
        return 'FF5252';
      case 'medium':
        return 'FFB74D';
      case 'low':
        return '81C784';
      default:
        return '81C784';
    }
  }
}

/// 养育方案笔记模型
class CarePlanNote {
  final int id;
  final int planId;
  final String noteType;
  final String? title;
  final String content;
  final List<String>? attachments;
  final bool isPrivate;
  final int createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  CarePlanNote({
    required this.id,
    required this.planId,
    required this.noteType,
    this.title,
    required this.content,
    this.attachments,
    required this.isPrivate,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CarePlanNote.fromJson(Map<String, dynamic> json) {
    return CarePlanNote(
      id: json['id'],
      planId: json['plan_id'],
      noteType: json['note_type'],
      title: json['title'],
      content: json['content'],
      attachments: json['attachments'] != null
          ? List<String>.from(json['attachments'])
          : null,
      isPrivate: json['is_private'] == 1 || json['is_private'] == true,
      createdBy: json['created_by'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['created_at'] * 1000),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updated_at'] * 1000),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plan_id': planId,
      'note_type': noteType,
      'title': title,
      'content': content,
      'attachments': attachments,
      'is_private': isPrivate ? 1 : 0,
      'created_by': createdBy,
      'created_at': createdAt.millisecondsSinceEpoch ~/ 1000,
      'updated_at': updatedAt.millisecondsSinceEpoch ~/ 1000,
    };
  }

  /// 获取笔记类型名称
  String get noteTypeName {
    const names = {
      'progress': '📊 进展',
      'observation': '👀 观察',
      'vet_visit': '🏥 就医',
      'modification': '📝 调整',
      'other': '📝 其他',
    };
    return names[noteType] ?? noteType;
  }
}

/// 养育方案 API 服务
class CarePlanApi {
  final Dio _dio;

  CarePlanApi(this._dio);

  /// 生成养育方案
  Future<CarePlan> generatePlan({
    required int petId,
    required int userId,
    Map<String, dynamic>? petInfo,
  }) async {
    final response = await _dio.post(
      '/api/care-plans/generate',
      data: {
        'pet_id': petId,
        'user_id': userId,
        if (petInfo != null) 'pet_info': petInfo,
      },
    );

    if (response.data['success'] == true) {
      return CarePlan.fromJson(response.data['data']['plan']);
    } else {
      throw ApiException(response.data['error'] ?? '生成方案失败');
    }
  }

  /// 获取方案列表
  Future<List<CarePlan>> getPlans({
    int? userId,
    int? petId,
    String status = 'active',
  }) async {
    final response = await _dio.get(
      '/api/care-plans',
      queryParameters: {
        if (userId != null) 'user_id': userId,
        if (petId != null) 'pet_id': petId,
        'status': status,
      },
    );

    if (response.data['success'] == true) {
      return (response.data['data'] as List)
          .map((json) => CarePlan.fromJson(json))
          .toList();
    } else {
      throw ApiException(response.data['error'] ?? '获取方案列表失败');
    }
  }

  /// 获取方案详情
  Future<CarePlan> getPlanDetail(int planId, {int? userId}) async {
    final response = await _dio.get(
      '/api/care-plans/$planId',
      queryParameters: {
        if (userId != null) 'user_id': userId,
      },
    );

    if (response.data['success'] == true) {
      return CarePlan.fromJson(response.data['data']);
    } else {
      throw ApiException(response.data['error'] ?? '获取方案详情失败');
    }
  }

  /// 获取待完成任务
  Future<List<CarePlanTask>> getPendingTasks(int planId) async {
    final response = await _dio.get(
      '/api/care-plans/$planId/tasks/pending',
    );

    if (response.data['success'] == true) {
      return (response.data['data'] as List)
          .map((json) => CarePlanTask.fromJson(json))
          .toList();
    } else {
      throw ApiException(response.data['error'] ?? '获取待完成任务失败');
    }
  }

  /// 完成任务
  Future<void> completeTask(int planId, int taskId, {String? note}) async {
    final response = await _dio.post(
      '/api/care-plans/$planId/tasks/$taskId/complete',
      data: {
        if (note != null) 'note': note,
      },
    );

    if (response.data['success'] != true) {
      throw ApiException(response.data['error'] ?? '完成任务失败');
    }
  }

  /// 添加笔记
  Future<CarePlanNote> addNote({
    required int planId,
    required String noteType,
    required String content,
    String? title,
    List<String>? attachments,
    bool isPrivate = true,
    required int createdBy,
  }) async {
    final response = await _dio.post(
      '/api/care-plans/$planId/notes',
      data: {
        'note_type': noteType,
        'content': content,
        if (title != null) 'title': title,
        if (attachments != null) 'attachments': attachments,
        'is_private': isPrivate,
        'created_by': createdBy,
      },
    );

    if (response.data['success'] == true) {
      return CarePlanNote.fromJson(response.data['data']);
    } else {
      throw ApiException(response.data['error'] ?? '添加笔记失败');
    }
  }

  /// 获取笔记列表
  Future<List<CarePlanNote>> getNotes(int planId, {int? userId}) async {
    final response = await _dio.get(
      '/api/care-plans/$planId/notes',
      queryParameters: {
        if (userId != null) 'user_id': userId,
      },
    );

    if (response.data['success'] == true) {
      return (response.data['data'] as List)
          .map((json) => CarePlanNote.fromJson(json))
          .toList();
    } else {
      throw ApiException(response.data['error'] ?? '获取笔记失败');
    }
  }

  /// 更新方案
  Future<CarePlan> updatePlan(int planId, Map<String, dynamic> updates) async {
    final response = await _dio.put(
      '/api/care-plans/$planId',
      data: updates,
    );

    if (response.data['success'] == true) {
      return CarePlan.fromJson(response.data['data']);
    } else {
      throw ApiException(response.data['error'] ?? '更新方案失败');
    }
  }

  /// 归档方案
  Future<void> archivePlan(int planId) async {
    final response = await _dio.post(
      '/api/care-plans/$planId/archive',
    );

    if (response.data['success'] != true) {
      throw ApiException(response.data['error'] ?? '归档方案失败');
    }
  }

  /// 删除方案
  Future<void> deletePlan(int planId) async {
    final response = await _dio.delete(
      '/api/care-plans/$planId',
    );

    if (response.data['success'] != true) {
      throw ApiException(response.data['error'] ?? '删除方案失败');
    }
  }
}
