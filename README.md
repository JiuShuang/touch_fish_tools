# 上班摸鱼划水工具箱 (Touch Fish Tools)

## 项目简介
本项目是一个基于 Flutter 的桌面端摸鱼工具箱。目前核心功能为一个极致隐蔽的、支持背景全透明的小说阅读器。

## 目录结构 (Clean Architecture)
```text
lib/
├── core/               # 核心功能（设置、主题、存储等）
├── features/           # 业务功能模块
│   └── novel/          # 小说功能模块
│       ├── data/       # 数据层（Models, Repositories 实现）
│       ├── domain/     # 领域层（Entities, Repository 接口, UseCases）
│       └── presentation/# 表现层（UI, Managers/Providers）
├── injection_container.dart # 依赖注入
└── main.dart           # 入口
```

## 功能特性
- **全透明背景**: 支持从 0% 到 100% 的透明度调节，文字可直接悬浮于桌面。
- **小说导入**: 支持本地 TXT 文件导入。
- **进度保存**: 自动记录每本书的阅读位置及最后打开时间。
- **自定义配置**: 可调节底色、字号、深浅色模式。

## 平台支持
- **macOS**: 已适配透明窗口。
- **Windows**: 使用 `window_manager` 实现透明化。

## 开发与运行
1. 安装依赖: `flutter pub get`
2. 运行: `flutter run`

## 常见问题
- **窗口透明度 0% 时显示黑色?**
  - 在 macOS 上，已通过 native 修改 `FlutterViewController` 背景色为 `.clear` 修复。
  - 在 Windows 上，请确保显卡驱动正常且系统版本支持（Win10+）。
