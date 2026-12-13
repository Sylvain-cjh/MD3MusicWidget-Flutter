<div align="center">

<a href="https://github.com/journey-ad/Moe-Counter"><img src="https://count.getloli.com/get/@sylvain-cjh-md3musicwidget?theme=miku" width="300" alt="初音未来主题的 README 访问计数器" /></a>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.png">
  <img src="assets/logo.png" width="104" alt="MD3 Music Widget 应用图标" />
</picture>

<h1>MD3 Music Widget</h1>

<p><strong>让桌面跟着封面换色，或只留黑白和一点红。</strong></p>

[![2.1.0](https://img.shields.io/badge/version-2.1.0-d76662?style=flat-square)](CHANGELOG.md)
[![Personal use only](https://img.shields.io/badge/license-Personal_Use_Only-426766?style=flat-square)](LICENSE)
[![Windows](https://img.shields.io/badge/Windows-10%20%2F%2011%20x64-426766?style=flat-square)](#开始使用)

[下载已发布版本](https://github.com/Sylvain-cjh/MD3MusicWidget-Flutter/releases)　·　[选版本](#选版本)　·　[看演示](#功能演示)　·　[常见问题](#常见问题)

</div>

<p align="center">
  <a href="docs/media/pppp-sweep.gif"><img src="docs/media/pppp-sweep.png" width="540" alt="Material ↔ Nothing · 界面切换" /></a><br/>
  <sub>▶ 点击查看 Material ↔ Nothing 界面切换</sub>
</p>

**MD3 Music Widget** 是一款 Windows 桌面音乐挂件。继续用 QQ 音乐、网易云音乐或其他支持系统媒体控制的播放器听歌，挂件会显示当前曲目、封面、歌词和频谱。你也可以在封面上滚动调节音量，或从右上角切换输出设备。



## 选版本

| 下载文件夹 | 包含什么 |
| --- | --- |
| `Without-Layer-Models` | 推荐先用这版。两套界面、歌词、点阵封面、频谱和性能监视都能用。 |
| `With-Layer-Models` | 在上面这些功能之外，使用兼容的核显为封面主体和背景生成不同景深的视差。详见 [模型说明](docs/layer_models.md)。 |

每个文件夹里选一种：想安装到电脑上就选 **Setup.exe**，想放在自己的目录里就选 **Portable.zip**。GitHub Source 是程序源码，不能直接运行。

## 开始使用

1. 在 **Windows 10 2004（Build 19041）或更新版本的 x64 系统**上安装，或完整解压免安装包，运行 `music_widget_flutter.exe`。不要把 EXE 单独移走。
2. 在播放器中开启系统媒体控制，播放一首歌。默认自动跟随当前播放器，不需要另开 MusicFetcher。
3. 右键打开设置。在「外观」选择 Material 或 Nothing，在「歌词」选择单行或三行居中。直播时可以打开「Live 模式」，隐藏播放键、设备名和性能读数。

> 发行使用自签名证书，Windows 可能提示未知发布者。程序不会自动将证书加入系统信任。

## 功能演示

点击预览图，单独播放对应的 GIF。

<p align="center">
  <a href="docs/media/pppp-lyrics.gif"><img src="docs/media/pppp-lyrics.png" width="478" alt="三行居中 · 逐字上浮" /></a><br/>
  <sub>▶ 三行居中 · 逐字上浮</sub>
</p>

<p align="center">
  <a href="docs/media/pppp-covers.gif"><img src="docs/media/pppp-covers.png" width="478" alt="原始封面 · 彩色半调 · 单色半调 · 双色印刷" /></a><br/>
  <sub>▶ 原始封面 · 彩色半调 · 单色半调 · 双色印刷</sub>
</p>

<p align="center">
  <a href="docs/media/pppp-spin.gif"><img src="docs/media/pppp-spin.png" width="478" alt="封面自转 · 暂停回正 · 恢复播放" /></a><br/>
  <sub>▶ 封面自转 · 暂停回正 · 恢复播放</sub>
</p>

<p align="center">
  <a href="docs/media/pppp-scenes.gif"><img src="docs/media/pppp-scenes.png" width="478" alt="场景预设 · 桌面日常 / 直播 / 极简 / 游戏" /></a><br/>
  <sub>▶ 场景预设 · 桌面日常 / 直播 / 极简 / 游戏</sub>
</p>

<p align="center">
  <a href="docs/media/pppp-monitor.gif"><img src="docs/media/pppp-monitor.png" width="478" alt="Nothing · CPU 与 GPU 读数" /></a><br/>
  <sub>▶ Nothing · CPU 与 GPU 读数</sub>
</p>

<p align="center"><a href="docs/media/README.md">《PPPP》曲绘与演示素材说明</a></p>

## 把挂件调成你喜欢的样子

| 想做什么 | 在哪里调 |
| --- | --- |
| 跟随封面换色 | 「外观」选 Material，调整背景渐隐、流光和液态玻璃。 |
| 保留原图或换成点阵 | 「外观」选 Nothing，再选封面样式。自转和进度条样式可以分别设置。 |
| 给直播留出画面 | 在「外观」开启「Live 模式」，或用场景预设切换布局。先保存当前场景，以后可用「自定义」找回来。 |
| 只修正一首歌的歌词 | 「歌词」开启单曲歌词偏移，正值提前，负值延后。双击数值可直接输入秒数。 |
| 记住这首歌的歌词来源 | 找到合适的来源后，开启「绑定当前歌词」。记住的是提供商，不是某一版歌词文件。 |
| 查看采集情况 | 「外观」打开播放诊断，查看曲名、歌词状态和实际歌词来源。 |
| 看下一首 | 配置本地歌单或 QQ／网易云公开歌单。预告根据歌单顺序推算，无法读取播放器的私人队列。 |

### 三个来源，可以分开选

**采集程序**决定正在听什么，**歌词来源**决定去哪里找词，**歌单来源**决定按什么顺序预告下一首。比如，可以用 QQ 音乐播放、从网易云匹配歌词，再从本地歌单推算下一首。

## 这版改了什么

- 切换 Material 和 Nothing 时，用一道斜向扫过的边缘交接画面。横竖切换时只淡出旧背景，保留前景的连续变化。
- 长句歌词复用排版和字形位置。没有逐字时间时，不再为逐字着色持续刷新。
- Nothing 使用原图时跳过点阵计算；使用点阵时复用最近的采样结果。切回 Material 时再准备背景。
- 两套界面共用播放反馈逻辑，快速连按时忽略过期的命令结果。

[本版更新记录](CHANGELOG.md)

## 工作原理

- **歌曲信息与控制**：后台 C++/WinRT 读取系统媒体会话，传递标题、封面、状态与时间线，并发送播放命令。不启动外置音乐采集进程，不监听旧采集端口。
- **频谱**：WASAPI 回环采集音频，进程内 DSP 生成频段数据。关闭频谱会释放对应采集；指定来源只接受精确匹配。
- **歌词与歌单**：独立 Provider 查询在线资源或读取本地文件。有效歌词先读缓存，暂时失败有限重试；显示实际来源，不把后备结果冒充主源。
- **画面与分层**：Flutter 绘制主题、文字与动画。可选模型通过 DirectML 在兼容核显上生成蒙版和景深视差，不逐帧推理，不以 CPU／独显推理回退；它不是完整 3D 网格重建。

| 想了解 | 继续阅读 |
| --- | --- |
| 播放器识别、系统要求和时间线限制 | [内置音乐采集](docs/native_capture.md) |
| 歌词格式、逐字高亮和烟雾消散 | [逐字歌词](docs/word_lyrics.md) |
| 网易云歌词与公开歌单 | [网易云支持](docs/netease_support.md) |
| 模型补装、硬件与分层边界 | [cover-layers](docs/layer_models.md) |
| FPS、CPU、GPU、内存的采集方式 | [性能监视器](docs/performance_monitor.md) |
| 字体、动画、窗口和缓存参数 | [使用与自定义](docs/customization.md) |

## 常见问题

<details>
<summary>能看到歌名，但进度、歌词定位或下一首不正常？</summary>

先确认播放器已开启系统媒体控制，并检查挂件有没有固定到另一个采集程序。如果歌名和封面正常，也可能只是播放器没有上报可靠的时间线：本机测试过的网易云客户端就出现过只上报歌曲、封面，不提供有效总时长的情况。挂件不会补造进度，依赖时间的歌词定位和下一首预告也可能暂不可用。

</details>

<details>
<summary>歌词能显示，为什么没有逐字或烟雾效果？</summary>

这些效果需要真实的字／词级时间轴。普通 LRC 或未知格式会保留整句显示，不按平均时长伪造逐字数据。QQ／网易云未命中时会尝试可用后备来源，但资源覆盖、歌曲版本和网络限制仍可能导致缺词。

</details>

<details>
<summary>为什么有时没有频谱或 FPS？</summary>

指定程序的频谱需要 Windows Build 20348 或更新版本，也可能受独占输出、受保护内容、虚拟声卡和设备支持影响。指定来源匹配失败时不会改采整机音频；想看系统输出的频谱，可以切回自动模式。

FPS 读取所选程序的呈现事件，不是桌面帧率或显示器刷新率。没有持续呈现、路径不受支持或 ETW 权限不足时显示“—”；如设置提示权限不足，可选择手动授权管理员重启，不会静默提权。GPU 计数器不可用时也不制造读数。

</details>

<details>
<summary>缓存会保存什么？会读取账号或私人歌单吗？</summary>

歌词和背景缓存默认保存在 `%LOCALAPPDATA%\MD3MusicWidget\cache-v1`，退出或关机后仍可复用，可更换目录、设置上限或清理。清理不会删除个人 LRC、歌单或其他文件。背景保存源图和色调，不是最终 GPU 纹理；磁盘上限也不是运行内存上限。

歌曲与音频主要在本机处理；在线歌词和公开歌单查询会访问对应服务，发送匹配所需的歌曲信息。歌词查询直连，不读取系统 HTTP 代理。程序不要求账号 Cookie，不读取私人数据库，也不绕过私有歌单权限；可改用本地歌单。随机播放、单曲循环、临时插播或匹配不唯一时，下一首推算可能不可用。

</details>

## 源码与自定义

默认构建需要 Flutter Windows 开发环境和 Visual Studio C++ 桌面开发组件，不需要先发布 MusicFetcher 或安装 .NET SDK。

```sh
flutter pub get
flutter build windows --release
```

旧采集源码仅保留为显式开发回退，原生失败不会自动启用。程序源码发行不包含 PowerShell／Inno 发布脚本、私人训练数据或实验检查点。

修改设置文案：名称与选项在 `lib/ui/widgets/settingsLabels.dart`，说明小字在 `lib/ui/widgets/settingsDescriptions.dart`。README 介绍软件，CHANGELOG 只记录当前版本更新。

## 许可与致谢

**Copyright © 2026 J3.H** · [个人使用许可](LICENSE) · [权利与水印说明](NOTICE)

项目源码可见，仅限个人非商业使用。个人学习、修改并按许可无偿分享。**机构禁止使用**，包括公司、工作室、公会、MCN、学校及非营利组织；不得以个人名义替机构使用。

**个人直播例外：** 你可以在自己独立运营的直播、回放和切片里展示挂件，并获得广告、打赏、订阅、平台分成或赞助收入。此例外不包括销售软件、付费代装、商业集成或代运营，也不授予音乐、歌词或曲绘的传播权。官方发行版内含固定的 J3.H 署名水印，不包含用户或设备标识。GitHub 源码包不含水印模块及作者开关。

- PresentMon：独立 MIT 许可证，来源及许可见 `third_party/presentmon/`。
- QQ／网易云主题图标：来自 Lawnicons 社区图标库，Apache-2.0 许可，原 SVG、许可证与来源见 `assets/brand/lawnicons/`。不代表 Google 官方品牌图标或品牌方授权。
- Space Grotesk、Space Mono 和 Doto：字体许可见 `assets/fonts/` 下对应的 OFL 文件。
- MiSans VF：已随应用内置，说明见 [MiSans 使用通知](assets/fonts/MiSans-NOTICE.txt) 与 [官方协议](https://hyperos.mi.com/font/zh/download/)。
- 模型、DirectML、ONNX Runtime 与其他依赖：保留各自随附的完整许可和来源，第三方许可不适用于整个应用。

---

<p align="center"><sub>音乐照常播放，画面留给你。</sub></p>
