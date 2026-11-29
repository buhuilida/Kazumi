# hud.4 与原版 HUD 对比

这些 PNG 和 GIF 由真实 Flutter 组件渲染生成，不是 HTML 仿制，也不是完整应用实机截图。背景为演示工具自绘场景，不含番剧视频或用户数据。

- 原版：Predidit/Kazumi `66caffa212ef152f6420c869bca9aaefc17c3b3c`。
- 修改版：buhuilida/Kazumi `f4fdfe979938c2ebc62e66ba523bd41f73b7a1b3`，`v2.4.7-hud.4`。
- 应用代码在此预览分支中保持不变；仅加入演示工具和文档资产，不作为应用 PR 内容。
- 两列使用相同的深紫色种子主题、MiSans 字体、示意背景与输入值。实际设备的动态主题、字体缩放及视频背景可能不同。
- GIF 为 90 帧、10 fps、9 秒循环，由测试驱动显示、数值变化和隐藏；不运行播放器手势，演示调度不是播放器实际停留时长。

## 图片

- [深色主题前后对比](HUD-hud4-comparison-dark.png)
- [浅色主题前后对比](HUD-hud4-comparison-light.png)
- [原版与修改版组件动画演示](HUD-hud4-demo.gif)

## 复现来源

渲染工具：[test/hud_issue_preview_test.dart](../../test/hud_issue_preview_test.dart)。

工作流：[hud-preview.yaml](../../.github/workflows/hud-preview.yaml)。该工作流单独检出原版组件作为对照，使用当前分支未修改的 hud.4 组件生成图片。

本次生成记录：https://github.com/buhuilida/Kazumi/actions/runs/46291486829

应用检查和构建记录：https://github.com/buhuilida/Kazumi/actions/runs/46287449437

本项目、演示工具及修改继续遵循仓库 GPL-3.0 许可证。
