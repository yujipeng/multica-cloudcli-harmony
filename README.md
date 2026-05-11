# Multica × CloudCLI — HarmonyOS App (HAP)

鸿蒙系统 APP，承载 [Multica](https://github.com/yujipeng/multica) 与 [CloudCLI](https://github.com/yujipeng/cloudcli) 两侧 Web 应用，通过底部双 Tab 切换。

> 本工程为 **F1 工程脚手架与双 Tab 框架** 的初始交付（issue `JEE-20`）。当前两个 Tab 内 `Web` 组件加载 `about:blank`，真实域名将由 **F2 Web 视图集成** 注入。

## 技术栈

| 层 | 选型 |
| --- | --- |
| IDE | **DevEco Studio**（5.0+ 推荐） |
| 应用模型 | **Stage Model**（UIAbility） |
| 语言 | **ArkTS** |
| UI | **ArkUI**（声明式） |
| Web 内核 | **@kit.ArkWeb** (`@ohos.web.webview`) |
| 最低 SDK | `HarmonyOS NEXT — API 12 (5.0.0)` |
| 设备 | phone / tablet |
| 测试 | `@ohos/hypium` |

## 目录结构

```
harmony-app/
├── AppScope/                       # 应用级配置（bundleName / version / 应用图标）
│   ├── app.json5
│   └── resources/
├── build-profile.json5             # 工程级构建配置（compatibleSdkVersion 等）
├── hvigorfile.ts                   # Hvigor 任务入口
├── oh-package.json5
├── hvigor/hvigor-config.json5
└── entry/                          # entry HAP 模块
    ├── build-profile.json5
    ├── hvigorfile.ts
    ├── oh-package.json5
    └── src/
        ├── main/
        │   ├── module.json5        # 模块声明（abilities / 权限）
        │   ├── ets/
        │   │   ├── entryability/
        │   │   │   └── EntryAbility.ets   # UIAbility 入口
        │   │   ├── pages/
        │   │   │   ├── Index.ets          # 底部双 Tab 容器
        │   │   │   └── WebTab.ets         # 单个 Tab，含独立 Web + WebController + Loading 状态
        │   │   └── common/
        │   │       └── TabConfig.ets      # Tab 元数据（key、文案、图标、URL）
        │   └── resources/
        │       ├── base/               # 默认资源（字符串、颜色、profile、媒体）
        │       ├── en_US/element/      # 英文
        │       └── zh_CN/element/      # 中文
        ├── ohosTest/                   # 设备端测试（hypium）
        └── test/                       # 本地单元测试
```

## 模块结构与关键设计

### Tab × WebController 隔离

`pages/Index.ets` 用 `Tabs` 渲染 `TABS` 数组（来自 `common/TabConfig.ets`），每一项渲染一个 `WebTab` 组件实例。

```typescript
// pages/WebTab.ets
@Component
export struct WebTab {
  private controller: webview.WebviewController = new webview.WebviewController();
  // ...
}
```

**`controller` 是组件实例字段，不是单例**。Tab 1 (Multica) 和 Tab 2 (CloudCLI) 在挂载时各自 `new` 出一个 `WebviewController`，从而：

- 两个 Tab 拥有独立的 navigation 栈、`back/forward` 状态。
- 两个 Tab 的 JS 上下文不共享，**不会出现会话串扰**。
- 两个 Tab 的 Cookie 仍由系统级 `WebCookieManager` 统一管理（按域名隔离），符合 F3 持久化方案的设计前提。

### Tab 切换不重建（状态保留）

`Tabs` 默认会在切换时缓存子页面状态。当前 `barMode: BarMode.Fixed` + 不开启 `scrollable`，切回上一 Tab 时 `Web` 组件不会被销毁，JS 运行时与滚动位置都保留。这是 F4「双 Tab 状态保留」的前置基础，F4 将补充系统返回键拦截与 `WebviewController.backward()` 联动。

### Loading / Empty 状态

- `WebTab` 在 `onPageBegin` 设置 `isLoading = true`，`onPageEnd` / `onErrorReceive` 复位 —— 显示居中的 `LoadingProgress`。
- 若 `initialUrl` 为 `about:blank` 或空（当前默认），直接渲染占位文案 `$r('app.string.empty_label')`。F2 接入真实域名后该路径自然消失。
- 离线 / 加载失败的精细兜底页由 F5 单独负责，这里只保证「不白屏」。

### 权限

`entry/src/main/module.json5` 中声明：

- `ohos.permission.INTERNET`：加载在线内容必需。
- `ohos.permission.GET_NETWORK_INFO`：用于后续 F5 的网络状态检测。

> 不申请定位、相机、麦克风等敏感权限；任何后续 Tab 内 Web 站点需要它们时，须在本文件追加并写明 `reason`。

## 构建与运行

### 前置条件

1. 安装 **DevEco Studio 5.0** 或更高（HarmonyOS NEXT）。
2. 命令行工具 `hvigorw`、`ohpm` 随 DevEco 安装；签名所需的 `agconnect-services.json` 由 AppGallery Connect 下发（本仓库不内置）。
3. Node ≥ 18（DevEco 内置即可）。

### 导入工程

1. 启动 DevEco Studio。
2. `File → Open → 选择本目录（harmony-app/）` 打开工程。
3. IDE 自动执行 `Sync Now`，拉取 `oh_modules`（首次需要联网）。

### 设备 / 模拟器运行

```bash
# 在 DevEco Studio 顶部选择 entry → 选择一台真机或模拟器 → 点击 Run
# 或命令行：
hvigorw assembleHap --mode module -p product=default
hdc install -r entry/build/default/outputs/default/entry-default-signed.hap
hdc shell aa start -a EntryAbility -b com.multica.harmony
```

> ⚠️ **首次构建必须先在 DevEco Studio → File → Project Structure → Signing Configs 中配置调试签名（自动签名即可）**，否则 `hvigorw` 会因无 `signingConfig` 而失败。

### 单元测试

```bash
hvigorw test --mode module -p product=default -p module=entry@default
```

设备端测试套件入口：`entry/src/ohosTest/ets/test/Test.ets`。

### 离线开发提示

未连接华为服务时也能在模拟器内启动，但 Tab 内 `Web` 会停在占位文案，因为 `TabConfig.ets` 中 URL 仍为 `about:blank`。F2 落地后改为实际域名即可。

## 占位资源

以下文件目前是 **`.placeholder` 占位**，需由设计同学替换为真实 PNG：

- `AppScope/resources/base/media/app_icon.png.placeholder`
- `entry/src/main/resources/base/media/app_icon.png.placeholder`

替换后请把同名 `.png` 放入对应目录并删除 `.placeholder` 文件。

## 验收对照（JEE-20 DoD）

| 验收项 | 状态 | 落点 |
| --- | --- | --- |
| DevEco 工程可构建、可运行 | ✅ 完整 Stage Model 结构 + 构建脚本 + README | 本目录 |
| 应用模型 = Stage Model（UIAbility） | ✅ `EntryAbility.ets` 继承 `UIAbility`；`apiType: stageMode` | `entry/build-profile.json5` |
| 底部双 Tab：Multica / CloudCLI（图标 + 文案占位） | ✅ `BarPosition.End` Tabs + 系统图标 + 多语言文案 | `pages/Index.ets` / `common/TabConfig.ets` |
| 每个 Tab 独立 WebController | ✅ `WebTab.controller` 为实例字段 | `pages/WebTab.ets` |
| Tab 切换流畅；空内容时占位/Loading 明确 | ✅ `LoadingProgress` + 占位文案 | `pages/WebTab.ets` |
| README 含构建/运行说明 | ✅ 本文件 | — |
| 代码托管位置已确认并完成首次提交 | ⚠️ **待 PM 确认仓库**（详见下） | — |

### 关于代码托管位置

项目资源中现有两个 GitHub 仓库（`yujipeng/multica`、`yujipeng/cloudcli`），均为各自项目的 Web/服务端代码，**不适合放入鸿蒙工程**。当前已在 workspace 工作目录下建立 `harmony-app/` 并完成首次本地提交，建议由 PM / 架构师确认一个独立仓库（例如 `yujipeng/multica-harmony`）后我再 push 上去。

## 后续 Issue 衔接

| 后续 | 依赖本工程的具体能力 |
| --- | --- |
| **F2** Web 视图集成 + UA 适配 | 修改 `TabConfig.ets` 的 `url` 字段；在 `WebTab.ets` 通过 `customizeSchemes` / `WebviewController.setCustomUserAgent` 注入 UA |
| **F3** Cookie 持久化 + HUKS | 在 `EntryAbility.onCreate` 启动 `WebCookieManager.configCookieSync` 并接入 HUKS；与 `WebTab` 解耦 |
| **F4** 系统返回键 + Tab 状态保留 | 在 `EntryAbility.onBackPressed` 与 `Index.currentIndex` 联动调用 `controller.backward()` |
| **F5** 离线兜底 | 替换 `WebTab` 的 `onErrorReceive` 分支为完整错误页 |

