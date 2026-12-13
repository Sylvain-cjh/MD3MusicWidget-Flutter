
final class SettingsDescriptions {
  static const aboutApp = '在桌面或直播画面中展示当前播放的歌曲、歌词与实时频谱';
  static const aboutLinkFailed = '未能打开默认浏览器，请稍后再试。';
  SettingsDescriptions._();
  static const playbackTime = '在进度条右侧显示已播放时长与总时长';

  static const overview = '按你的桌面习惯与喜好调整每一处细节';

  
  static const componentSize = '调小更省空间，调大更方便远距离观看';
  static String customComponentSize(int percent) => '拖动窗口边框自由缩放 · 当前 $percent%';
  static const alwaysOnTop = '让挂件保持在其他窗口之上，随时可见';
  static const mousePassthrough = '开启后鼠标点击会穿透窗口，不打断游戏或全屏操作';

  
  static const uiStyle = '切换整套界面的视觉语言，歌词与封面内容保持不变';
  static const nothingCoverSpin = '默认静止；开启后点阵封面会在播放时缓慢旋转';
  static const nothingCoverStyle = '选择方形封面的点阵与色彩绘制方式';
  static const liveMode = '隐藏控制按钮、设备名与性能读数，适合直播画面采集';
  static const scenePreset = '一键应用预设好的窗口布局与歌词显示组合';
  static const lyricTranslation = '存在译文时，显示在当前正在演唱的歌词下方';
  static const lyricLetterRise = '切换至下一句时，按字依次上浮到居中位置';
  static const lyricRoman = '存在罗马音时，与译文一并显示';
  static const lyricOffset = '仅对当前这一首歌曲生效，不影响其他曲目';
  static const lyricBind = '之后再播放这首歌时，固定使用当前的歌词来源';
  static const playbackDiagnostics = '查看当前歌曲信息、歌词匹配状态与界面风格';
  static const nothingProgressStyle = '选择播放卡片底部进度条的视觉样式';
  static const nothingTypographyNote =
      '当前为 Nothing 风格：界面固定使用 Space Grotesk 与 Space Mono，'
      '切回 Material 后这里的界面字体会重新生效；歌词字体仍可单独设置。';
  static const colorTheme = '根据封面主色生成配色方案，让界面自然融入正在听的歌';
  static const settingsNavigationShape = '选择设置导航栏的容器形状（Material Design 风格）';
  static const navigationGlass = '为导航滑块与控件添加液态玻璃折射质感';
  static const oled = '使用纯黑背景以降低 OLED 屏幕功耗并减少烧屏风险';
  static const glow = '将封面色彩延展为整个组件的背景氛围';
  static const glowMode = '选择背景的渲染与取色方式';
  static const glowCustom = '';
  static const glowBlur = '';
  static const glowScrim = '';
  static const glowWaterfallBand = '';
  static const glowWaterfallFade = '';
  static const glowWaterfallOverlap = '';
  static const glowAmbientSaturation = '';
  static const glowAmbientContrast = '';
  static const glowAmbientScale = '';
  static const coverParallax = '随鼠标移动产生轻微的 3D 视差倾斜';
  static const coverLayers = '尝试分离封面主体与背景以呈现景深（实验性功能，复杂画面可能误判）';
  static const rightCoverDarkening = '适当压暗右侧背景，把视觉重心留给主封面';
  static const rightCoverFadeLength = '拉长渐隐过渡，让封面边缘更自然地融入背景';
  static const rightCoverFadeLinked = '同时调整横向与纵向渐隐，或关闭联动分别微调';
  static const rightCoverBlur = '柔化背景细节，只保留柔和的色彩轮廓';
  static const progressAutoContrast = '根据背景明暗自动调整进度条颜色，保证清晰可读';
  static const spectrum = '在组件上方绘制随真实音频变化的频谱';
  static const spectrumThickness = '调细更显利落，调粗更有律动感';
  static const automaticSpectrumColumns = '根据粗细与可用宽度自动计算柱数，也可手动指定';
  static const spectrumColumnCount = '柱数少更简洁，柱数多则节奏细节更细腻';
  static const hideUnavailableLyrics = '未找到歌词时自动收起区域，有歌词时再恢复显示';
  static const performanceMonitor = '按需勾选系统指标；仅开一两项时还会显示变化趋势';
  static String performanceFpsStatus(String status) => switch (status) {
    'disabled' => '帧率采集已关闭',
    'selectProcess' => '选择正在运行的游戏，重启后也会自动匹配',
    'waitingProcess' => '等你打开这个程序，就会继续采集',
    'starting' => '正在连接所选程序',
    'capturing' => '从程序提交的画面中读取帧率',
    'permissionDenied' => 'Windows 暂未允许读取帧事件，可在下面授权后重试',
    'missingHelper' => '缺少帧率采集组件，请保留完整的 runtime 文件夹',
    'unavailable' => '当前环境不支持 Windows 帧率采集',
    _ => '暂时无法读取帧率，可重启组件后重试',
  };

  
  static const sourceAutomatic = '自动跟随系统当前正在播放的媒体来源';
  static const sourceSelected = '仅展示选中播放器的音频，不混入其他程序的声音';
  static const playbackControls = '关闭后隐藏播放按钮，仅保留信息展示';
  static const audioOutputDevice = '切换 Windows 默认播放输出';
  static const showHomeAudioOutput = '关闭后仅隐藏首页快捷入口，仍可在此处切换设备';
  static const audioOutputChanging = '正在切换输出设备…';
  static const audioOutputUnavailable = '暂时无法读取输出设备，可打开 Windows 声音设置查看';
  static const audioOutputSelectFailed = '未能完成切换，当前输出以 Windows 系统显示为准';
  static const coverVolumeEnabled = '将鼠标悬停在主封面上，滚动滚轮即可调节系统音量';
  static const coverVolumeStep = '设置滚轮每滚动一格时系统音量的增减幅度';
  static const trackTextAnimations = '切歌时为歌名与歌手名播放一次过渡动画';
  static const trackTextTransition = '选择新歌曲信息出现时的动画方式';
  static const trackTextAnimationsLinked = '开启后，旧歌退场与新歌进场将保持统一的节奏';
  static const trackTextExitTransition = '选择上一首歌曲信息离开时的动画方式';
  static const coverTransition = '切歌时主封面的过渡效果，可如胶片推进或轻柔翻页';
  static const showPlaylist = '仅在当前歌曲临近结束时，悄悄预告下一首';
  static const nextUpLead = '设置在歌曲结束前多久显示下一首预告';
  static const playlistFileEmpty = '导入本地歌单文件，让下一首预告有据可依';
  static const qqPlaylistEmpty = '粘贴 QQ 音乐歌单的分享链接或歌单 ID';
  static String qqPlaylistConnected(String id) => '已连接歌单 $id，下一首会按顺序推测';
  static const qqPlaylistDialog = '贴上歌单分享链接或 ID，短链会自动识别。预告按歌单顺序推算，不代表当前播放队列';

  
  static const showLyrics = '在挂件中同步显示当前歌曲的歌词';
  static const lyricsPresentation = '三行居中时，正在唱的一句留在中间，逐字跟着填满';
  static const wordLyrics = '有逐字时间时跟着唱，没有时照常显示整句';
  static const wordLyricsSmoke = '唱完的歌词会化作轻烟慢慢散开';
  static const wordLyricsInactive = '调节未唱部分歌词的明暗对比，让当前一句更突出';
  static const lyricsOffset = '正值提前、负值延后，仅调整歌词同步时机';
  static const localTimedLyrics = '同时支持 .ttml、.yrc、明文 .qrc 及增强型 LRC 格式';
  static const lyricsTransition = '选择新一帧歌词进入视野时的动画效果';
  static const lyricsLinkAnimations = '开启后，上一句退场与下一句进场使用同一种动效';
  static const lyricsExitTransition = '为上一句歌词离开时单独指定动画节奏';
  static const lyricsProviderLrclib = '根据歌名、歌手与时长，在线检索开源歌词库';
  static const lyricsProviderLocal = '仅在你指定的本地文件夹中查找，不发起网络请求';
  static const lyricsProviderQqMusic = '优先从 QQ 音乐获取；未找到时自动回退到 LRCLIB';
  static const lyricsProviderNetease = '优先从网易云音乐获取；未找到时自动回退到 LRCLIB';
  static const lyricsProviderAmll = '优先检索社区逐字歌词；未找到时自动回退到 LRCLIB';
  static const neteasePlaylist = '连接公开歌单，按列表顺序推算下一首预告';
  static const lyricsCacheLimit = '缓存已匹配的歌词，减少重复网络检索';
  static const backgroundCacheLimit = '缓存封面与背景渲染结果，切歌时响应更快';
  static const cacheDiskOnly = '本地磁盘缓存的最大占用上限';
  static const localLyricsEmpty = '将 .lrc 等歌词文件放入文件夹，按“歌手 - 歌名”命名更易匹配';
  static const lyricsUseThemeFont = '歌词直接使用当前全局设置的主字体';
  static const lyricsWeight = '调轻减少视觉干扰，加粗则更有存在感';
  static const lyricsSize = '调整到适合当前窗口大小的舒适字号';

  
  static const globalFont = '默认使用内置 MiSans，也可随时切换为你自己的字体';
  static const titleWeight = '调整歌名字重，拖动滑块即可在下方实时预览效果';
  static const artistWeight = '通常比歌名稍轻一些，层次会更分明';
  static const cacheDirectory = '将歌词与封面缓存迁移到新目录，原位置的副本会保留';
}
