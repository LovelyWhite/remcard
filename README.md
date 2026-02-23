# rem_card

![项目 Logo](backend/public/logo.png)

这是一个基于 OCR 识别的 Flutter 记牌器。

核心能力：
- 屏幕捕获与牌面识别：结合 screen_capture_plugin 与自研识别插件 flutter_image_card_info
- 悬浮窗展示：使用 flutter_overlay_window 以小组件形式覆盖在游戏界面
- 出牌记录与统计：跟踪“上/下/对家”出牌，动态更新剩余牌数
- 数据持久化与导出：记录识别结果与异常日志，便于排查和反馈
- 第三方集成：接入 fluwx、tobias 等能力以支持登录/支付等扩展场景

## 预览

下方为应用相关图片，均来自 backend/public：

![预览 1](backend/public/img1.jpg)

![预览 2](backend/public/img2.jpg)

![预览 3](backend/public/img3.jpg)

## 路径说明

- 图片资源路径：`backend/public/`
- 本 README 使用相对路径引用，适用于 GitHub/GitLab 等托管平台直接预览。

## 快速开始（Flutter）

1. 安装 Flutter SDK 与必要依赖  
2. 获取依赖并运行：

```bash
flutter pub get
flutter run
```
