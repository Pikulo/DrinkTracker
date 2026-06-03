<div align="center">

# 💧 喝水记录 (DrinkTracker)

**一款精美、智能的原生 iOS 饮水记录应用，帮助您养成健康的饮水习惯**

[![Swift](https://img.shields.io/badge/Swift-5.9-orange?logo=swift&logoColor=white)](https://swift.org)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-blue?logo=apple&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![iOS](https://img.shields.io/badge/iOS-16.0%2B-blue?logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-iPhone%20%7C%20iPad%20%7C%20Widget-lightgrey)](https://developer.apple.com/)

[功能特性](#-功能特性) · [技术架构](#-技术架构) · [项目结构](#-项目结构) · [快速开始](#-快速开始) · [截图](#-截图) · [路线图](#-路线图) · [贡献指南](#-贡献指南)

</div>

---

## 📖 简介

DrinkTracker 是一款使用 **SwiftUI + SwiftData** 构建的原生 iOS 饮水记录应用。它不仅仅是一个简单的记录工具，更是一个完整的饮水健康管理平台，集成了智能提醒、数据可视化、成就激励、Apple Health 同步等功能。

### 为什么选择 DrinkTracker？

- 🎯 **极简记录** — 一键记录，3秒撤销，零学习成本
- 📊 **深度统计** — 趋势图、日历视图、时段分析，全面掌握饮水习惯
- 🏆 **成就激励** — 勋章系统 + 连续打卡，让喝水变得有趣
- 🔔 **智能提醒** — 基于历史数据分析，在您最需要的时候提醒
- 🏥 **健康集成** — 无缝对接 Apple Health，数据互通
- 🔒 **隐私优先** — 所有数据存储在设备本地，绝不上传服务器

---

## ✨ 功能特性

### 🏠 首页 — 饮水记录

| 功能 | 描述 |
|------|------|
| ⚡ 一键记录 | 主屏幕焦点按钮，点击即记录默认容量 |
| 🎯 进度环 | 精美圆环进度条 + 水波动画，直观显示今日进度 |
| 🧃 饮品分类 | 9种预置饮品（白水、茶水、咖啡、牛奶、果汁、碳酸饮料、奶茶、功能饮料、其他） |
| 🏔️ 饮水金字塔 | 6级健康等级颜色标识，引导健康饮品选择 |
| ⏱️ 快捷容量 | 100ml-500ml 预设大按钮，支持记住最常用3个容量 |
| 🥤 自定义水杯 | 录入个人水杯（办公杯500ml、家用杯300ml等），点击即记录 |
| ✏️ 自定义输入 | 50ml-2000ml 范围输入，支持小数点 |
| ↩️ 3秒撤销 | 记录后3秒内可撤回，误触无忧 |
| 🌊 水波动画 | 进度环内嵌水波荡漾 + 气泡上升微动画 |

### 📊 统计 — 数据可视化

| 功能 | 描述 |
|------|------|
| 📈 趋势图表 | 近7天/30天饮水量柱状图（Swift Charts），带目标线 |
| 🥧 饮品分布 | 环形饼图展示各饮品占比 |
| 📅 日历视图 | 按月展示每天完成情况：🟢达标 🟡50%+ 🔴不足 |
| ⏰ 时段分析 | 6:00-23:00 每小时饮水量柱状图 |
| 📋 周报/月报 | 详细报告生成，含规律分析 + 健康建议，支持分享 |
| 🏆 成就系统 | 6种勋章（一周达人、补水王者、百杯勇士、千杯不醉等） |
| 🔥 连续打卡 | 实时显示连续达标天数 |

### 🔔 提醒 — 饮水提醒

| 功能 | 描述 |
|------|------|
| ⏱️ 间隔模式 | 每隔 1/2/3/4 小时提醒一次 |
| 🕐 自定义时间点 | 用户设定多个精确提醒时间 |
| 🌙 免打扰 | 夜间免打扰时段（默认 22:00-7:00） |
| 📆 工作日/周末 | 支持分别设置差异化提醒 |
| 💬 自定义消息 | 提醒文字可自定义，预设4种快捷文案 |
| 🧠 智能提醒 | 分析历史数据，在低饮水时段额外提醒 |

### 👤 个人中心 — 设置

| 功能 | 描述 |
|------|------|
| 🎯 智能目标 | 根据体重自动计算（体重×30ml），支持手动调整（500-5000ml） |
| 🏃 场景调整 | 运动日 +500ml、炎热天气 +300ml |
| ❤️ Apple Health | 读取体重/性别/运动数据，写入饮水量/咖啡因 |
| ☁️ iCloud 同步 | 多设备数据同步（iPhone ↔ iPad） |
| 📤 数据导出 | CSV 格式导出饮水记录 |
| 💾 备份恢复 | iCloud 备份与恢复 |
| 🗑️ 数据清除 | 一键清除所有数据 |
| 📜 隐私政策 | 完整的隐私保护说明 |

### 📱 小组件 (Widget)

| 类型 | 描述 |
|------|------|
| 小尺寸 | 显示今日进度百分比圆环 |
| 中尺寸 | 进度条 + 饮水量 + 快捷记录按钮 |
| 锁屏圆形 | Gauge 进度指示器 |
| 锁屏矩形 | 饮水量 + 进度条 + 百分比 |

### 🎉 动画与特效

- 🌊 **水波荡漾** — 进度环内的水波流动效果
- 🫧 **气泡上升** — 水中气泡随机浮动
- 🎊 **目标庆祝** — 达成目标时撒花庆祝动画
- 💧 **记录反馈** — 水滴弹跳微动画
- 🌊 **涟漪效果** — 按钮点击涟漪扩散
- 🏆 **成就解锁** — 勋章弹出 + 星光特效

---

## 🛠 技术架构

### 核心技术栈

| 技术 | 版本 | 用途 |
|------|------|------|
| **Swift** | 5.9 | 主要编程语言 |
| **SwiftUI** | iOS 16+ | 声明式 UI 框架 |
| **SwiftData** | iOS 17+ | 数据持久化（替代 CoreData） |
| **Swift Charts** | iOS 16+ | 数据可视化图表 |
| **HealthKit** | — | Apple Health 数据读写 |
| **WidgetKit** | iOS 16+ | 主屏幕/锁屏小组件 |
| **UserNotifications** | — | 本地通知管理 |

### 架构模式

```
┌─────────────────────────────────────────────┐
│                   Views                      │
│  (SwiftUI Views + ViewModels)               │
├─────────────────────────────────────────────┤
│                 Helpers                      │
│  (DataHelper - 数据计算逻辑)                 │
├─────────────────────────────────────────────┤
│                Services                      │
│  (HealthKit / Notifications / iCloud)        │
├─────────────────────────────────────────────┤
│                 Models                       │
│  (SwiftData @Model 数据模型)                 │
├─────────────────────────────────────────────┤
│               Storage                        │
│  (SwiftData Container / UserDefaults)        │
└─────────────────────────────────────────────┘
```

### 设计原则

- **声明式 UI** — 全面使用 SwiftUI，代码即界面
- **响应式数据** — SwiftData @Query 自动更新 UI
- **模块化设计** — Views/Models/Services/Helpers 清晰分层
- **单例服务** — HealthKitManager、NotificationManager 统一管理
- **本地优先** — 所有数据设备本地存储，可选云同步

---

## 📁 项目结构

```
Drinking/
├── 📄 DrinkingApp.swift                 # App 入口 + AppState
├── 📄 ContentView.swift                 # TabView 主界面 + UndoToast
│
├── 📂 Models/
│   ├── 📄 DrinkType.swift               # 饮品类型枚举 + 健康等级 + 子类型
│   └── 📄 DataModels.swift              # SwiftData 模型（5个 @Model）
│       ├── DrinkRecord                  #   饮水记录
│       ├── UserProfile                  #   用户档案
│       ├── CustomCup                    #   自定义水杯
│       ├── Achievement                  #   成就
│       └── DailyGoal                    #   每日目标
│
├── 📂 Views/
│   ├── 📂 Home/
│   │   ├── 📄 HomeView.swift            # 首页主视图
│   │   ├── 📄 WaterWaveView.swift       # 水波动画组件
│   │   ├── 📄 DrinkTypeSelectorView.swift # 饮品选择器 Sheet
│   │   └── 📄 CustomInputView.swift     # 自定义输入 + 添加水杯
│   │
│   ├── 📂 Statistics/
│   │   ├── 📄 StatisticsView.swift      # 统计主视图（图表+日历）
│   │   └── 📄 ReportView.swift          # 周报/月报视图
│   │
│   ├── 📂 Reminders/
│   │   └── 📄 ReminderSettingsView.swift # 提醒设置视图
│   │
│   ├── 📂 Profile/
│   │   └── 📄 ProfileView.swift         # 个人中心 + 设置 + 隐私政策
│   │
│   └── 📂 Components/
│       └── 📄 CelebrationView.swift      # 庆祝/成就动画组件
│
├── 📂 Helpers/
│   └── 📄 DataHelper.swift              # 数据计算工具类
│
├── 📂 Services/
│   ├── 📄 HealthKitManager.swift        # HealthKit 集成服务
│   └── 📄 NotificationManager.swift     # 通知管理服务
│
└── 📂 Assets.xcassets/                  # 资源文件
    ├── AppIcon.appiconset/
    └── AccentColor.colorset/

DrinkingWidget/
└── 📄 DrinkingWidget.swift              # WidgetKit 小组件
    ├── DrinkingSmallWidget              #   小尺寸
    ├── DrinkingMediumWidget             #   中尺寸
    ├── DrinkingLockScreenWidget         #   锁屏圆形
    └── DrinkingLockScreenRectangularWidget # 锁屏矩形

Drinking.xcodeproj/                      # Xcode 项目配置
README.md                                # 本文件
```

---

## 🚀 快速开始

### 环境要求

| 要求 | 版本 |
|------|------|
| macOS | 13.0+ (Ventura) |
| Xcode | 15.0+ |
| iOS Deployment Target | 16.0+ |
| Swift | 5.9+ |

### 安装步骤

1. **克隆仓库**

```bash
git clone https://github.com/yourusername/DrinkTracker.git
cd DrinkTracker
```

2. **打开项目**

```bash
open Drinking.xcodeproj
```

或者在 Xcode 中选择 `File > Open` 打开 `Drinking.xcodeproj`

3. **配置签名**

在 Xcode 中选择项目 `Drinking` → `Signing & Capabilities`：
- 选择你的 Team（个人开发者账号即可）
- Bundle Identifier 可保持默认或修改

4. **选择目标设备**

- 模拟器：选择任意 iPhone 模拟器（HealthKit 功能不可用）
- 真机：选择已连接的 iPhone（完整功能体验）

5. **运行项目**

按 `⌘ + R` 或点击 ▶️ 按钮编译运行

### 添加小组件目标（可选）

如果 Xcode 未自动识别 Widget Extension：
1. `File > New > Target`
2. 选择 `Widget Extension`
3. Product Name 输入 `DrinkingWidget`
4. 选择 `Activate` 添加到项目

---

## 📸 截图

<div align="center">

> 📌 请在真机或模拟器上运行后截图，替换以下占位图

| 首页 | 统计 | 提醒 | 个人中心 |
|:----:|:----:|:----:|:-------:|
| ![Home](screenshots/home.png) | ![Stats](screenshots/stats.png) | ![Reminders](screenshots/reminders.png) | ![Profile](screenshots/profile.png) |

| 饮品选择 | 日历视图 | 成就系统 | 庆祝动画 |
|:-------:|:-------:|:-------:|:-------:|
| ![DrinkSelect](screenshots/drink_select.png) | ![Calendar](screenshots/calendar.png) | ![Achievements](screenshots/achievements.png) | ![Celebration](screenshots/celebration.png) |

</div>

---

## 🗺️ 路线图

### ✅ v1.0 (当前版本)

- [x] 饮水记录（9种饮品 + 健康等级）
- [x] 一键记录 + 3秒撤销
- [x] 自定义水杯管理
- [x] 数据统计（趋势图、饼图、日历、时段分布）
- [x] 周报/月报生成与分享
- [x] 成就勋章系统
- [x] 智能饮水提醒
- [x] Apple Health 集成
- [x] 主屏幕小组件
- [x] 锁屏小组件
- [x] 水波动画 + 庆祝特效

### 🔜 v1.1 (计划中)

- [ ] Apple Watch 端快速记录
- [ ] Siri 快捷指令集成
- [ ] 体重记录与关联分析
- [ ] 运动后自动补水提醒（基于 HealthKit 运动数据）
- [ ] 水滴宠物/植物养成系统
- [ ] 深色模式优化
- [ ] 多语言支持（English / 日本語）

### 🔮 v2.0 (远期规划)

- [ ] 多人/家庭模式
- [ ] 饮水拍照记录
- [ ] 社区打卡分享
- [ ] 多成分饮品（蜂蜜柠檬水等）
- [ ] PDF 格式导出报告
- [ ] iPad 专属布局优化
- [ ] macOS Catalyst 支持

---

## 🏗️ 开发指南

### 添加新的饮品类型

1. 在 `Drinking/Models/DrinkType.swift` 的 `DrinkType` 枚举中添加新 case：

```swift
case herbalTea = "花草茶"
```

2. 为新类型补充 icon、healthLevel、color 属性

3. 如需子类型，参照 `TeaSubtype` 创建新枚举

### 添加新的成就

1. 在 `AchievementType` 枚举中添加新 case：

```swift
case nightOwl = "夜猫子"
```

2. 补充 icon、color、description、requirement 属性

3. 在成就检查逻辑中添加解锁条件

### 自定义健康等级

修改 `HealthLevel` 枚举中的等级颜色和标签：

```swift
var color: Color {
    switch self {
    case .level1: return .green
    // ...
    }
}
```

---

## 🤝 贡献指南

欢迎贡献代码、报告问题或提出建议！

### 如何贡献

1. **Fork** 本仓库
2. 创建你的特性分支：`git checkout -b feature/amazing-feature`
3. 提交你的更改：`git commit -m 'Add amazing feature'`
4. 推送到分支：`git push origin feature/amazing-feature`
5. 打开一个 **Pull Request**

### 开发规范

- 遵循 Swift API Design Guidelines
- 使用 SwiftUI 声明式语法，避免 UIKit 混用
- 新功能请添加对应的 `#Preview` 宏
- 保持代码注释清晰（中文注释即可）
- 提交信息使用中文或英文均可，需清晰描述改动

### 报告问题

使用 [Issues](https://github.com/yourusername/DrinkTracker/issues) 报告 Bug 或提出功能建议，请包含：

- 设备型号和 iOS 版本
- Xcode 版本
- 问题复现步骤
- 预期行为 vs 实际行为
- 截图或录屏（如适用）

---

## 📋 FAQ

<details>
<summary><b>Q: 为什么使用 SwiftData 而不是 CoreData？</b></summary>

SwiftData 是 Apple 在 WWDC23 推出的新一代数据持久化框架，与 SwiftUI 深度集成，语法更简洁，是 CoreData 的现代化替代。本项目最低支持 iOS 16，但 SwiftData 需要 iOS 17+。如需在 iOS 16 上运行，可将 SwiftData 替换为 CoreData 或使用条件编译。
</details>

<details>
<summary><b>Q: HealthKit 在模拟器上不可用怎么办？</b></summary>

HealthKit 需要在真机上测试。模拟器上 App 会正常运行，只是 Health 相关功能（读取体重、写入饮水量等）不可用。
</details>

<details>
<summary><b>Q: 如何修改默认饮水目标？</b></summary>

进入「个人中心」→ 点击顶部个人信息区域 → 修改「每日饮水目标」。也可以开启「自定义目标」关闭自动推荐。
</details>

<details>
<summary><b>Q: 数据存储在哪里？会丢失吗？</b></summary>

所有数据使用 SwiftData 存储在设备本地的 SQLite 数据库中。卸载 App 会清除数据。建议开启 iCloud 同步功能，这样可以在多设备间同步数据并提供备份。
</details>

<details>
<summary><b>Q: 如何添加 App 图标？</b></summary>

在 Xcode 中打开 `Assets.xcassets/AppIcon.appiconset`，拖入 1024×1024 的 PNG 图片即可。Xcode 会自动生成各尺寸图标。
</details>

---

## 📄 License

本项目基于 [MIT License](LICENSE) 开源。

```
MIT License

Copyright (c) 2024 DrinkTracker

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 🙏 致谢

- [Apple Developer Documentation](https://developer.apple.com/documentation/) — 官方技术文档
- [SwiftUI by Example](https://www.hackingwithswift.com/quick-start/swiftui) — SwiftUI 学习资源
- [SF Symbols](https://developer.apple.com/sf-symbols/) — Apple 官方图标库
- 所有为本项目提供建议和反馈的朋友 ❤️

---

<div align="center">

**如果觉得这个项目有帮助，请给一个 ⭐ Star 支持一下！**

Made with ❤️ and SwiftUI

</div>