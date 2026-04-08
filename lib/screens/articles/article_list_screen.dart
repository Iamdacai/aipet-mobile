import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api.dart';
import 'article_detail_screen.dart';

/// 知识库文章列表页面
class ArticleListScreen extends StatefulWidget {
  const ArticleListScreen({super.key});

  @override
  State<ArticleListScreen> createState() => _ArticleListScreenState();
}

class _ArticleListScreenState extends State<ArticleListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _articles = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = 'all';

  final List<Map<String, dynamic>> _categories = [
    {'id': 'all', 'name': '全部', 'icon': Icons.apps},
    {'id': 'newbie', 'name': '新手', 'icon': Icons.school},
    {'id': 'daily_care', 'name': '护理', 'icon': Icons.cleaning_services},
    {'id': 'disease', 'name': '疾病', 'icon': Icons.local_hospital},
    {'id': 'training', 'name': '训练', 'icon': Icons.psychology},
    {'id': 'nutrition', 'name': '营养', 'icon': Icons.restaurant},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadArticles();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadArticles({String? category}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = context.read<ApiService>();
      final result = await api.getArticleList(
        category: category != 'all' ? category : null,
        page: 1,
        limit: 20,
      );

      if (result['success']) {
        setState(() {
          _articles = result['data']['list'];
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
        title: const Text('健康知识'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: '文章'),
            Tab(icon: Icon(Icons.search), text: '搜索'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildArticleList(),
          _buildSearchTab(),
        ],
      ),
    );
  }

  Widget _buildArticleList() {
    return Column(
      children: [
        // 分类筛选
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final isSelected = _selectedCategory == cat['id'];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(cat['icon'], size: 16),
                      const SizedBox(width: 4),
                      Text(cat['name']),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = cat['id'];
                    });
                    _loadArticles(category: cat['id']);
                  },
                ),
              );
            },
          ),
        ),
        const Divider(height: 1),

        // 文章列表
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? _buildErrorView()
                  : _articles.isEmpty
                      ? _buildEmptyView()
                      : RefreshIndicator(
                          onRefresh: () =>
                              _loadArticles(category: _selectedCategory),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _articles.length,
                            itemBuilder: (context, index) {
                              final article = _articles[index];
                              return _ArticleCard(article: article);
                            },
                          ),
                        ),
        ),
      ],
    );
  }

  Widget _buildSearchTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: '搜索健康知识...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  // TODO: 清空搜索
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onSubmitted: (query) {
              // TODO: 执行搜索
            },
          ),
          const SizedBox(height: 24),
          const Text(
            '热门搜索',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SearchTag('疫苗接种'),
              _SearchTag('驱虫'),
              _SearchTag('幼猫喂养'),
              _SearchTag('皮肤病'),
              _SearchTag('训练'),
              _SearchTag('营养搭配'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text('加载失败：$_error'),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _loadArticles(category: _selectedCategory),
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
          const Icon(Icons.article_outlined, size: 64, color: Colors.orange),
          const SizedBox(height: 16),
          const Text(
            '暂无文章',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            '内容正在准备中',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// 文章卡片
class _ArticleCard extends StatelessWidget {
  final dynamic article;

  const _ArticleCard({required this.article});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ArticleDetailScreen(article: article),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 封面图
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: article['cover_image'] != null
                    ? Image.network(
                        article['cover_image'],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image),
                        ),
                      )
                    : Container(
                        color: Colors.orange.shade100,
                        child: Icon(
                          Icons.pets,
                          size: 48,
                          color: Colors.orange.shade300,
                        ),
                      ),
              ),
            ),
            // 内容
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 分类标签
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _getCategoryName(article['category'] as String?),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // 标题
                  Text(
                    article['title'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // 摘要
                  Text(
                    article['summary'] ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // 统计信息
                  Row(
                    children: [
                      Icon(Icons.remove_red_eye, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${article['view_count'] ?? 0}',
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.favorite, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${article['favorite_count'] ?? 0}',
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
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
}

// 搜索标签
class _SearchTag extends StatelessWidget {
  final String label;

  const _SearchTag(this.label);

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        // TODO: 执行搜索
      },
    );
  }
}
