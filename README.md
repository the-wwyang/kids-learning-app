# 儿童学习应用 (Kids Learning App)

<div align="center">

![HarmonyOS](https://img.shields.io/badge/HarmonyOS-NEXT-brightgreen)
![License](https://img.shields.io/badge/license-MIT-blue)
![Version](https://img.shields.io/badge/version-1.0.0-orange)
![Stars](https://img.shields.io/github/stars/the-wwyang/kids-learning-app)

**一款面向儿童的 HarmonyOS 学习应用**

基于 HarmonyOS 的儿童教育平台,包含拼音、数学、英语等多个学习模块

[功能特性](#功能特性) • [快速开始](#快速开始) • [项目结构](#项目结构) • [开发指南](#开发指南) • [贡献指南](#贡献指南)

</div>

---

## 📱 应用预览

> 提示:请添加应用截图到 `docs/images/` 目录

<!--
![主页](docs/images/home.png)
![学习模块](docs/images/learning.png)
![游戏模块](docs/images/game.png)
-->

## ✨ 功能特性

### 📚 学习模块

- **📝 拼音学习** - 声母、韵母、声调学习,支持发音播放
- **🔢 数学练习** - 加减乘除运算,支持多种题型和难度
- **🔤 英语学习** - 单词学习、听力练习
- **📖 识字课程** - 常用汉字学习,笔顺演示
- **📚 古诗诵读** - 经典古诗学习和背诵
- **🎨 绘画创作** - 自由绘画,培养创造力

### 🎮 趣味游戏

- **🔍 找不同** - 锻炼观察力
- **🧩 拼图游戏** - 培养耐心和逻辑
- **🎯 数字连线** - 学习数字顺序
- **🃏 记忆翻牌** - 提升记忆力

### 🏆 成就系统

- ⭐ 星星奖励机制
- 🏅 徽章解锁系统
- 📊 学习进度追踪
- 🔥 连续学习天数

### 👨‍👩‍👧 家长中心

- 📈 学习报告查看
- ⏰ 学习提醒设置
- 🎨 主题皮肤切换
- 💬 帮助与反馈

## 🚀 快速开始

### 环境要求

- **DevEco Studio**: 5.0.5.315 或更高版本
- **HarmonyOS SDK**: API 12 或更高版本
- **Node.js**: 16.x 或更高版本

### 安装步骤

1. **克隆项目**
```bash
git clone https://github.com/the-wwyang/kids-learning-app.git
cd kids-learning-app
```

2. **打开项目**
- 使用 DevEco Studio 打开项目
- 等待依赖自动安装

3. **编译运行**
```bash
# 清理构建
hvigorw clean

# 编译 HAP
hvigorw assembleHap

# 或使用 DevEco Studio 的 Run 按钮直接运行
```

4. **安装到设备**
- 连接 HarmonyOS 设备或启动模拟器
- 点击 Run 按钮或使用 `hdc install` 命令

## 📁 项目结构

```
kids-learning-app/
├── entry/                          # 主模块
│   ├── src/
│   │   ├── main/
│   │   │   ├── ets/               # TypeScript 源码
│   │   │   │   ├── common/       # 公共工具类
│   │   │   │   │   ├── ColorConstants.ets      # 颜色常量
│   │   │   │   │   ├── ThemeManager.ets        # 主题管理
│   │   │   │   │   └── Routes.ets              # 路由配置
│   │   │   │   ├── components/   # 自定义组件
│   │   │   │   ├── pages/        # 页面
│   │   │   │   │   ├── MainPage.ets           # 主页
│   │   │   │   │   ├── PinyinPage.ets         # 拼音学习
│   │   │   │   │   ├── MathPage.ets           # 数学练习
│   │   │   │   │   ├── EnglishPage.ets        # 英语学习
│   │   │   │   │   └── ...
│   │   │   │   ├── services/     # 业务逻辑
│   │   │   │   ├── storage/      # 数据存储
│   │   │   │   └── utils/        # 工具函数
│   │   │   ├── resources/        # 资源文件
│   │   │   │   ├── base/
│   │   │   │   │   ├── media/   # 图片、图标
│   │   │   │   │   └── profile/  # 配置文件
│   │   │   └── module.json5      # 模块配置
│   │   └── ohosTest/              # 测试代码
│   ├── hvigorfile.ts              # 构建配置
│   └── oh-package.json5           # 依赖配置
├── docs/                          # 文档
│   ├── images/                    # 截图
│   ├── CHANGELOG.md              # 更新日志
│   └── API.md                    # API 文档
├── .gitignore                     # Git 忽略配置
├── LICENSE                        # 开源协议
├── README.md                      # 项目说明
└── README_CN.md                   # 中文说明
```

## 🛠️ 技术栈

- **开发语言**: ArkTS (TypeScript)
- **UI 框架**: ArkUI
- **状态管理**: @State, @Prop, AppStorage
- **数据存储**: Preferences
- **音频播放**: AVPlayer
- **网络请求**: HTTP

## 📖 开发指南

### 代码规范

本项目遵循以下编程原则:

- **KISS (Keep It Simple, Stupid)** - 保持代码简洁
- **YAGNI (You Aren't Gonna Need It)** - 只实现当前需要的功能
- **DRY (Don't Repeat Yourself)** - 避免重复代码
- **SOLID** - 面向对象设计原则

### 颜色规范

所有颜色使用 `ColorConstants.ets` 中定义的常量,确保符合 WCAG 2.0 无障碍标准:

```typescript
import { ColorConstants } from '../common/ColorConstants';

Text('示例文字')
  .fontColor(ColorConstants.TEXT_PRIMARY)  // 主要文字
  .fontSize(16)
```

### 滑动控件配置

所有 Scroll 和 Swiper 控件必须配置边界回弹动效:

```typescript
// Scroll 控件
Scroll() {
  // 内容
}
.scrollBar(BarState.Auto)
.edgeEffect(EdgeEffect.Spring)
.friction(0.6)

// Swiper 控件
Swiper() {
  // 内容
}
.effectMode(EdgeEffect.Spring)
```

## 🎨 无障碍支持

本应用严格遵循无障碍标准:

- ✅ 所有文字颜色符合 **WCAG 2.0 AA 级**对比度要求
- ✅ 所有滑动控件支持**边界回弹动效**
- ✅ 应用图标使用**分层设计**(前景+背景)

## 🤝 贡献指南

欢迎贡献代码!请遵循以下步骤:

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 提交 Pull Request

### 提交规范

使用 [Conventional Commits](https://www.conventionalcommits.org/) 规范:

```
feat: 添加新功能
fix: 修复 bug
docs: 文档更新
style: 代码格式调整
refactor: 重构代码
test: 添加测试
chore: 构建/工具链更新
```

## 📄 开源协议

本项目采用 [MIT License](LICENSE) 开源协议。

## 👥 贡献者

感谢所有为本项目做出贡献的开发者!

<!--
<a href="https://github.com/the-wwyang/kids-learning-app/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=the-wwyang/kids-learning-app" />
</a>
-->

## 📞 联系方式

- **问题反馈**: [Issues](https://github.com/the-wwyang/kids-learning-app/issues)
- **功能建议**: [Discussions](https://github.com/the-wwyang/kids-learning-app/discussions)

## ⭐ Star History

如果这个项目对你有帮助,请给个 Star 支持一下!

[![Star History Chart](https://api.star-history.com/svg?repos=the-wwyang/kids-learning-app&type=Date)](https://star-history.com/#the-wwyang/kids-learning-app&Date)

## 📝 更新日志

查看 [CHANGELOG.md](docs/CHANGELOG.md) 了解版本更新历史。

---

<div align="center">

**用 ❤️ 为孩子们打造**

Made with ❤️ for Kids

[⬆ 回到顶部](#儿童学习应用-kids-learning-app)

</div>
