# 组件展示

Flutter UI 组件库与交互预览 APK。

## 组件

- 组件目录与搜索
- 按钮、开关、分段选择
- 数值步进、滑块、输入框、颜色选择
- 键帽、鼠标按钮、手柄按键、触控位置拖拽
- 列表、绑定、配置与主题
- 液态玻璃、导航镜片及页面过渡

## 构建

GitHub Actions 运行静态分析、组件测试和 ARM64 Release APK 构建；产物在 Artifacts 中提供。

## Matrix 启动器界面预览

独立的 [Matrix 客户端启动 UI 0.2.0](lib/launcher_ui/README.md) 使用竖屏、玻璃卡片与底部悬浮导航，分为「启动、管理、动态、设置」四页。启动页只显示当前游戏与版本、接入状态和启动按钮；管理页负责游戏与版本选择，动态页集中公告、更新与预览日志，设置页负责外观。

入口：`lib/launcher_ui/main.dart`。界面只使用演示数据和内存状态，启动与更新操作均为预览反馈。可查看 [界面截图](docs/launcher-preview/README.md) 和 [参考项目分析](docs/launcher-reference-review.md)。专用工作流输出 `Matrix-UI-Preview-0.2.0-arm64.apk`；原有组件展示入口继续保留。

## 许可

GPL-3.0。第三方版权及许可声明保留在原始源文件和授权文档中。

## Axon 原生源码 UI 控件扩展

基于 Axon-Input 真实 Java 声明新增六组可独立复用的 UI-only 控件：手柄兼容/交换、触控区域拖拽、超级自定义控件、悬浮媒体、快捷键绑定、五槽位工作区。所有交互只更新 Flutter 本地状态，无设备输入、视频播放或原生配置写入。键显与其他分页增加了入口，主页增加精选预览卡。

## 键盘猫模型功能与参数调试（仅 UI）

新增 `FlKeyboardCatDebugStudio`：功能动作列表、触发方式（hold/toggle/pulse/sequence）、本地快捷键绑定、CDI3 参数搜索与锁定、表情权重、Physics 全局/分组强度、分组热键。样本参数来自 Axon-Input 的 `bongocat/keyboard/demomodel2.cdi3.json`，表情和动作列表来自样本 `cat.model3.json`。演示 Physics 组不是该样本模型的真实组，不渲染或载入任何模型文件，也不触发实际设备事件。入口位于键显和功能详情。

- 调试面板筛选项已使用受控输入框：清除筛选和全局重置会同时清空搜索文字及查询条件，并有 Widget 自动化验证。仅 UI 层，不触及原生模型服务。
