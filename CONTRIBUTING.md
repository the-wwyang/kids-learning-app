# 贡献指南 (Contributing Guide)

首先,感谢你愿意为本项目做出贡献!💙

本指南将帮助你了解如何参与项目开发。

---

## 📋 目录

- [行为准则](#行为准则)
- [如何贡献](#如何贡献)
- [开发流程](#开发流程)
- [代码规范](#代码规范)
- [提交规范](#提交规范)
- [问题反馈](#问题反馈)

---

## 🤝 行为准则

### 我们的承诺

为了营造开放和包容的环境,我们承诺:

- ✅ 使用友好和包容的语言
- ✅ 尊重不同的观点和经验
- ✅ 优雅地接受建设性批评
- ✅ 关注对社区最有利的事情
- ✅ 对其他社区成员表示同理心

### 不可接受的行为

- ❌ 使用性别化语言或图像,以及性关注或性挑逗
- ❌ 恶意评论、侮辱/贬损性评论,以及人身或政治攻击
- ❌ 公开或私下骚扰
- ❌ 未经明确许可,发布他人的私人信息
- ❌ 其他在专业环境中可能被认为不适当的行为

---

## 💡 如何贡献

### 贡献方式

你可以通过以下方式为项目做出贡献:

1. **报告 Bug** - 发现问题?告诉我们!
2. **建议功能** - 有好想法?分享出来!
3. **改进文档** - 发现文档不清楚?帮我们改进!
4. **贡献代码** - 修复 Bug 或实现新功能
5. **审查代码** - 帮助审查其他人的 PR

### 首次贡献?

不知道从哪里开始?可以从这些开始:

- 标记为 `good first issue` 的问题
- 标记为 `help wanted` 的问题
- 改进文档和注释
- 添加测试用例

---

## 🔄 开发流程

### 1. Fork 项目

点击页面右上角的 "Fork" 按钮,将项目 Fork 到你的账号下。

### 2. 克隆仓库

```bash
git clone https://github.com/the-wwyang/kids-learning-app.git
cd kids-learning-app
```

### 3. 创建分支

```bash
# 基于 main 分支创建特性分支
git checkout -b feature/your-feature-name

# 或修复分支
git checkout -b fix/bug-description
```

### 4. 进行修改

- 遵循[代码规范](#代码规范)
- 编写清晰的代码注释
- 添加必要的测试用例

### 5. 提交更改

```bash
git add .
git commit -m "feat: 添加新功能描述"
```

遵循[提交规范](#提交规范)。

### 6. 推送分支

```bash
git push origin feature/your-feature-name
```

### 7. 提交 Pull Request

- 前往你 Fork 的仓库页面
- 点击 "New Pull Request"
- 填写 PR 描述,说明修改内容
- 等待审查

---

## 📝 代码规范

### 编程原则

遵循以下原则编写代码:

- **KISS** - 保持简单(Keep It Simple, Stupid)
- **YAGNI** - 只实现需要的功能(You Aren't Gonna Need It)
- **DRY** - 避免重复(Don't Repeat Yourself)
- **SOLID** - 面向对象设计原则

### 命名规范

```typescript
// 类名: PascalCase
class ThemeManager { }

// 方法/变量: camelCase
const userName = 'test';
function getUserInfo() { }

// 常量: UPPER_SNAKE_CASE
const MAX_COUNT = 100;

// 私有成员: _camelCase
private _privateField: string;
```

### 颜色使用

**必须**使用 `ColorConstants` 中定义的颜色常量:

```typescript
// ✅ 正确
import { ColorConstants } from '../common/ColorConstants';
Text('文字').fontColor(ColorConstants.TEXT_PRIMARY)

// ❌ 错误
Text('文字').fontColor('#999999')
```

### 滑动控件配置

所有 Scroll/Swiper 控件**必须**配置回弹动效:

```typescript
// Scroll 控件
Scroll() {
  // 内容
}
.scrollBar(BarState.Auto)
.scrollBarColor('#999999')
.scrollBarWidth(4)
.edgeEffect(EdgeEffect.Spring)  // ✨ 必须
.friction(0.6)

// Swiper 控件
Swiper() {
  // 内容
}
.effectMode(EdgeEffect.Spring)  // ✨ 必须
```

### 代码格式

- 缩进: 2 空格
- 行宽: 最大 100 字符
- 分号: 必须使用
- 引号: 单引号

---

## 📋 提交规范

### Commit Message 格式

使用 [Conventional Commits](https://www.conventionalcommits.org/) 规范:

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Type 类型

| 类型 | 说明 | 示例 |
|------|------|------|
| `feat` | 新功能 | `feat: 添加英语学习模块` |
| `fix` | Bug 修复 | `fix: 修复拼音发音错误` |
| `docs` | 文档更新 | `docs: 更新 README` |
| `style` | 代码格式(不影响功能) | `style: 格式化代码` |
| `refactor` | 重构(不是 feat 也不是 fix) | `refactor: 重构主题管理` |
| `perf` | 性能优化 | `perf: 优化图片加载` |
| `test` | 添加测试 | `test: 添加单元测试` |
| `chore` | 构建/工具链更新 | `chore: 更新依赖` |

### 示例

```bash
# 新功能
git commit -m "feat: 添加家长控制功能"

# Bug 修复
git commit -m "fix: 修复滑动卡顿问题"

# 文档更新
git commit -m "docs: 完善 API 文档"

# 多行 commit
git commit -m "feat: 添加主题切换功能

- 添加 5 种主题配色
- 支持主题持久化
- 优化主题切换动画

Closes #123"
```

---

## 🐛 问题反馈

### 报告 Bug

使用 [Issue](../../issues/new) 报告 Bug,请包含:

1. **Bug 描述** - 清晰简洁的描述
2. **复现步骤** - 如何触发这个 Bug
3. **预期行为** - 应该发生什么
4. **实际行为** - 实际发生了什么
5. **环境信息** - DevEco Studio 版本、HarmonyOS 版本等
6. **截图/日志** - 如果可能,提供截图或错误日志

### 功能建议

使用 [Discussions](../../discussions) 提出功能建议,请包含:

1. **功能描述** - 你想要什么功能
2. **使用场景** - 为什么需要这个功能
3. **实现建议** - (可选)如何实现这个功能

---

## 🔍 代码审查

提交 PR 后,维护者会进行代码审查。审查关注点:

- ✅ 代码功能是否正确
- ✅ 是否遵循代码规范
- ✅ 是否有充分的测试
- ✅ 是否有清晰的注释
- ✅ 是否影响现有功能

请耐心等待审查,并根据反馈进行修改。

---

## 📞 联系方式

- **问题讨论**: [Discussions](../../discussions)
- **Bug 报告**: [Issues](../../issues)
- **邮箱**: your-email@example.com (可选)

---

## 🙏 感谢

感谢所有为本项目做出贡献的开发者!

你的每一次贡献,无论大小,都让这个项目变得更好!

---

**Happy Coding!** 💙
