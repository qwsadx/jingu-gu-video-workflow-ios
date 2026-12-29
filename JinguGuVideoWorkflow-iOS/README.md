# 金咕咕炸鸡短视频工作台（iPhone 原生 App）

SwiftUI 原生 iOS 应用。包含真人实拍/AI 视频脚本创作、品牌提示词、接口配置、脚本本地历史、Markdown 文件分享和用户提供的品牌 LOGO。

## 无 Mac、尽量零成本安装到自己的 iPhone

本工程附带 GitHub Actions 云端 macOS 构建工作流。你不需要购买 Mac 或 Apple Developer Program 会员。工作流输出的是**未签名 IPA**，需要在 Windows 上通过 AltStore Classic 使用自己的 Apple Account 签名并侧载到自己的 iPhone。

### 费用与限制

- GitHub：公开仓库的标准 macOS runner 免费且不限量；私有仓库使用 GitHub Free 每月包含的 compute 额度，macOS 构建会消耗该额度。公开仓库会让 Swift 源码和品牌图片可见。
- Apple：普通 Apple Account 可用于个人侧载，不需要支付每年 99 美元的 Apple Developer Program 会员费。
- AltStore Classic：免费侧载，但免费 Apple Account 签名的 App 通常 7 天后到期，需要通过 AltServer/AltStore 定期刷新；Apple 对免费侧载数量也有限制。
- AI：生成脚本仍然需要第三方模型 API。API 服务商是否收费取决于你的账户、模型及用量；本 App 不包含免费模型额度。
- 这不是 App Store 上架版本，也不是可长期免刷新安装的企业签名包。

## A. 用 GitHub 免费云端编译 IPA（无需 Mac）

1. 注册/登录 GitHub：<https://github.com/>。
2. 创建一个新仓库，例如 `jingu-gu-video-workflow-ios`。
   - **最省心的零费用方式：Public（公开）**。GitHub 标准 macOS runner 对公开仓库免费且不限量；代价是 Swift 源码和品牌 LOGO 公开可见。
   - **希望源码私有：Private（私有）**。GitHub Free 每月有包含的 Actions compute 额度，macOS 构建会按 macOS runner 费率扣减额度；控制在免费额度内即可不额外付费。构建前可在 GitHub Settings → Billing and licensing → Usage 查看用量。
3. 将本文件夹里的所有项目内容上传到仓库根目录，确保根目录能直接看到：
   - `JinguGuVideoWorkflow.xcodeproj/`
   - `JinguGuVideoWorkflow/`
   - `.github/workflows/build-ios-unsigned.yml`
4. 打开仓库顶部的 **Actions** 页面。
5. 左侧选择 **Build iPhone IPA (unsigned)**。
6. 点击 **Run workflow**，等待构建完成。
7. 打开完成的运行记录，在 **Artifacts** 区下载 `JinguGuVideoWorkflow-unsigned-IPA`。
8. 解压下载的 artifact，得到 `JinguGuVideoWorkflow-unsigned.ipa`。

> 安全：公开仓库会暴露源代码和 LOGO；但本工程不会把 API Key 写入仓库，API Key 只在 App 内保存到 iPhone 钥匙串。不要把 API Key 放进 GitHub 文件或 Actions 日志。

## B. 在 Windows 安装 AltStore，并侧载 IPA

1. 从 AltStore 官方网站下载 Windows 版 AltServer：<https://altstore.io/>。
2. 按 AltStore 官方 Windows 安装说明操作：<https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows>。
3. Windows 安装最新版 iTunes（Microsoft Store 版本）；按官方流程启动 AltServer，并用 USB 连接 iPhone、解锁并信任电脑。必要时在 iTunes 开启 Wi-Fi Sync。
4. 从 AltServer 菜单将 AltStore 安装到 iPhone。按提示使用自己的 Apple Account 完成 Apple 签名验证。
5. iPhone 首次使用侧载需按系统提示开启开发者模式：设置 → 隐私与安全性 → 开发者模式。
6. 将 `JinguGuVideoWorkflow-unsigned.ipa` 放到 iPhone“文件”App 可访问的位置。
7. 打开 AltStore Classic → My Apps → 点左上角 `+` → 选择该 IPA，等待 AltStore 签名并安装。
8. 首次运行如提示不受信任，按系统提示信任对应开发者配置。
9. 打开“金咕咕工作台”→ 设置，填写你新生成的 API Key，保存并测试连接。

## C. 免费侧载的维护

AltStore Classic 的侧载 App 会在签名到期后无法启动。保持 Windows 电脑上的 AltServer 正常运行，并让 iPhone 与电脑处在同一网络，或按 AltStore 指引连接刷新；也可以在 AltStore 的 My Apps 页面手动点 Refresh All。官方说明：<https://faq.altstore.io/altstore-classic/your-altstore>。

## 功能说明

- 真人实拍与 AI 视频提示词两种模式。
- 剧情、食材制作、产品口味、门店引流、经营理念、加盟招商、员工幕后等选题。
- 15–20 秒、30–45 秒、60 秒、90 秒时长选择。
- 抖音、视频号、小红书、多平台通用。
- 结构化 Markdown：创意概述、人物场景、前三秒钩子、逐镜头分节、口播、执行方案、剪辑、发布文案、检查清单和真实性核对。
- API Key 保存到 iOS Keychain，不写入导出的 Markdown。
- 脚本历史保存在 iPhone 本地；可复制和通过系统分享导出 `.md`。

## API 默认设置

- Base URL：`https://api.qnaigc.com/v1`
- Model ID：`deepseek/deepseek-v4.1-flash-1214`

可在 App 的“设置”里更换为其他 OpenAI Chat Completions 兼容接口。

## 项目结构

```text
JinguGuVideoWorkflow-iOS/
├── .github/workflows/build-ios-unsigned.yml
├── JinguGuVideoWorkflow.xcodeproj/
│   └── xcshareddata/xcschemes/JinguGuVideoWorkflow.xcscheme
├── JinguGuVideoWorkflow/
│   ├── JinguGuVideoWorkflowApp.swift
│   ├── AppCore.swift
│   ├── ContentView.swift
│   ├── HistoryView.swift
│   ├── ScriptDetailView.swift
│   ├── SettingsView.swift
│   └── Assets.xcassets/
└── README.md
```

## 重要提醒

- GitHub Actions 负责在云端 macOS 编译，不会生成 Apple 官方开发者签名；AltStore Classic 在 Windows/iPhone 侧用你的 Apple Account 进行个人侧载。
- GitHub 云端构建与 AltStore 安装均可不付费，但免费侧载有 7 天刷新限制。
- 请不要将 Apple Account 密码、API Key、签名文件或个人隐私加入公开仓库。
- AI 模式生成的是可以交给 AI 视频工具使用的提示词和分镜，不会直接渲染 MP4 视频。
