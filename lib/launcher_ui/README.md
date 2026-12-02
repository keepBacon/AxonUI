# Matrix 启动器 UI 预览

AxonUI 内的独立 Flutter 启动器界面。按已确认的竖屏布局实现：顶部信息、中间卡片、底部悬浮导航，沿用现有 AxonUI 玻璃与导航组件。

## 页面与交互

| 底部导航 | 显示内容 | 预览交互 |
| --- | --- | --- |
| 首页 | 当前游戏版本、账号头像、方块景观、启动按钮、快捷入口、公告与更新 | 启动反馈弹层、页面跳转、公告详情 |
| 版本 | 当前选择、版本列表、正式版与预览版筛选、导入入口 | 选择版本同步到首页；模拟导入加入一个示例条目 |
| 资源 | 材质与资源包、已选资源数量、世界存档 | 资源开关、存档详情、导入入口演示 |
| 服务器 | 搜索、推荐卡片、收藏、服务器详情 | 本地搜索与收藏；连接按钮显示演示反馈 |
| 我的 | 账号列表、主题模式、点缀色、背景、玻璃质感与动效 | 示例账号切换与昵称添加；即时调整界面外观 |

外观提供自动／浅色／深色、四种点缀色、晨雾／极光／暮光背景、关闭／标准／通透玻璃，以及减少动态效果。自定义背景入口仅展示弹层。

## UI 边界

- 所有账号、版本号、文件容量、服务器地址和人数均为演示数据，不代表当前设备或服务状态，也不是版本兼容性声明。
- 状态由 `LauncherPreviewController` 保存在内存中，重新启动预览后恢复初始值。资源选择、收藏和示例导入不会修改实际游戏配置。
- 启动、导入、登录、下载和服务器连接均未接入。示例账号只接受昵称，不采集凭据。
- 本目录没有网络、文件读取／写入、原生业务通道或持久化存储调用，也没有使用 `FlAndroidStore`。
- 插画由 Flutter `CustomPainter` 绘制，无远程图片或新增依赖。

## 运行与验证

使用与现有 CI 一致的 Flutter **3.47.7**。在仓库根目录执行：

```bash
flutter pub get
flutter analyze lib/launcher_ui test/launcher_ui_test.dart
flutter test test/launcher_ui_test.dart
flutter run -t lib/launcher_ui/main.dart
```

`flutter run` 需要已配置的设备与平台宿主。仓库通过现有 `.github/workflows/build-apk.yml` 生成 Android 宿主；新检出目录尚无 `android/` 时，先按该工作流的 scaffold 步骤准备环境。

现有组件展示入口仍是 `lib/main.dart`，组件 APK 工作流默认构建该入口。启动器使用独立的 `lib/launcher_ui/main.dart` 与以下专用打包流程。

### Android APK

`.github/workflows/build-launcher-apk.yml` 在启动器分支的相关代码推送时构建，也支持手动运行。流程执行静态分析、全部 Widget 测试和 APK 元数据／签名验证。

- 应用名：**Matrix UI 预览**
- 独立包名：`com.axon.matrixlauncher.preview`
- 版本：`0.1.0`，构建号使用工作流运行序号
- 架构：`arm64-v8a`，Release 模式
- 签名：Flutter 模板调试密钥，仅用于预览安装；不是正式发布签名
- 产物：`Matrix-UI-Preview-0.1.0-arm64.apk`、SHA-256、构建信息及签名验证结果

在已有 Android SDK／NDK 与 Java 17 的环境中可执行：

```bash
flutter create --platforms=android --android-language kotlin --org com.axon --project-name axon_flclash_flutter --no-pub .
bash scripts/prepare_launcher_android.sh
flutter pub get
bash scripts/install_android_ndk.sh
flutter build apk --release --target lib/launcher_ui/main.dart --target-platform android-arm64 --build-name 0.1.0 --build-number 1
```

启动器准备脚本只配置生成的 Android 宿主，保留纯 `FlutterActivity`，不接入组件展示页的持久化通道。不同运行器的调试签名可能不同，后续预览包若提示签名冲突，需先卸载原预览版再安装。

### 已执行检查

- 启动器目录与专用测试的静态分析：无问题。
- 启动器专用测试：**9 项通过**，覆盖状态隔离、启动反馈、版本同步与示例导入、资源选择、服务器搜索与收藏、账号验证与切换、外观修改、320px 宽度与 2× 字号、控制器所有权。
- 全仓库测试：**46 项通过**。
- 与现有 CI 相同的 `flutter analyze --no-fatal-infos`：通过；保留原有组件目录的 86 条 info 级代码风格建议。
- 七张真实 Flutter Widget 渲染截图：见 [预览图集](../../docs/launcher-preview/README.md)。

## 视觉实现与限制

复用 `flTheme`、`FlGlassSurface`、`LiquidGlassScope`／`LiquidGlassHost`、原版 `NavigationDock`、`FlFadeThrough`、`FlPressScale` 及分段选择组件。页面在宽屏上限制内容宽度，在窄屏或大字号下允许卡片与选项换行，并为底部导航留出滚动空间。

预览截图由 Linux Flutter 测试渲染器生成，尺寸为 390×844 逻辑像素、2× 输出。该渲染器不支持 shader ImageFilter，截图展示的是 AxonUI 现有玻璃组件的回退效果。Android／Impeller 上的实际折射、触感和帧率仍需真机验证。

## 文件组织

| 文件 | 职责 |
| --- | --- |
| `main.dart` | 独立启动入口 |
| `preview_app.dart` | 主题、玻璃作用域、页面切换、底部导航 |
| `models.dart` | 固定演示数据与内存状态 |
| `components.dart` | 页头、卡片、标记、头像与弹层 |
| `backdrop.dart` | 三套内置背景 |
| `home_versions.dart` | 首页、公告、版本选择与导入演示 |
| `resources_servers.dart` | 资源、存档与服务器界面 |
| `profile_appearance.dart` | 示例账号与外观设置 |

沿用仓库 GPL-3.0 许可，既有组件中的第三方来源与版权声明保留。
