# Matrix 客户端启动 UI 预览 · 0.2.0

AxonUI 内的独立 Android 客户端启动界面，使用 Flutter 实现。新版围绕 Matrix 的启动流程组织为「启动、管理、动态、设置」四页，保留竖屏、玻璃卡片与底部悬浮导航。启动页只显示当前游戏与版本、接入状态和启动按钮。

参考项目的来源与适用范围见 [启动器参考项目分析](../../docs/launcher-reference-review.md)。

## 页面与交互

| 底部导航 | 显示内容 | 预览交互 |
| --- | --- | --- |
| 启动 | 当前游戏与版本、接入状态摘要、启动按钮 | 点击目标卡片进入管理；启动操作展示预览弹层并记录演示日志 |
| 管理 | 游戏列表、对应版本、接入状态与预览次数 | 选择游戏后切换到对应版本；重置演示状态，保留所选目标 |
| 动态 | 公告、更新、日志三个分栏 | 阅读公告详情、查看更新反馈、浏览和清空本次预览日志 |
| 设置 | 主题模式、点缀色、背景、玻璃质感与动效 | 即时调整当前预览外观 |

设置提供自动／浅色／深色、四种点缀色、晨雾／极光／暮光背景、关闭／标准／通透玻璃，以及减少动态效果。自定义背景入口仅展示说明弹层。

## UI 边界

- 游戏与版本均为固定演示条目，不代表设备已安装的应用，也不是版本兼容性声明。
- 接入状态从「未接入」切换为「预览完成」，只表示界面演示结束，不代表启动或接入成功。
- 游戏选择、外观、预览次数和日志由 `LauncherPreviewController` 保存在内存中，重新启动后恢复初始值。
- 启动与更新按钮只改变演示状态。没有游戏启动、模块注入、网络接入、在线更新检查或下载。
- 当前范围是独立 App 的启动界面，没有游戏内悬浮菜单或战斗、移动等功能模块界面。
- 本目录没有网络、文件读取／写入、原生业务通道或持久化存储调用，也没有使用 `FlAndroidStore`。界面无需远程图片或新增依赖。

## 运行与验证

使用与现有 CI 一致的 Flutter **3.47.7**。在仓库根目录执行：

```bash
flutter pub get
flutter analyze lib/launcher_ui test/launcher_ui_test.dart
flutter test test/launcher_ui_test.dart
flutter run -t lib/launcher_ui/main.dart
```

`flutter run` 需要已配置的设备与平台宿主。新检出目录尚无 `android/` 时，先按下方专用流程生成 Android 宿主。

现有组件展示入口仍是 `lib/main.dart`，组件 APK 工作流默认构建该入口。启动器使用独立的 `lib/launcher_ui/main.dart` 与以下专用打包流程。

### Android APK

[专用 APK 工作流](../../.github/workflows/build-launcher-apk.yml) 在启动器分支的相关代码推送时构建，也支持手动运行。流程执行静态分析、全部 Widget 测试和 APK 元数据／签名验证，并检查预览包不请求网络或存储权限。

- 应用名：**Matrix UI 预览**
- 独立包名：`com.axon.matrixlauncher.preview`
- 版本：`0.2.0`，构建号使用工作流运行序号
- 架构：`arm64-v8a`，Release 模式
- 签名：Flutter 模板调试密钥，仅用于预览安装；不是正式发布签名
- 产物：`Matrix-UI-Preview-0.2.0-arm64.apk`、SHA-256、构建信息及签名验证结果

在已有 Android SDK／NDK 与 Java 17 的环境中可执行：

```bash
flutter create --platforms=android --android-language kotlin --org com.axon --project-name axon_flclash_flutter --no-pub .
bash scripts/prepare_launcher_android.sh
flutter pub get
bash scripts/install_android_ndk.sh
flutter build apk --release --target lib/launcher_ui/main.dart --target-platform android-arm64 --build-name 0.2.0 --build-number 1
```

启动器准备脚本只配置生成的 Android 宿主，保留纯 `FlutterActivity`，不接入组件展示页的持久化通道。不同运行器的调试签名可能不同，后续预览包若提示签名冲突，需先卸载原预览版再安装。

### 已执行检查

- 启动器目录与专用测试的静态分析：无问题。
- [启动器专用测试](../../test/launcher_ui_test.dart)：**11 项通过**，覆盖游戏与版本联动、预览状态隔离、启动页按钮与底部导航位置、启动反馈与日志、状态重置、公告详情、更新预览、日志清空、外观修改、320px 宽度与 2× 字号、控制器所有权。
- 全仓库测试：**48 项通过**，包含上述 11 项。
- 与现有 CI 相同的 `flutter analyze --no-fatal-infos`：通过；保留原有组件目录的 86 条 info 级代码风格建议。
- 七张 Flutter Widget 渲染截图：启动页浅色／深色、管理页、动态页的三个分栏、设置页，见 [预览图集](../../docs/launcher-preview/README.md)。

## 视觉实现与限制

复用 `flTheme`、`FlGlassSurface`、`LiquidGlassScope`／`LiquidGlassHost`、原版 `NavigationDock`、`FlFadeThrough`、`FlPressScale` 及分段选择组件。启动页使用紧凑的目标卡片与状态区；其他页面承载选择、详情和外观设置。页面在宽屏上限制内容宽度，在窄屏或大字号下允许内容换行，并为底部导航留出滚动空间。

预览截图由 Linux Flutter 测试渲染器生成，尺寸为 390×844 逻辑像素、2× 输出。该渲染器不支持 shader ImageFilter，截图展示的是 AxonUI 现有玻璃组件的回退效果。Android／Impeller 上的实际折射、触感和帧率仍需真机验证。

沿用仓库 GPL-3.0 许可，既有组件中的第三方来源与版权声明保留。
