# 📱 Ai 宠 App - 安装与测试指南

**版本：** v0.1.0  
**更新时间：** 2026-03-27  
**开发框架：** Flutter 3.24.0

---

## 📋 系统要求

### Android 真机/模拟器
- Android 5.0+ (API 21+)
- Android SDK
- USB 调试模式 (真机)

### iOS 真机/模拟器
- macOS (必须)
- Xcode 14+
- iOS 14+

### Windows 桌面版 (可选)
- Windows 10+
- Visual Studio 2022

---

## 🔧 环境配置

### 当前状态检查

```bash
# 检查 Flutter 环境
flutter doctor

# 查看连接的设备
flutter devices
```

### 缺失组件

根据 `flutter doctor` 输出，你需要：

1. **Android SDK** - 安装 Android Studio
   - 下载：https://developer.android.com/studio
   - 安装后运行一次，会自动安装 SDK

2. **或者使用 Chrome 测试** (无需 Android SDK)
   ```bash
   flutter run -d chrome
   ```

---

## 📦 构建安装包

### Android APK

```bash
cd C:\Users\David\.openclaw\workspace\pet-economy-research\projects\aipet-app\mobile

# 构建 Release APK
flutter build apk --release

# 输出位置
build/app/outputs/flutter-apk/app-release.apk
```

### Web 版 (可选)

```bash
flutter build web

# 输出位置
build/web/
```

---

## 📱 安装方法

### 方法 1：USB 连接真机

1. **手机开启 USB 调试**
   - 设置 → 关于手机 → 连续点击"版本号"7 次
   - 设置 → 开发者选项 → 开启"USB 调试"

2. **连接电脑**
   ```bash
   flutter devices  # 查看是否识别
   ```

3. **直接运行**
   ```bash
   flutter run --release
   ```

### 方法 2：安装 APK 文件

1. 构建 APK (见上方)
2. 通过 USB/微信/QQ 发送 `app-release.apk` 到手机
3. 手机上点击安装

### 方法 3：Chrome 浏览器测试

```bash
flutter run -d chrome
```

**优点：** 无需 Android SDK，快速测试 UI

---

## 🐛 常见问题

### 1. "No Android SDK found"

**解决：** 安装 Android Studio 或设置 SDK 路径

```bash
# 如果已安装 SDK，手动指定路径
flutter config --android-sdk "C:\Users\你的用户名\AppData\Local\Android\Sdk"
```

### 2. "No devices found"

**解决：**
- 真机：开启 USB 调试，检查 USB 连接
- 模拟器：启动模拟器后再运行 `flutter devices`

### 3. 构建失败

**尝试：**
```bash
# 清理构建缓存
flutter clean

# 重新获取依赖
flutter pub get

# 再次构建
flutter build apk --release
```

---

## 🚀 快速测试流程

### 最简单的方式 (无需 Android SDK)

1. **用 Chrome 测试 UI**
   ```bash
   cd C:\Users\David\.openclaw\workspace\pet-economy-research\projects\aipet-app\mobile
   flutter run -d chrome
   ```

2. **后端服务**
   ```bash
   cd C:\Users\David\.openclaw\workspace\pet-economy-research\projects\aipet-app\backend
   npm run dev
   ```

3. **访问地址**
   - 后端：http://localhost:3000
   - 前端：http://localhost:xxxx (Chrome 自动打开)

---

## 📊 内测准备清单

### 给养宠物的朋友测试

**需要准备：**
- [ ] APK 安装包
- [ ] 测试账号 (手机号)
- [ ] 测试说明文档
- [ ] 反馈收集表

**测试流程：**
1. 安装 APK
2. 使用测试手机号登录
3. 创建宠物档案
4. 设置疫苗提醒
5. 填写反馈

---

## 📞 获取帮助

**开发者：** 哮天犬 🐕  
**文档位置：** `mobile/README.md`  
**项目位置：** `pet-economy-research/projects/aipet-app/`

---

*最后更新：2026-03-27 21:50*
