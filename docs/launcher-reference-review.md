# Matrix 启动器界面参考调研

核验日期：2026-12-03。本文记录本次实际读取的第一方说明、构建配置、Android 界面代码与 XML 布局，供 AxonUI 中的 Matrix UI 预览使用。链接指向核验时的公开分支，后续内容可能变化。

## 1. 调研结论与适用范围

同类客户端的独立 Android 启动界面存在多种实现。可以直接从源码确认的参考包括：ProtoHax 历史 Android 版和 Selaura Android Launcher 使用 Kotlin、Jetpack Compose 与 Material 3；Xelo 的所查首页使用 Java Fragment 与 XML；LeviLauncher-Android 同时包含 Java、Kotlin Activity，其所查界面采用 XML 与 Android View 体系。各自的具体证据见下文。

Ware 与 Minecraft VHax 的公开检索没有形成可验证的启动器源码证据链，因此本记录不为它们指定 Flutter、Compose、Java/XML、ImGui 或其他实现技术。“本次没有找到源码”也不等于已经证明项目闭源。

本次研究服务于一个独立、竖屏、只做 UI 的客户端启动界面：首页呈现当前目标版本、状态和启动操作，其他信息放入管理、动态、设置页。研究没有下载或运行第三方 APK，也没有据未经检查的截图推断视觉细节或技术栈。

## 2. 必须区分的四个对象

| 对象 | 本次研究关注的证据 | 能支持的结论 |
| --- | --- | --- |
| 独立 App UI | Activity、Fragment、Compose 页面、XML 布局、UI 依赖 | Android 启动器页面使用什么界面技术，以及代码组织哪些内容 |
| Native 运行层 | 工程中的原生构建声明及独立运行模块 | 工程包含原生部分；不能由此断言全部 App UI 都由 C++ 绘制 |
| 游戏内悬浮菜单 | 与启动界面分开的菜单或渲染模块 | 其实现需要独立核验，不能自动套用到外部启动器 |
| 网站或发布页面 | HTML 页面、官网、仓库介绍、作者频道 | 发布信息、作者声明或站点内容；网站源码不能充当 Android 客户端源码 |

Selaura 是有直接证据的分层例子：其 [Android Launcher 构建文件][selaura-gradle]启用 Compose，而另一份 [Selaura Client 仓库说明][selaura-client]列出 ImGui 等项目。这个组合支持“启动器与客户端其他部分应分别核验”，不支持“看到 ImGui 就认为启动器也是 ImGui”。

## 3. 已确认的参考项目

### 3.1 ProtoHax：历史 Compose 界面与当前重写版分开记录

本记录将用户提到的“PH”按 ProtoHax 这一候选身份研究。Minecraft Android 语境及项目中的 `PHaxApp` 命名与此相符，但缩写本身不构成唯一身份确认。

[作者的 ProtoHax-Android 仓库][ph-repo]保留历史 Android 实现。[README][ph-readme]明确说明当前 ProtoHax 已重写为闭源版本，历史仓库不再积极维护，并指向 [protohax.net][ph-current]。因此，下面的技术结论只针对读取到的历史源码，不能作为当前闭源重写版的实现证明。

| 已核验文件 | 直接证据与可参考内容 |
| --- | --- |
| [app/build.gradle][ph-gradle] | Kotlin Android 插件、Compose 构建开关，以及 Activity Compose、Compose UI、Material 3、Navigation Compose 依赖。可以确认历史 Android UI 的 Kotlin／Compose／Material 3 技术组合 |
| [MainActivity.kt][ph-main] | 继承 `ComponentActivity`，通过 `setContent` 装配 `PHaxApp` |
| [PHaxApp.kt][ph-app] | 根据窗口宽度选择底部导航、侧栏或抽屉；组织 Dashboard、Config、Accounts、Settings 路由 |
| [DashboardCards.kt][ph-cards] | `CardCurrentApplication` 组织当前应用及版本信息，适合参考“目标与版本集中展示”的信息结构 |
| [DashboardScreen.kt][ph-dashboard] | 使用 Material 3 的主要操作按钮，按钮文字与颜色关联状态；本项目只参考状态表达，不采用其业务回调 |
| [AppPickerActivity.kt][ph-picker] | 搜索框与列表用于目标应用选择；可参考“管理页选择目标”的页面划分 |
| [LogActivity.kt][ph-logs] | Compose 顶部栏、可滚动日志文字区；可参考独立日志页面的信息层次 |

上述页面结构来自代码阅读，不是第三方截图的视觉观察。历史仓库公开并声明 GPL-3.0；公开历史源码与当前产品闭源这两个事实应同时保留。[来源：作者仓库说明][ph-readme]

### 3.2 Selaura Android Launcher：直接匹配“版本、状态、启动、日志”的参考

核验对象是作者组织下的 [selauraclient/android-launcher][selaura-repo]，不是名称相近的宣传站或客户端主工程。

其 [app/build.gradle.kts][selaura-gradle]包含 Kotlin Android 与 Kotlin Compose 插件、Compose 构建开关、Activity Compose、Compose BOM、Material 3 等依赖。[LauncherScreen.kt][selaura-screen]实际导入 Compose 与 Material 3，并以可组合函数定义页面，确认独立启动界面采用 **Kotlin + Jetpack Compose + Material 3**。

该页面中存在 `SelectedVersionInfo`、`VersionChooser`、`LaunchingArea`、`LogsDisplay` 等界面函数；版本区域组织已选版本、类型与状态文字。[来源：LauncherScreen.kt][selaura-screen] 这些信息与本次 Matrix 所需的版本选择、状态显示、启动反馈和日志入口直接相关。这里参考的是源码中的内容分组，不据此宣称已验证其运行外观、动画表现或实际功能兼容性。

### 3.3 Xelo：Java 首页与 XML／Material Components

核验对象为 [Xelo-Client/Xelo-Client][xelo-repo]。仓库介绍将其描述为 Android 客户端，并列出集成启动器、日志预览等内容；技术判断以具体文件为准。

| 已核验文件 | 直接证据与限定 |
| --- | --- |
| [app/build.gradle][xelo-gradle] | 项目启用 ViewBinding，依赖 Android Material Components，同时存在 Kotlin 插件与原生构建声明。单凭这些配置不能说明每个页面的具体写法 |
| [HomeFragment.java][xelo-home] | 所查首页是 Java Fragment，通过 `R.layout.fragment_home` 装配 XML，使用 Material 按钮和卡片 |
| [fragment_home.xml][xelo-home-xml] | 明确存在 Material 卡片、版本入口、启动按钮及日志区域，可以参考“主操作与诊断信息”的内容划分 |

因此，对该首页准确的描述是 **Java + Android XML Views + Material Components**。项目启用 ViewBinding 不等于已核验的 `HomeFragment` 必须通过 Binding 类创建布局；代码实际使用的 XML 装配方式应保留。Gradle 中的 CMake 声明属于工程的原生构建部分，不能把它当作首页使用 C++／ImGui 的证据。[来源：构建文件及首页代码][xelo-gradle]

### 3.4 LeviLauncher-Android：Java／Kotlin Activity 与 XML／ViewBinding

核验对象为 [LiteLDev/LeviLauncher-Android][levi-repo]。其 [README][levi-readme]明确区分 Android 项目与另一个 Windows 仓库，避免把桌面版技术套到 Android 版。

| 已核验文件 | 直接证据与可参考内容 |
| --- | --- |
| [app/build.gradle][levi-gradle] | Kotlin Android 插件、ViewBinding、Material 依赖，以及独立的 CMake 构建声明 |
| [MainActivity.java][levi-main] | Java Activity 使用 `ActivityMainBinding.inflate`，再将绑定根视图设为内容 |
| [activity_main.xml][levi-main-xml] | XML 定义 Material 卡片、当前实例／版本显示、版本选择和启动按钮等控件 |
| [CrashActivity.kt][levi-crash] | Kotlin Activity 使用 `R.layout.activity_crash`，为该工程同时包含 Kotlin 界面代码提供直接证据 |

可以确认这份 Android 工程存在 **Java／Kotlin + XML／Android View 体系**，主 Activity 使用 ViewBinding。它对本次工作有价值的是目标选择、版本显示、启动操作与状态信息的组织方式；不需要把它完整的版本运行、下载、账号或原生模块功能搬入 UI 预览。

## 4. Ware 与 VHax：保留未知，避免错认源码

### Ware Client

找到的第一方发布入口为 [dertonware｜Ware Client 频道][ware-channel]。频道介绍明确标注创作者 `@derton`；[原始发布贴][ware-release]写明 Ware Client 并链接演示内容。这能建立产品与发布渠道的关联。

本次没有找到与该发布渠道形成可靠关联的公开 Android 启动器工程，也没有获取可验证的 UI 构建清单。因此：

- 不将其他名为 WClient／RClient 的项目当成 Ware 源码。
- 不根据下载站、视频标题、网站实现或同名 GitHub 账号猜测其 UI 技术。
- 将“启动器 UI 技术栈”标记为**未确认**，将“公开源码情况”表述为**本次未找到可验证源码**。

### Minecraft VHax

[vhax.top][vhax-site] 页面自称 VHax，显示中文登录、Bedrock 注册和控制面板入口。本次未得到作者身份、客户端版本和公开源码之间的完整关联，也未找到能够确认 Android UI 技术的构建文件。

检索中出现的 Devpost 志愿服务项目 VHAX、Nintendo 3DS 的 `v_hax`／安装器，以及同名个人账号均不作为 Minecraft VHax 的技术证据。站点存在不等于其 Android 客户端源码公开，站点的网页技术也不等于启动器的技术栈。

## 5. 本次 Matrix UI 的页面决定

本版采用四个独立页面，见本仓库的 [页面装配与导航](../lib/launcher_ui/preview_app.dart)及 [预览状态模型](../lib/launcher_ui/models.dart)。

| 页面 | 主要内容 | 本版交互边界 |
| --- | --- | --- |
| 启动 | 当前目标版本、接入状态、一个主要启动按钮 | 展示启动反馈并写入本次预览日志；“预览完成”不表示实际接入游戏 |
| 管理 | 游戏目标选择、对应版本选择、状态说明与重置 | 使用固定示例条目；切换选择同步到启动页 |
| 动态 | 公告、当前界面版本与更新内容、本次会话日志 | 公告详情、更新入口反馈、内存日志显示与清空 |
| 设置 | 主题模式、点缀色、背景、玻璃质感、减少动态效果 | 即时改变本次预览外观；状态不持久化 |

首页保持“版本—状态—启动”的清晰顺序，详细列表与信息阅读放在其他页面。日志、更新检查与状态文案说明演示属性，避免将一次 UI 操作显示为真实游戏运行结果。当前不制作游戏内浮层或功能模块菜单；这个范围来自本次用户确认，而非对第三方客户端整体能力的限制。

## 6. 继续采用 AxonUI Flutter 的理由

技术选择根据现有仓库和本次目标决定，而不是根据同类软件名字决定。

1. **现有基础已经是 Flutter。** [pubspec.yaml](../pubspec.yaml)声明 Flutter 依赖；本版入口、页面及内存状态均位于 [lib/launcher_ui](../lib/launcher_ui)。在同一工程中收敛页面，比仅为模仿参考项目更换 UI 框架更直接。
2. **用户要求保留的视觉能力已存在。** 本版复用 [玻璃表面](../lib/flclash/glass.dart)、[悬浮导航](../lib/flclash/original_navigation_dock.dart)、[主题](../lib/flclash/theme.dart)和 [页面动效](../lib/flclash/motion.dart)，可以把工作集中到页面层次、文案与交互反馈。
3. **公开参考提供的是可迁移的信息组织。** Selaura 的版本／状态／启动区域，ProtoHax 的目标卡片与日志页，Xelo 和 LeviLauncher 的目标选择与主操作，都可以在 Flutter 中重新表达，无须复制其业务代码。
4. **当前没有必须接入的运行层。** [LauncherPreviewController](../lib/launcher_ui/models.dart)只维护内存中的选择、演示状态及日志。未来若另行开展真实运行能力，需要单独设计和验证接口；本次 UI 研究没有证明任何原生兼容性或接入可行性。

这不是 Flutter 在体积、性能或兼容性上优于上述项目的测评结论。选择依据是现有 AxonUI 资产、用户确认的视觉风格与本次只做界面的范围。

## 7. 研究与实现限定

- 公开分支中的文件证明的是所查源码的实现；历史源码、当前发布版和网站须分别判断。
- 本记录没有声称看过未实际检查的第三方截图，也未对这些项目进行 APK 安装、运行或性能对比。
- 本次实现不复制第三方客户端的运行、认证、联网、原生接入或悬浮菜单逻辑。
- 构建文件仅用于辨识 UI 框架；本文不转载签名信息或与界面研究无关的配置内容。
- 本地玻璃效果和动效的真实设备表现应由本项目自己的渲染与设备验证说明，不能借第三方项目的存在替代验证。

## 第一方来源索引

### ProtoHax

- [作者仓库][ph-repo]、[历史版／闭源重写版说明][ph-readme]、[当前网站][ph-current]
- [Gradle UI 依赖][ph-gradle]、[MainActivity][ph-main]、[页面与导航][ph-app]
- [目标和版本卡片][ph-cards]、[主页][ph-dashboard]、[目标选择][ph-picker]、[日志页面][ph-logs]

### Selaura

- [Android Launcher 仓库][selaura-repo]、[Gradle UI 依赖][selaura-gradle]、[LauncherScreen][selaura-screen]
- [独立的 Selaura Client 仓库说明][selaura-client]

### Xelo

- [作者仓库][xelo-repo]、[Gradle 配置][xelo-gradle]、[Java 首页][xelo-home]、[首页 XML][xelo-home-xml]

### LeviLauncher-Android

- [作者仓库][levi-repo]、[Android／Windows 项目区分][levi-readme]、[Gradle 配置][levi-gradle]
- [Java 主 Activity][levi-main]、[主布局 XML][levi-main-xml]、[Kotlin 诊断 Activity][levi-crash]

### Ware 与 VHax 线索

- [Ware 创作者频道][ware-channel]、[Ware 原始发布贴][ware-release]
- [VHax 同名站点；作者及客户端技术关联仍未确认][vhax-site]

[ph-repo]: https://github.com/hax0r31337/ProtoHax-Android
[ph-readme]: https://github.com/hax0r31337/ProtoHax-Android/blob/stable/README.md
[ph-current]: https://protohax.net/
[ph-gradle]: https://github.com/hax0r31337/ProtoHax-Android/blob/stable/app/build.gradle
[ph-main]: https://github.com/hax0r31337/ProtoHax-Android/blob/stable/app/src/main/java/dev/sora/protohax/ui/activities/MainActivity.kt
[ph-app]: https://github.com/hax0r31337/ProtoHax-Android/blob/stable/app/src/main/java/dev/sora/protohax/ui/components/PHaxApp.kt
[ph-cards]: https://github.com/hax0r31337/ProtoHax-Android/blob/stable/app/src/main/java/dev/sora/protohax/ui/components/DashboardCards.kt
[ph-dashboard]: https://github.com/hax0r31337/ProtoHax-Android/blob/stable/app/src/main/java/dev/sora/protohax/ui/components/screen/DashboardScreen.kt
[ph-picker]: https://github.com/hax0r31337/ProtoHax-Android/blob/stable/app/src/main/java/dev/sora/protohax/ui/activities/AppPickerActivity.kt
[ph-logs]: https://github.com/hax0r31337/ProtoHax-Android/blob/stable/app/src/main/java/dev/sora/protohax/ui/activities/LogActivity.kt
[selaura-repo]: https://github.com/selauraclient/android-launcher
[selaura-gradle]: https://github.com/selauraclient/android-launcher/blob/master/app/build.gradle.kts
[selaura-screen]: https://github.com/selauraclient/android-launcher/blob/master/app/src/main/java/com/selauraclient/launcher/ui/screens/LauncherScreen.kt
[selaura-client]: https://github.com/SelauraClient/Selaura
[xelo-repo]: https://github.com/Xelo-Client/Xelo-Client
[xelo-gradle]: https://github.com/Xelo-Client/Xelo-Client/blob/master/app/build.gradle
[xelo-home]: https://github.com/Xelo-Client/Xelo-Client/blob/master/app/src/main/java/com/origin/launcher/fragments/HomeFragment.java
[xelo-home-xml]: https://github.com/Xelo-Client/Xelo-Client/blob/master/app/src/main/res/layout/fragment_home.xml
[levi-repo]: https://github.com/LiteLDev/LeviLauncher-Android
[levi-readme]: https://github.com/LiteLDev/LeviLauncher-Android/blob/main/README.md
[levi-gradle]: https://github.com/LiteLDev/LeviLauncher-Android/blob/main/app/build.gradle
[levi-main]: https://github.com/LiteLDev/LeviLauncher-Android/blob/main/app/src/main/java/org/levimc/launcher/ui/activities/MainActivity.java
[levi-main-xml]: https://github.com/LiteLDev/LeviLauncher-Android/blob/main/app/src/main/res/layout/activity_main.xml
[levi-crash]: https://github.com/LiteLDev/LeviLauncher-Android/blob/main/app/src/main/java/org/levimc/launcher/ui/activities/CrashActivity.kt
[ware-channel]: https://t.me/dertonware
[ware-release]: https://t.me/dertonware/1963
[vhax-site]: https://vhax.top/
