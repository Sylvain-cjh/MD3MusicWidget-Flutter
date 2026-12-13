# 《PPPP》演示素材 · 2.1.0

- [TAK feat. 初音ミク、重音テト《PPPP》](https://music.apple.com/us/album/1837128825) · [曲目资料](https://musicbrainz.org/release/8ac70310-2f41-473b-9a8b-f4b068c65caf)
- [封面预览图](https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/72/dc/6d/72dc6d7f-e723-2f61-9229-6906822d7b53/199538670301.jpg/600x600bb.jpg)保存为 `pppp.jpg`，尺寸 600 × 600。画面中的点阵与旋转由挂件绘制。封面不是本项目图标，权利归原权利人所有。
- [歌词片段出处：UtaTen](https://utaten.com/lyric/ks25091803/)。仅用两段短句循环演示排版，不含音频、完整歌词或真实逐字时间轴。

六段 GIF 使用当前 Flutter 组件在隔离环境中渲染，展示完整播放窗口。风格切换使用组件快照与程序的扫屏绘制器，场景预设按顺序展示各自效果。播放进度、歌词定位、频谱和性能读数为演示输入，不是实机测量结果。开发工具：`tooling/gallery210.dart`。

| GIF | 功能 |
| --- | --- |
| [界面切换](pppp-sweep.gif) | Material ↔ Nothing |
| [三行居中](pppp-lyrics.gif) | 逐字上浮与换句 |
| [封面样式](pppp-covers.gif) | 原图、彩色半调、单色半调、双色印刷 |
| [封面自转](pppp-spin.gif) | 暂停回正与恢复播放 |
| [场景预设](pppp-scenes.gif) | 桌面日常、直播、极简、游戏 |
| [性能读数](pppp-monitor.gif) | Nothing 下的 CPU 和 GPU |

## 历史演示素材

- `player-horizontal.png`：横版组件，含设备入口、播放时间、波形与歌词。
- `player-vertical.png`：竖版组件，含设备入口、柱状频谱和性能监视器。
- `settings.png`：偏好设置的歌词页，展示歌词来源、逐字高亮和时间微调。
- `audio-devices.png`：设备面板展开后的静态画面。
- `demo-playback.png`：播放与暂停、歌词、频谱和性能监视。
- `demo-output.png`：输出设备面板、音量调节和设备切换。
- `demo-layout.png`：横竖布局切换，保留完整播放器和设置面板。
- `demo-settings.png`：偏好设置分页。
- `glass-switch.png`：深色设置中，液态玻璃开关静止时的 Flutter 渲染细节。
- `readme-hero.svg`：README 专用紫色与薄荷绿唱片插画，不是应用截图或应用图标。
- `tell-your-world.jpg`：预览中使用的《Tell Your World EP》封面。

四段演示分别为无字幕动画 PNG。程序画面由项目现有 Flutter 组件在隔离环境中渲染，光标与节奏由 Stageshow 编排。播放位置、歌词定位、频谱输入、设备清单与性能读数都是演示数据，不是真实播放记录，也不代表实际歌词时间轴。不是桌面录屏，不包含个人桌面、账号或聊天信息；也不是帧率、设备兼容性或分层质量的验证结果。

### 历史曲目与素材来源

- 曲目：**Tell Your World**；艺人：**livetune feat. 初音ミク**。参见 [TOY'S FACTORY 官方唱片页](https://www.toysfactory.co.jp/sp/artist/livetune/disco/896) 与 [Apple Music 曲目页](https://music.apple.com/jp/album/tell-your-world-feat-%E5%88%9D%E9%9F%B3%E3%83%9F%E3%82%AF/505898719?i=505898722)。
- 封面：使用 Apple Music [封面预览图](https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/0d/6f/5c/0d6f5cd0-af35-4aa2-56cb-69644e55da18/mzi.lfrvelge.jpg/600x600bb.jpg)，保留原图；仅在 README 的曲目展示中使用，不替换应用 logo。
- 歌词面板使用一小段歌词作排版演示，核对来源为 [初音ミク Wiki 曲目页](https://w.atwiki.jp/hmiku/pages/19646.html)。未附带完整歌词或音频。
- 歌曲、封面及角色等权利归原权利人所有，不属于本应用的授权范围；标注来源不等同于取得再分发授权，也不代表艺人、唱片公司或角色权利人认可本项目。

文档插画、演示歌曲和封面均不是应用 logo。示例不启用模型推理、原生媒体服务、设置持久化或磁盘缓存；不会把示例数值当作真实采集数据。

开发目录中的 `tooling/readmePreview.dart` 可重新渲染截图（`MD3_RELEASE_GALLERY=1`）与整段演示帧（`MD3_FULL_SHOWCASE=1`）；开发工具不进入程序运行负载。上述图片仅为文档展示资源，不会由挂件在运行时加载。
