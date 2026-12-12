
final class SettingsDescriptions {
  static const aboutApp = '在桌面上显示正在播放的歌曲、歌词和频谱';
  static const aboutLinkFailed = '未能打开默认浏览器，请稍后再试。';
  SettingsDescriptions._();
  static const playbackTime = '在进度条后显示已播放与总时长';

  static const overview = '把它调成你喜欢的样子';

  
  static const componentSize = '小一点更轻巧，大一点更醒目';
  static String customComponentSize(int percent) => '拖动边框，改变大小 · 当前 $percent%';
  static const alwaysOnTop = '把它始终留在屏幕上';
  static const mousePassthrough = '绝对不会影响你的游戏操作';

  
  static const uiStyle = '整套界面语言；歌词与封面内容不受影响';
  static const nothingCoverSpin = '默认静止；打开后点阵封面在播放时缓慢旋转';
  static const nothingProgressStyle = '播放面进度条的读数方式';
  static const nothingTypographyNote =
      '当前为 Nothing 风格：界面固定使用 Space Grotesk 与 Space Mono，'
      '切回 Material 后这里的界面字体会重新生效；歌词字体仍可单独设置。';
  static const colorTheme = '我们拥有绝佳的自研色彩引擎';
  static const settingsNavigationShape = '支持谷歌Material Design样式';
  static const navigationGlass = '类Apple Liquid Glass';
  static const oled = '针对OLED屏幕优化';
  static const glow = '让封面铺满整个组件';
  static const glowMode = '选择你的色彩引擎';
  static const glowCustom = '';
  static const glowBlur = '';
  static const glowScrim = '';
  static const glowWaterfallBand = '';
  static const glowWaterfallFade = '';
  static const glowWaterfallOverlap = '';
  static const glowAmbientSaturation = '';
  static const glowAmbientContrast = '';
  static const glowAmbientScale = '';
  static const coverParallax = '3D大封面，用过都说好';
  static const coverLayers = '自研分层模型，效果一般';
  static const rightCoverDarkening = '让它安静一点，把主角留给左边';
  static const rightCoverFadeLength = '拉长一点，更自然地融进背景';
  static const rightCoverFadeLinked = '一起调，或给横向、纵向各留一条滑块';
  static const rightCoverBlur = '保留轮廓，少一点抢眼的细节';
  static const progressAutoContrast = '保持进度条清晰可见，减少背景干扰';
  static const spectrum = '音频可视化会在组件上方显示';
  static const spectrumThickness = '细一点轻巧，粗一点醒目';
  static const automaticSpectrumColumns = '随粗细和空间调整，也可以自己定';
  static const spectrumColumnCount = '少一点更简洁，多一点更细密';
  static const hideUnavailableLyrics = '找不到就收起来，有歌词时再回来';
  static const performanceMonitor = '只看你关心的；一两项时，还能看见变化走势';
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

  
  static const sourceAutomatic = '选择你想要';
  static const sourceSelected = '仅展示选中播放器的音频，不混入其他程序的声音';
  static const playbackControls = '变为纯粹的音乐挂件';
  static const audioOutputDevice = '切换 Windows 默认播放输出';
  static const showHomeAudioOutput = '关掉后，仍能在这里切换输出设备';
  static const audioOutputChanging = '正在切换输出…';
  static const audioOutputUnavailable = '暂时读不到输出设备，可打开 Windows 声音设置';
  static const audioOutputSelectFailed = '未能完成切换，当前设备以 Windows 显示为准';
  static const coverVolumeEnabled = '鼠标放在主封面上，就能滚动调整系统音量';
  static const coverVolumeStep = '每滚一格，音量变动多少';
  static const trackTextAnimations = '换歌时，歌名和歌手只演一遍';
  static const trackTextTransition = '选一个你喜欢的出场方式';
  static const trackTextAnimationsLinked = '打开时，旧歌退场会与新歌进场相呼应';
  static const trackTextExitTransition = '让上一首也好好告别';
  static const coverTransition = '像换一格胶片，也可以轻轻翻到下一张';
  static const showPlaylist = '只在歌曲快结束时显示下一首';
  static const nextUpLead = '自定义什么时候显示预告';
  static const playlistFileEmpty = '选个歌单文件，让下一首预告有迹可循';
  static const qqPlaylistEmpty = '贴上歌单分享链接或 ID';
  static String qqPlaylistConnected(String id) => '已连接歌单 $id，下一首会按顺序推测';
  static const qqPlaylistDialog = '贴上歌单分享链接或 ID，短链会自动识别。预告按歌单顺序推算，不代表当前播放队列';

  
  static const showLyrics = '这是一个神秘的歌词显示';
  static const lyricsPresentation = '三行居中时，正在唱的一句留在中间，逐字跟着填满';
  static const wordLyrics = '有逐字时间时跟着唱，没有时照常显示整句';
  static const wordLyricsSmoke = '体验当灭霸的感觉';
  static const wordLyricsInactive = '让正在唱的部分更容易看清';
  static const lyricsOffset = '正值提前，负值延后；只影响歌词';
  static const localTimedLyrics = '也支持 .ttml、.yrc、明文 .qrc 和增强 LRC';
  static const lyricsTransition = '新的一句会这样来到眼前';
  static const lyricsLinkAnimations = '打开时，上一句离开和下一句进入会使用同一种风格';
  static const lyricsExitTransition = '上一句离开时，也可以有自己的节奏';
  static const lyricsProviderLrclib = '会用歌名、歌手和时长，在线找一找歌词';
  static const lyricsProviderLocal = '只在你选的文件夹里找，不用在线查询';
  static const lyricsProviderQqMusic = '先试试 QQ 音乐；找不到时会回到 LRCLIB';
  static const lyricsProviderNetease = '先从网易云找歌词，找不到时试试 LRCLIB';
  static const lyricsProviderAmll = '试试社区制作的逐字歌词，找不到时回到 LRCLIB';
  static const neteasePlaylist = '连接公开歌单，按列表顺序推测下一首';
  static const lyricsCacheLimit = '减少重复查找';
  static const backgroundCacheLimit = '保存封面与背景';
  static const cacheDiskOnly = '缓存上限';
  static const localLyricsEmpty = '把 .lrc 放进文件夹，按“歌手 - 歌名”命名更容易找到';
  static const lyricsUseThemeFont = '歌词用同一套字体';
  static const lyricsWeight = '减少打扰，或更有存在感';
  static const lyricsSize = '调到看着舒服的大小';

  
  static const globalFont = '想换一种感觉，也可以加上自己的字体';
  static const titleWeight = '让歌名轻一点或更醒目，拖动就能看到';
  static const artistWeight = '歌手名不必和歌名一样抢眼';
  static const cacheDirectory = '歌词和封面一起搬过去，原位置的副本会保留';
}
