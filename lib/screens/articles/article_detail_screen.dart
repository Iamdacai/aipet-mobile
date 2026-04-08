import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// 文章详情页面
class ArticleDetailScreen extends StatelessWidget {
  final dynamic article;

  const ArticleDetailScreen({
    super.key,
    required this.article,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('文章详情'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: 分享功能
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('分享功能开发中...')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              // TODO: 收藏功能
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('已收藏')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 封面图
            if (article['cover_image'] != null)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  article['cover_image'],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 200,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.image, size: 64),
                  ),
                ),
              ),

            // 内容区域
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 分类标签
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getCategoryName(article['category']),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 标题
                  Text(
                    article['title']?.toString() ?? '',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 作者和发布时间
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.orange,
                        child: const Icon(Icons.pets, size: 20, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        article['author'] ?? 'Ai 宠编辑',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        _formatTime(article['created_at']),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // 统计信息
                  Row(
                    children: [
                      _StatItem(
                        icon: Icons.remove_red_eye,
                        value: '${article['view_count'] ?? 0}',
                        label: '阅读',
                      ),
                      const SizedBox(width: 16),
                      _StatItem(
                        icon: Icons.favorite,
                        value: '${article['favorite_count'] ?? 0}',
                        label: '收藏',
                      ),
                      const SizedBox(width: 16),
                      _StatItem(
                        icon: Icons.share,
                        value: '${article['share_count'] ?? 0}',
                        label: '分享',
                      ),
                    ],
                  ),
                  const Divider(height: 32),

                  // 正文内容
                  Text(
                    article['content'] ?? '',
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.8,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 标签
                  if (article['tags'] != null && (article['tags'] as List).isNotEmpty) ...[
                    const Text(
                      '相关标签',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: (article['tags'] as List).map((tag) {
                        return Chip(
                          label: Text(tag),
                          backgroundColor: Colors.grey.shade100,
                          labelStyle: const TextStyle(fontSize: 12),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // 推荐文章
                  const Text(
                    '推荐阅读',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildRecommendedArticles(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCategoryName(String? category) {
    switch (category) {
      case 'newbie':
        return '新手入门';
      case 'daily_care':
        return '日常护理';
      case 'disease':
        return '疾病预防';
      case 'training':
        return '行为训练';
      case 'nutrition':
        return '营养保健';
      default:
        return '其他';
    }
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return '未知时间';
    
    try {
      final date = timestamp is int
          ? DateTime.fromMillisecondsSinceEpoch(timestamp * 1000)
          : DateTime.parse(timestamp);
      return DateFormat('yyyy-MM-dd').format(date);
    } catch (e) {
      return '未知时间';
    }
  }

  Widget _buildRecommendedArticles() {
    // 模拟推荐文章
    final recommendedArticles = [
      {
        'title': '新手养猫必备清单，这些物品你准备好了吗？',
        'category': 'newbie',
        'views': 1234,
      },
      {
        'title': '猫咪疫苗接种全攻略，铲屎官必看',
        'category': 'disease',
        'views': 2345,
      },
      {
        'title': '如何训练猫咪使用猫砂盆？',
        'category': 'training',
        'views': 987,
      },
    ];

    return Column(
      children: recommendedArticles.map((article) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () {
              // TODO: 跳转到推荐文章
            },
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                Container(
                  width: 100,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.pets, color: Colors.orange),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article['title'] as String,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            _getCategoryName(article['category'] as String?),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.remove_red_eye, size: 10, color: Colors.grey),
                          const SizedBox(width: 2),
                          Text(
                            '${article['views']}',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }
}
