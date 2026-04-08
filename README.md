# 📱 Ai 宠 - Flutter 移动端

**版本：** v0.1.0  
**创建时间：** 2026-03-26  
**状态：** 开发中  

---

## 快速开始

### 1. 安装依赖

```bash
flutter pub get
```

### 2. 运行项目

```bash
# Chrome (推荐，快速测试)
flutter run -d chrome

# Windows (如果能编译)
flutter run -d windows

# 安卓真机 (需连接 USB)
flutter run
```

---

## 项目结构

```
mobile/
├── lib/
│   ├── main.dart              # 入口文件
│   ├── config/
│   │   ├── api.dart           # API 配置
│   │   └── theme.dart         # 主题配置
│   ├── models/
│   │   ├── user.dart          # 用户模型
│   │   ├── pet.dart           # 宠物模型
│   │   └── reminder.dart      # 提醒模型
│   ├── screens/
│   │   ├── login/             # 登录模块
│   │   │   └── login_screen.dart
│   │   ├── home/              # 首页模块
│   │   │   └── home_screen.dart
│   │   ├── pets/              # 宠物模块
│   │   │   ├── pet_list_screen.dart
│   │   │   └── pet_detail_screen.dart
│   │   └── reminders/         # 提醒模块
│   │       └── reminder_list_screen.dart
│   ├── widgets/
│   │   ├── common/            # 通用组件
│   │   └── pet/               # 宠物相关组件
│   └── services/
│       ├── api.dart           # API 服务
│       └── storage.dart       # 本地存储
├── pubspec.yaml               # 项目配置
└── README.md
```

---

## 技术栈

- **框架：** Flutter 3.x
- **状态管理：** Provider
- **HTTP 客户端：** Dio
- **本地存储：** SharedPreferences
- **路由：** GoRouter (可选)

---

## 开发进度

| 模块 | 进度 | 说明 |
|------|------|------|
| 项目初始化 | 0% | 待创建 |
| 登录/注册 | 0% | 待开发 |
| 宠物档案 | 0% | 待开发 |
| 提醒管理 | 0% | 待开发 |
| 知识库 | 0% | 待开发 |

---

## API 配置

开发环境 API 地址：`http://localhost:3000`

在 `lib/config/api.dart` 中配置。

---

## 调试技巧

### Chrome 调试
```bash
flutter run -d chrome
# 按 p 显示性能叠加层
# 按 w 打印层级结构
# 按 q 退出
```

### 热重载
保存文件自动热重载，或按 `r` 键。

### 热重启
按 `R` 键 (大写) 完全重启应用。

---

*最后更新：2026-03-26*
