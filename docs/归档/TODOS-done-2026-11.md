# TODOS done 归档 · 2026-11 起

> 本文件由「验收即归档」规则（2026-10-12 老板定）生成：单子交付验收通过即从 `TODOS.md` 迁入此处，池里只留一行索引。
> 归档正文不再回改（历史事实记录）；回溯入口：本文件 / `git log --grep <单号>`。
> 2026-10 及更早历史：`TODOS-done-2026-10.md`、`TODOS-archive-20260920.md`。

---

### FIX-017 录制中可改源：侧边栏未锁，录制中改选只改 UI 不影响管线 | P1 | S | [done · 2026-11-04 验收]

> 老板 2026-11-04「开工吧」需求审核（仅①锁源）→ CodebuddyBot worktree `loop/FIX-017` → 自验 build 0 / SDK 148/148 → 老板「验收通过」。
> master `32b3562` = merge(FIX-017)（worktree commit `be90171`）。
> 规格：`docs/需求/FIX-017-录制中锁源.md`｜证据：`docs/证据/2026-11-04-FIX017-录制中锁源-交付证据.md`

**做什么**：录音态接通已有 `SidebarView.isRecordingLocked`（preparing/recording/stopping 锁；idle/playing/error 解锁）；不重建 Tap；②③另开单。

**改动**：`MainWindowView.updateRecordingState`（commit `be90171`）。

**验收**：老板 2026-11-04 实机/交付验收通过。

---

### FIX-021 麦克风混录三连缺：mic 不进波形/电平表/无效守卫 + 录音中切麦不生效 + 失效聚合设备可选 | P1 | M | [done · 2026-11-02 验收]

> 来源：老板 2026-10-30 20:21 实录反馈「录制没有声音」（截图：REC 页波形贴中线圆点行、DB 表无动作、计时 15s）。
> **需求审核通过（2026-10-31）**：老板复测仍无声音（截图：选源 QQMusic + 混录开 + AirPods Pro，波形直线，REC 7.8s）并发「这个还是没声音」催修=审核放行。截图新增实锤：**聚合设备泄漏累积**（麦列表躺 #89802 / #81333 两个历史残留，每次崩溃/未清理会话新增一只）。需求台拍板：验收标准 2 的二选一取「**切麦=生效**」（运行时重建注入引擎，非仅提示）。
> 排障定论：**与 FIX-018 无关**（该轮为固定满刻度映射改动，数学上不可能把有信号压成零；本次是峰值回调流里根本没有信号）。

**需求台分析（日志 + 代码双证据，日志 audiorecord_2026-10-30.log 20:21:46–20:22:24）**：

时间线：20:21:46.4 点录制（`开始多音源录制 - 麦克风:false`，此时混录开关未开）→ 20:21:49.1 老板开「同时录入麦克风」→ 注入引擎启动（MacBook Pro 麦克风，unit 首帧 peak=0.016 ≈ 环境底噪，老板戴 AirPods 未对 Mac 说话）→ 20:21:51.7–57.9 老板录音中连切 6 次麦设备（AirPods→默认→AirPods→#376234→MacBook→#60274）→ 20:22:04 停止，守卫按峰值 0.0 判无效删除 → 20:22:24「所选设备失效已回退: CADefaultDeviceAggregate-60274-0」。

三层缺陷：

1. **mic 混入晚于峰值取样（代码 bug，本单主刀）**：`AudioCallbackHandler.swift:68` `calculateAndReportLevel(from: bufferList)` 对**原始系统 buffer** 算峰值/电平，`:71` `writeAudioData` 内部（`:254-283` FIX-007 注入分支）才把 mic 按 40% 混入后写文件。后果：波形（updatePeakLevel）、DB 表（onLevel）、BUG-1 无效录音守卫（maxPeakDuringRecording）**永远只看系统侧**——mic 独响时三者全零，守卫还会把「只有麦克风声音」的正常录音误删（本例实锤：文件 798208 帧被删）。
2. **录音中切麦不生效（FIX-017 同族）**：注入引擎 MicCaptureUnit（AUHAL）启动后不响应设备切换（FEAT-004 已知「installTap 后 AUHAL 拒换设备」），`micDeviceSelected` 6 连点只改 UI 状态与 MicDeviceManager 偏好，跑着的 unit 照旧采启动时设备；UI 无任何「已选设备在本场录音中不生效」提示。
3. **失效聚合设备可选（设备列表卫生）**：历史会话残留聚合设备（#376234 已死、#60274 停止后即失效）出现在麦克风列表可被选中，选中后静默降级（20:22:24 才回退且仅日志）。

**做什么（草案，待需求审核裁剪）**：
1. 峰值/电平取样移到混音之后（或 calculateAndReportLevel 增加混音后 buffer 口径）——波形/DB 表/守卫与用户听到的内容同源；守卫判「无效」前须以写盘内容峰值复核（防误删 mic-only 录音）
2. 录音中麦设备切换：要么运行时重挂（AUHAL 换设备受限则重建 unit，防双开），要么明确提示「本场录音将沿用启动时设备」；与 FIX-017 一并定「锁 vs 提示」口径
3. 麦克风列表过滤失效设备（kAudioDevicePropertyDeviceIsAlive/`isAlive` 探测），选中失效设备时 UI 即时提示并回退

**边缘情况**：mic-only 录音（系统静音+只录麦）是合法场景，守卫不得误杀；聚合设备 #60274 恰为本实例 PID 命名空间产物，列表刷新时序待查（App 自建聚合不应出现在麦列表）。

**验收标准（草案）**：
- [x] 系统静音 + MacBook 麦克风说话：波形实时出条、DB 表动作、录音可保存（不再被守卫误删）——老板 2026-11-02 实机验收通过；SDK 端到端断言 `testLevelSamplingPrefersMixedSamples_FIX021` 固化
- [x] 录音中切麦：生效（拍板口径落地：`restartMicCaptureForDeviceChange`）——老板实机验收通过
- [x] 失效设备不出现在麦列表或选中即提示——过滤 Tap- 聚合 + isAlive；老板实机验收通过
- [x] build 0 / SDK 基线不回退 / lite——build 0 / SDK 111/111（+6）；lite 验收期让路后由老板实机补位通过

**预估**：M（回调链重排 + 守卫复核 + 设备列表探测）｜ **证据**：docs/证据/2026-10-31-FIX021-交付证据.md

**R17 轮交付（2026-10-31，worktree `loop/FIX-021`）**：三因全修——
1. **电平取样同源化**（AudioCallbackHandler）：回调顺序改「先写后取样」；writeAudioData 拆出 `mixMicIfNeeded`，混音结果真实写盘时暂存 `lastMixedSamples`，calculateAndReportLevel 优先消费（一次性清空，无消费者不滞留）；AudioUtils 新增 `calculateAudioLevel(fromSamples:)` 与 AudioBufferList 版口径一致——波形/DB 表/BUG-1 无效守卫看到的即用户听到的，mic-only 录音不再全零、不再被守卫误删
2. **录音中切麦=生效**（CoreAudioProcessTapRecorder + MainViewController + MicDeviceManager）：新增 `restartMicCaptureForDeviceChange()`（停掉在跑 unit→按新偏好重建，未开混录 no-op）；MicDeviceManager.preferredDeviceUID 变更即广播 `onPreferredDeviceChanged`，MainViewController 订阅后录音中重建+状态条提示「麦克风已切换，本次录制即时生效」（i18n en 已补）
3. **设备列表卫生**（MicDeviceManager.listMicrophones）：过滤本 App 自建 Tap 聚合（名字恒 "Tap-<UUID>"，含跨会话泄漏残留——10-31 截图 #89802/#81333 实锤）+ `kAudioDevicePropertyDeviceIsAlive` 探测过滤死设备（查询失败保守放行）

**机器门禁**：build 0（14 条告警全为既有文件行号偏移，零新增）/ SDK 111/111（新增 6 条：混音口径 40%/口径一致性/mic-only 非零/provider 关闭不注入/峰值回调报告混音值/消费后清空）/ lite 真机回归**让路未跑**（老板实例 PID 81333 占用独占资源，验收期补）。⚠️ 已知边界：实时转写旁路仍吃系统侧原始 buffer（mic 人声不进转写），与 FEAT-001 联动另开单。

---

**合入**（master `73d5b3e` = merge `loop/FIX-021` @ `db4aa19`）：
- 代码：AudioCallbackHandler 先写后取样 + lastMixedSamples；CoreAudioProcessTapRecorder 切麦重建；MicDeviceManager 列表卫生 + 偏好广播；MainViewController 订阅提示；AudioUtils/Tests +6
- 证据：`docs/证据/2026-10-31-FIX021-交付证据.md`
- 战报：`docs/LoopBuddy/R17-FIX021-2026-10-31-战报.md`（与 UI-039 同日 R17 文件名撞名，合入时分立保留）
- 老板 2026-11-02 22:46 Asia/Shanghai 口头「验收通过」。

---

### UI-042 拖动窗口边框时轨道与时间标尺不重排（时间-像素映射锁定） | P2 | S | [done · 2026-11-01 验收]

> 来源：老板 2026-10-31「需求入池，拖动边框的时候，轨道不用动。就是 轨道的标尺不用动。」+ 10-31「开始开发」=需求审核通过。
> 现状核实（10-31）：主窗口 `.resizable`（AppDelegate.swift:298），拖边框→宽度变化→①波形按新宽度重排（横向拉伸）②TimeRulerView 每次重绘按 `80px/pps` 自适应重算步长（TimeRulerView.swift:92-94 chooseNiceStep）→ 档位跳变（5s↔10s↔15s）。

**做什么**：锁定时间-像素映射（pixelsPerSecond 恒定），宽度变化只改变可见时间范围；波形不拉伸、标尺档位不跳变；显式缩放入口（Cmd 滚轮/捏合/fitAll/工具栏）行为不变。

**不做什么**：不改标尺/播放头 overlay 绘制（走同一条 viewport 同步链自动稳定）；不改显式缩放路径；不碰录制态实时条带。

**边缘情况**：拉宽越过全音频=全显+右端留白（不强行重铺）；极端窄窗可见时长触底 0.05s；起点越尾 clamp 到 totalDuration-duration；留白态 zoomLevel<1 的 UI 显示层钳制（控制器侧）。

**实现**（loop/UI-042，master 合并 807467d）：
- Kit 纯函数 `ViewportResizeLock.resolve`（锁定 pps/锚左缘保守档/右端 clamp/留白态/触底）+ 单测 9 例
- `EditorWaveformView.applyResizeLock(newWidth:)`（宽度基准 defer 无条件记录）+ `layout()` override 接线；zoomLevel 不变式同步（留白态可 <1）
- 控制器显示层钳制（zoomControls.zoomLevel=max(1,·)、visibleRatio 钳 1）
- lite 第 15 步 `resize_lock`（steps 14→15）：**真实窗口 setFrame 驱动**（完整 Auto Layout → layout() 全真实路径），断言 pps 恒定+锚左缘+niceStep 档位稳定+`header_frozen` 冻结首列+抗干扰重试

**验收期演进**（老板实机验收 3 轮反馈，全部收敛在验收轮内）：
1. R2 剪映轨道头截图 →「不用锁（不要锁定按钮功能），就是轨道头都不动，像是文档的冻结首行」→ 语义已成立（88px 常量约束+全源码零比例约束+虚拟滚动），升级为机器实证（header_frozen 断言，行内波形左缘两轮 resize 恒 88）
2. R3「滚动条超过头部了」→ 横向滚动条 leading 跳过 headerWidth(88) 与轨道内容区左缘对齐
3. R4 剪映参考图「有一个整体的布局块」→ TrackContainerView 加轨道头列整体背景块（标尺左段+带头+行间空隙连续底色，右缘 0.5px 分隔线贯穿全高，z 序最底）

**验收标准**：
- [x] 拖动窗口左/右缘：波形像素形态与标尺刻度间距保持稳定（刻度档位无 5s↔10s 跳变，波形不横向拉伸）——lite resize_lock pps 三轮精确恒等（342.92×3）+ step_stable + Kit 单测 9 例
- [x] 拖动中与松手后一致；多次 resize 后 fitAll / Cmd 缩放仍正常——纯函数即时收敛；锚点三轮恒等（0.993×3）；显式缩放路径零改动
- [x] `build-app.sh` exit 0；SDK 单测基线不回退；lite PASS——build 多轮 exit 0 / SDK 142/142（基线 133+9）/ lite 15/15（attempt=1 一次过）+ space_record + UITest2

**预估**：S ｜ **证据**：`docs/证据/2026-10-31-UI042-resize映射锁定-硬验证.md`（含 R2 轮记录）、`docs/LoopBuddy/R18-2026-10-31-战报.md`

**排障记录**（R1 lastLaidOutWidth 过期基准 = 3/7 分数形状定位；R2 三轮皆测试数学错位：redo 删除态 totalDuration 错位一半 / f0 基准越尾 clamp，App 实现零改动即正确——方法论：lite 断言期望值必须取被测视图实时状态）。

**实机验收项**：老板 10-31/11-01 实机拖边框+滚动条+布局块逐项看毕，「验收通过」（11-01）。合并态回归 build 0 / SDK 142/142；合并态 lite 待 App 空闲补跑（worktree 终版已 15/15）。

---

### REL-006 商店对齐：砍 ffmpeg 导出链（导出面收敛系统原生格式） | P1 | M | [done · 2026-11-04 验收]

> 来源：老板 2026-10-30 会话拍板「导出可以砍掉，不要 ffmpeg 加入需求」。
> 背景：2026-10-30 App Store 对齐审计（逆向对标已上架基准 Audio Capture Pro）：ACP 零内嵌二进制、零三方编解码库，导出面仅 M4A/WAV（系统原生）；Loocap `Contents/Resources/ffmpeg`（77MB 静态二进制，ExportService 探测链 Bundle→homebrew）是三重问题叠加——①「Resources 内可执行文件」常见拒审项 ②静态链接 GPL 组件与 App Store 分发条款冲突 ③体积负担。审计同时确认其余产物面已全部对齐——**唯一硬伤即 ffmpeg**。

**做什么**：
1. `ExportService.swift` 移除 ffmpeg 转码路径（MP3/FLAC/OGG 三格式），导出面收敛：**WAV + M4A**（系统原生）；FLAC 是否以 CoreAudio 原生编码保留由需求审核拍板
2. `ExportCardWindowController` 导出选项 UI 同步收敛
3. `build-app.sh` 移除 ffmpeg 探测与拷贝段（bundle −77MB）
4. i18n 字符串清理：en base / zh-Hans lproj 中 MP3/OGG/ffmpeg 相关条目

**不做什么**：不做「系统/ffmpeg 双后端抽象」（老板 2026-10-30 明确否掉）；不动录制/转写/编辑链路。

**验收标准**（全部实测达成，见证据文档）：
- [x] 全仓 `grep -ri ffmpeg`（源码+脚本+资源）零命中；`find build/Loocap.app -type f -perm +111` 仅主二进制
- [x] 导出 WAV / M4A 实测出文件，`afinfo` 校验格式与时长正确（老板实机四格式验收通过）
- [x] bundle 体积记录（5.6M，无内嵌二进制）
- [x] `build-app.sh` exit 0；SDK 单测基线不回退（148/148）；lite 全 PASS

**交付与验收记录**（2026-11-04）：
- 需求审核：老板「这个需求审核通过，可以开发了」
- 交付：loop/REL-006 49b4b89（7 文件 +55/−177）；FLAC 决策=验证可行即保留——CoreAudio 原生编码（'flac' 四字符码，26 SDK Swift 层缺 `kAudioFormatFlac` 常量自建；finalize 在 AVAudioFile deinit，写块独立作用域），比 ACP 多一项无损格式
- 附带修正：菜单「导出 MP3」→「导出」（行为一直是开导出卡片）；主仓残留 80MB 二进制 + 17MB 源码 7z 已 mv 废纸篓
- 验收：老板实机导出四格式 afinfo 校验通过，「验收通过」；master 51ca9c9 = merge loop/REL-006；worktree 清树
- 证据：`docs/证据/2026-11-04-REL006-砍外部转码器导出链-交付证据.md`

---

### UI-043 麦克风选择器改设备勾选列表：开关/分组头全退役，勾选即开关（R1 去伪行 → R2 checkbox 列表 → R3 去开关 → R4 去分组头） | P2 | S | [done · 2026-11-07 验收]

> 来源：老板 2026-10-31 发侧边栏截图（「同时录入麦克风」展开态：✓跟随系统默认·MacBook Pro 麦克风 / MacBook Pro 麦克风 / 聚合设备 #1405）：「打开的时候直接看到几个麦克风输入设备，默认勾选，不用单独起一行系统默认」。
> 现状（10-31 核实）：`SidebarView.refreshMicDeviceList()` 展开态恒注入第 0 项伪行「跟随系统默认」+ 分隔线；列表含失效聚合设备（FIX-021 另单处理）。
> 语义边界（防误伤，保留有效）：`preferredDeviceUID=nil` 在录音链是动态跟随（`MicDeviceManager.resolvedPreferredDevice()` nil→系统默认，FEAT-004R2 链路），不把系统默认 UID 悄悄写死。

**演进链（11-05 R1 → 11-07 验收期三轮迭代）**：
- **R1（11-05，30e748d）**：去伪行/分隔；勾选/折叠名投影系统默认（nil 不写 UD）；拍板 a（再点已勾选回跟随）；lite 让路。
- **R2（11-07 参考图）**：老板「改成直接探测有多少个麦克风，直接勾选的形式。一个列表搞定」——header 改「设备」分组标题（en Devices）、默认展开、设备行改自绘 checkbox（`MicCheckIndicator`：primary 填充+路径白勾）+ 圆底麦克风图标。
- **R3（11-07 实机）**：老板「只要下面这一个，连上面那个开关都可以不要……省了一个交互逻辑」——「同时录入麦克风」开关行整个退役（`IndustrialMicrophoneRowView` 类删除），设备列表常显，**勾选即开关**：点未勾行=开启混录+钉选该设备（写 preferredDeviceUID）；点已勾行=取消勾选=关闭混录（`selectedIndex=-1` 合法态）。R1 拍板 a 随开关行模型退役；「跟随」收窄为内部投影（micMixEnabled=true 且 preferred=nil 勾落系统默认行，不写 UD）。selftest 钩子 `setMicrophoneMixEnabled` 签名语义保持（lite `mix` 位零改动，FIX-007 录音中切麦链路不受影响）。
- **R4（11-07 实机）**：老板「下拉箭头都可以，不要直接就是选项」——「设备 Devices + ▼」分组头与折叠交互整个退役，MICROPHONE 段标题下**直接平铺设备选项**；异常/空态提示（失效警告/「未检测到」）改列表首行 statusLabel（正常态隐藏不占位）；孤儿 L10n key「设备」清理。

**验收标准**（全部达成）：
- [x] 「MICROPHONE」标题下直接平铺设备行（勾选框+圆底图标+设备名），无开关行/分组头/箭头，列表=实际探测数
- [x] 点未勾行勾上并混录（轨道板出「麦克风」轨道）；再点已勾行取消勾混录关
- [x] 勾选持久化；失效警告/空态提示保持
- [x] `build-app.sh` exit 0；SDK 基线不回退；lite PASS

**交付与验收记录（2026-11-07）**：
- 交付：loop/UI-043 终版 `dfd350e`（R2+R3 7468496 + R4 dfd350e，SidebarView/MainViewController/en/zh-Hans L10n + 证据 5 文件 +387/−435）
- 三关卡（R4）：build 0 / SDK 148/148 / lite 15/15 + UITest2 PASS（mix 勾选→混录落盘全链真实生效）
- 验收：老板实机看 R4 形态「好的，审核通过」；master `ad4e9c3` = merge loop/UI-043；合并态回归 build 12（@ad4e9c3）/ SDK 148/148 / lite PASS
- 证据：`docs/证据/2026-11-07-UI043-R2R3-勾选即开关-交付证据.md`、`docs/证据/2026-11-05-UI043-麦选择器去跟随伪行-交付证据.md`
- 关联：`IndustrialSwitchView` 通用控件保留（IndustrialControls.swift，本期零使用方）；诊断文案同步「请在侧边栏勾选一个麦克风设备」

---

### UI-044 编辑页配色对齐剪映参考图（菜单/轨道头/轨道颜色/电平背景/波纹颜色，除电平波纹形态外） | P2 | S | [done · 2026-11-07 验收]

> 来源：老板 2026-11-04 发剪映风格参考截图（ardot file 741299005174936「剪映风格音频编辑」参考图）：「这里的设计对齐设计稿，除了电平波纹。主要是：菜单，轨道头，轨道颜色，电平背景颜色，波纹颜色。加入需求 Loocap」。设计稿五项颜色已按参考图对齐，波形形状/音量线交互未动。

**颜色映射**（设计稿旧值 → 参考图对齐值）：

| 部位 | 旧值 | 新值 |
| --- | --- | --- |
| 菜单/编辑工具栏底色 | #15171B（描边 #24272C） | #222628（描边 #2E3234） |
| 工具栏图标 + 组分隔线 | #9AA0A6（分隔线 #2E3238） | #C8CCCE（分隔线 #4A4F52） |
| 轨道头（含轨道头列背景） | #16181C（描边 #24272C） | #191C1E（描边 #2A2E30） |
| 轨道颜色（轨道带/时间轴底） | 轨道带 #172629、时间轴 #0F1115 | 统一 #1A1D1F（描边 #2A2E30） |
| 电平背景（clip 底色） | #124045（描边 #409991） | #2E5E59（细描边 #3D6B66） |
| 波纹颜色 | 波形 #45A8A8 + 音量基准线 #C0F2ED@55% | 波形 #50AEA5 + 音量基准线 #BFDAD6@55% |

**R1 交付（2026-11-04，老板「开工」）**：worktree loop/UI-044 49754ce（代码）+ 376ae39（战报/证据），7 文件 +76/−26——token 波形 `#50AEA5/#65C4BA`（明度分层保留）；工具栏/轨道头/轨道带/标尺全对齐；**clip 常显青绿底 #2E5E59 + 细描边**（drawClipSurface 新层）；音量线常态 #BFDAD6@55%（拖拽橙/过载红保留）。波形形态/选中/过载/静音语义色/录制态竖条零改动。三关卡 build 0 / SDK 148/148 / lite 15+2。战报 docs/LoopBuddy/R18-UI044-2026-11-04-战报.md。

**R2 微调（11-04 实机反馈）**：老板「背景色再淡一点」→ clip 底色改半透明 #2E5E59@0.6（c0f4ac1）。

**交付与验收记录（2026-11-07）**：
- 验收：老板实机看配色「颜色OK」（同场提波形归一化需求 → 并入 UI-045 R2，见 FIX-022 池行）
- master `7651bf3` = merge loop/UI-044；合并态回归 build 13（@7651bf3）/ SDK 148/148 / lite PASS
- 证据：`docs/证据/2026-11-04-UI044-编辑页配色对齐-交付证据.md`、`docs/LoopBuddy/R18-UI044-2026-11-04-战报.md`
- 关联：UI-025（波纹配色前作）、UI-026（工具栏剪映风）、UI-029/FIX-019（clip 描边）、UI-034/UI-036（过载红）

---

### UI-045 编辑页布局对齐剪映参考图 + 波形归一化并单（FIX-022 并入） | P2 | M | [done · 2026-11-07 验收]

> 来源：老板 2026-11-04 实机测 UI-044 后「这些布局也不对」拍板加单（轨道宽高/轨道头/clip 几何/标尺/播放头对齐 ardot mockup）；2026-11-07 验收 UI-044 现场老板发剪映三态图（初始→打一半→打满 +20dB）对照实机——「剪映可以把波纹打满，但不会顶到最顶部。我们往上抬的时候最底部不会往上走很多，会有很多很平的音频顶不上去。我需要剪映的设计」→ FIX-022 入池后老板「颜色OK 需求合并」并入本单为 R2。

**R1 布局（11-04~11-07 三轮：3d1ef67 → 9c0eeb7 MCP 读稿校准 → c10e826 clip 边距根因修复）**：列宽 88→96、行高 140→150、喇叭 18；clip 边距 25→10（占轨道 86%）、圆角 6、标签 chip 放大；标尺 22→36 刻度顶部向下、标签 12pt 居中；播放头手柄落空（UI-033 拍板维持）；drawClipSurface 二次 inset dy:8 移除（波形贴 clip 底）。

**R2 波形归一化（5afd86e，并入 FIX-022，取代 FIX-010 拍板 B 的编辑器显示层）**：`amp_norm = sample/clipPeakNorm × 0.90`——per-clip 峰值归一化（最大段恒到可用高 90%，打满不满顶）；音量线增益在归一化之上线性叠加（安静段明显上移）；越满幅溢出红语义不变（+20dB 整条近满格对齐剪映三态图）；粗/细/tile 三路径全改；纯显示层（播放 FIX-020 链/导出 ±1/录制态 FIX-018 方案 A 零影响）；Kit 层 WaveformAmplitudeMapper 口径不变（演进注记）。

**验收期三轮实机修复（老板逐图打回，同日闭环）**：
- **R2b（b111c0a）**：波形左侧整段实心满高——Phase1 快速桶每桶 1 点跳采漏响段 → 桶级基准低估 → 细路径帧级真峰值大面积钳满。修：`framePeakNorm`=per-buffer stride(1024) 帧级扫描缓存，粗/细两路基准统一。
- **R2c（ac2e6e0）**：波峰顶部多列平顶截断——framePeakCache 只按 buffer 键控，Phase1→Phase2 换桶不失效，低估基准沿用。修：缓存键补 allSamples.count；核对 fullHeight×0.9<maxAmp 排除 cap 钳制。
- **R2d（7f86742）**：静音段出现中等高度横线——isOverdriven 时静音列 1.5pt 基线下限也乘 clipGain（+12dB 膨胀 5 倍）。修：`amplify` 闭包对下限列（−60dBFS 门限下无信号）恒 1.5pt，剪映语言静音=空；信号列照常放大。

**交付与验收记录（2026-11-07）**：
- 验收：老板实机四轮迭代后「欧克 验收通过」
- master `74aa102` = merge loop/UI-045（worktree 终版 ac2e6e0）；合并态回归 build 14（@74aa102）/ SDK 148/148 / lite PASS
- 证据：`docs/证据/2026-11-07-UI045R2-波形归一化-交付证据.md`、`docs/证据/2026-11-04-UI045-编辑页布局对齐-交付证据.md`、战报 R19
- 关联：FIX-010（编辑器层被取代）、FIX-018（录制态不动）、FIX-022（并单闭环）、UI-041（逐列真峰值兼容）、UI-024（未来多 clip 各自归一前瞻）

---

### FIX-019 单轨场景移除 clip 选中态青绿边框 | P3 | S | [done · 2026-11-08 验收]

> 来源：老板 2026-10-30 编辑器截图（clip 被青绿圆角框框住）：「现在只有一个轨道，就不要选中态了吧。去掉这个边框绿色的」→ 11-05 需求审核开工。
> 演进（三折，最终确认删除）：R1 删除（088cb4b，11-05）→ 老板 11-07 看 worktree 版裁决回退（「不是我想要的」）→ 11-07 晚老板在正式版（有描边）实机发截图箭头指描边「这个箭头的这个边框删除」——**需求重启，确认删除对象正确** → R2 = cherry-pick R1 到最新 master（9c504fc，含 UI-043/044/045 全部已验收改动，worktree loop/FIX-019-r2）→ 11-08 老板「验收通过」。
> R2 改动：删 drawSelectionOverlay 的 clip 选中亮框层（青绿 1.5pt + 5% 白底），`isClipInteracted` 状态保留（交互逻辑引用不动），时间选区遮罩/播放头/音量线/波形零影响；三关卡 build 0 / SDK 148/148 / lite PASS。
> 验收：master `01145e7` = merge loop/FIX-019-r2；合并态回归 build 15（@01145e7）/ SDK 148/148 / lite PASS。
> 关联：UI-029（拍板 a 历史废除）、UI-036 细项 6（「选中青绿保持」同步废除）；选中态从此无描边（多 clip 场景未来若引入再议）。

---

### UI-046 编辑界面右侧加 DB METER 电平条 | P2 | S-M | [done · 2026-11-09 验收]

> 来源：老板 2026-11-08 截图（主界面 DB METER 实拍）+「编辑界面也需要右边的电平条，使用 ardot 核对下」；16:47 需求审核通过。执行分支 loop/UI-046（并行执行侧交付）。
> 设计正本：ardot「Loocap 主界面」电平表节点 43:37 直接复用——容器宽 64/标题 DB METER 9px #8A9096/刻度列 0~-48/双声道条宽 8 圆角 2 槽底 #22262C/填充垂直渐变 #F2BF40→#5CC7A8→#339985/L R 标签/运行态白色峰值短线。
> 实现：编辑态右侧挂电平条（LevelMeterCardView 规格复用）；电平源=播放链 tap 实时驱动 L/R（编辑态 isCaptureRunning=false，禁止复用录音回调链）；暂停/停止/播放结束一律回落槽底（老板拍板无冻结态）；单声道 R 跟随 L；贴右缘全高不与转写分栏抢宽。
> 验收标准全部达成：刻度/配色/字体与主界面一致（实机对照）；播放实时跳动、停止回落；主界面零回归；转写分栏拖拽零回归。
> 交付与验收：worktree 终版 `8b384cb`（含限域 lite 与证据 docs/证据/UI046-20261108/）；2026-11-09 老板实机「验收通过」；master = merge loop/UI-046，合并态 build 16（@8b384cb）/ SDK 148/148 / lite PASS（⚠️ 首轮合并态 lite FAIL 为环境问题——merge 前 kill 实例后未重启，AX 枚举 0 窗口；重启 App 复跑 PASS，非代码回归）。

---

### FIX-023 FILE 列表点击录音未切换到轨道编辑模式 | P1 | S-M | [done · 2026-11-10 验收]

> 来源：老板 2026-11-09 截图（红框=FILE 按钮）+「点击这个没有切换到轨道编辑模式」；同日「执行」口令=需求审核通过。执行分支 loop/FIX-023（Tab）。
> **定谳（R1，三疑点全闭环，UXEvents 硬证据）**：①「行视图累积 207/12」证伪——磁盘 Application Support/Recordings 实有 210 个 .arlock，207 行=210−3 解密跳过（后复测 210/210 全可读），列表与磁盘 1:1 忠实，前取证「~12 个」系数错目录（Documents/AudioRecordings 是 V1 .wav 旧仓）；②「点击不切换」两实机会话（1.1.15 七连点/1.1.16 完整会话）100% 触发 enter_editor，未复现；③实锤缺陷=FILE/RECORD 按钮上缘 6pt 布局死区（23:02 连续 2 次 miss 实录）。
> **老板验收拍板口径（R2，原疑点3 定案）**：「从录音切到 file，立马选中第一个，或者选中之前选中的那个录音」= FILE Tab 承担进编辑语义。
> **R3（老板验收反馈驱动，UXEvents 实锤双根因）**：①「重进不出来」——切回 RECORD 走裸 hideEditor 不清 MainVC.currentEditor，FILE 重进被同文件早退拦成 noop（seq61-94 连点 8 次全 noop）；②「卡 1.1s」——TabContainerView 每次切换 remove/add 内容视图触发 210 行全量重布局（click→tab_changed 恒 ~1.1s）。
> **实现（5 文件 +135/−20）**：TabBarHitRouteView 死区点击路由（R1）；FileList.load/scan 补 disk/skipped 口径 + enterEditor 静默早退留痕 enter_editor_denied/noop（R1）；FILE Tab 切入即选中（上次选中??首个）并交外层 enterEditor（R2）；Tab 内容常驻挂载+isHidden 翻转（滚动位置保留）、行选中高亮原地更新（行携 file 字段）、裸 hideEditor→exitEditor 正规退出+isInEditorMode 复核（R3）。
> 验收：2026-11-10 老板实机「验收通过」（R3 构建会话 C5953444：切入秒出、来回切正确、行点击瞬时）；master `2495de0` = merge loop/FIX-023（R1 1032035/R2 24da5ac/R3 cd76152）；SDK 148/148（worktree 态）；lite 未跑（独占资源让路，老板实机验收替代，非阻塞项）。
> 证据：docs/证据/2026-11-09-FIX023-定谳与交付结论.md；UXEvents 9D561945/C5953444 现存容器。

---

## UI-024 切割点快捷删除：一键删切割左边 / 删切割右边（剪映分割组合） | P2 | S | done ✅ 2026-11-15 老板交付验收

> **验收**：2026-11-15 老板「可以的 欧克，可以验收通过了」；master = merge loop/UI-024。
> **范围演进（2026-11-09 老板定）**：原单为 L 档「clip 级编辑迁移」（多段各自选中/拖动/独立裁剪，调研先行）。老板缩范围为 S 档基础能力：「当前版本只支持切割，然后删除切割左边的，或者删除切割右边的。类似这种基础能力就行了。」原 L 档 clip 级迁移愿景退为 backlog 注记（多 clip 需求真实出现时另起单）。
> 来源链：UI-023 交付降级回池（切分产出真两段 segments，但单 buffer 检视器无法分段操作）→ 本单给切分点配快捷删除。

**做什么（已交付）**：
1. 工具栏新增两枚动作：「删除切割点左侧」「删除切割点右侧」（图标=设计稿矢量真帧 ⋮[ / ]⋮）
2. 语义：删左 = DeleteSelectionCommand([0, split))；删右 = DeleteSelectionCommand([split, duration))——复用 UI-022 现成命令（undo/redo、FEAT-007 草稿链天然继承），零模型迁移
3. 可用性：无切分点两钮置灰；`handleSplit` 成功后点亮；删除后 splitPointTime 重置（切分线消失）；越界残线自愈清理
4. 归一化联动：删除后波形随新 buffer 重算（UI-045 R2 链路天然支持）

**交付三轮演进**：
- R1（11-14）：功能落地 + harness/lite 硬验证；图标先 SF Symbol（⌫/⌦）
- R2（11-15）：形态返工——ardot MCP 导出 9 枚设计帧；背景板根修（`IndustrialCompactIconButton.hasRestingBackground` 补 didSet，init 后设置不重绘的残留底板问题）；布局按稿重组（返回键移除，裁剪/标准化/淡入淡出工具栏退场、功能代码保留）
- R3（11-15）：以老板提供的 `编辑工具栏.svg` 矢量为唯一真相，Chrome 4x 渲染切图 → 72×72 模板 PNG 七枚直出；纠正 ardot 云端 Split 帧为旧版（C|Ɔ）而设计稿真形为 `][` 的偏差；删左/删右弃手绘走真帧
- R4（11-15）：图标放大——内容占比 74%→92%（老板「再大一点」）

**最终工具栏形态**：`↩ ↪ | ][ ⋮[ ]⋮ | 音波⊘ 🗑`（无返回键；裁剪/标准化/淡入淡出不在稿中，工具栏不显示）

**验收标准（全过）**：
- [x] 切一刀 → 删左边：左侧消失、时长=原 total−split（harness 9 断言 + afinfo 0.500000s + lite 精确帧数）
- [x] 删除后 undo/redo 全程可用，草稿恢复一致（lite draft_restored）
- [x] 无切分点置灰（lite split_delete_guard no-op）
- [x] build exit 0 / SDK 148/148 / lite 19 步全 PASS

**已知语义（有意为之）**：undo 不恢复切分线（视图状态不进命令栈，与「undo 切分不摘线」既有行为对称）。

**证据**：`docs/证据/2026-11-14-UI024-交付证据.md`；worktree loop/UI-024（R1 4634df6 / R2 922bf90 / R3 0e0c841 / R4 ad2cd95）。
**关联**：UI-022（DeleteSelectionCommand）、UI-023（splitPointTime）、UI-047（手柄盾牌化·缩范围后独立单）、FEAT-007（草稿链）、UI-045 R2（归一化）。

---

## UI-047 播放头手柄盾牌化（范围收敛） | P2 | S | done ✅ 2026-11-15 老板交付验收

> **验收**：2026-11-15 老板「OK 验收通过」（R2 实机确认）；master = merge loop/UI-047。
> 范围收敛（2026-11-15 老板缩范围）：原单三项（工具栏 icon 对齐 + 淡入淡出移除 + 手柄改形）只留**手柄改形**——「现在的工具栏 icon 已经 OK 了，但是要把播放头的手柄改成盾牌形状」。
> ⚠️ 本单推翻 UI-045/R19 的「手柄维持圆角矩形不改」判定（老板 11-15 明确推翻，实现侧不得引用旧结论）。

**交付（R1 adf616e + R2 ef48368）**：
- 编辑页 `PlayheadOverlayView`：圆角矩形 → 实心盾牌（方段 9×10 r2 + 三角，总高 14），竖线终点改尖端同轴衔接
- 录制窗 `WaveformView.drawStaticWaveform`：小手柄同步盾牌（描边空心风格延续）
- **R2 实机反馈三修**：① `drawX` 像素取整（浮点中心 1x 屏抗锯齿不对称，放大镜见三角偏 ~0.4px）② 三角底边=矩形宽（tipHalf 3→4.5，交界零台阶——原 6px 底在两侧各留 1.5px 台阶，老板「三角形和上面的没对齐/不是一个整体」实指）③ 竖线上探盾牌内 1.5px（尖端零宽点 fill 抗锯齿不足留亚像素断开，老板「小小的断开」）——编辑页+录制窗同步
- 分割点拖拽手柄（4×76 白条+3 握点，UI-049）同轮交付（master 394da09），与播放头盾牌同屏验收

**验收标准（全过）**：
- [x] 编辑页播放头盾牌形（方段+等宽三角整体收尖、无台阶），实机 12x 放大镜确认对齐
- [x] 录制窗小手柄同步盾牌形
- [x] clamp 不回归；三角尖与竖线零断开；深色底轮廓清晰
- [x] 合并态回归 build exit 0 / SDK 148/148 / lite PASS（worktree 态；合并态复跑见 merge 记录）

**证据**：`docs/证据/2026-11-15-UI047-播放头盾牌化-交付证据.md` + `UI047-离屏-*.png`（离屏 8x）；worktree loop/UI-047（R1 adf616e / R2 ef48368）。

## UI-049 编辑页音轨按新设计稿实现：波形留白 + clip 白色圆角边框 + 配色对齐 | P2 | S-M | done ✅ 2026-11-15 老板验收（样式）

> **验收**：2026-11-15 老板「好的，样式验收通过，后续再调整」；master = merge loop/UI-049。
> 来源：老板 2026-11-15 发「音轨.svg」（846×80 矢量）+口述「按照新的音轨来实现，波纹需要还需要注意波纹的留白空间等」。
> 素材：`docs/需求/参考图/音轨-20261115.svg` + 渲染 PNG；ardot MCP `batch_read 3:49` px 级设计树（已入单）。

**需求口径演化（四轮迭代，全部老板逐条纠正）**：
1. 初版误读「clip 白边框」→ 老板纠正「背景色无边框」+「波形距左边 2px 留白」（DOM 实锤 transform x=82=80+2）
2. 波形垂直布局：老板明确「不用改」（保持现状归一化打满）
3. 选中态形态：切割后可选中左/右段，「整个框起来」（整框，非 ⌐ 折线/非骑线臂）——白框 2px 厚骑段边界（设计稿渲染 4x 实测 2px）、圆角统一 2
4. 分割侧手柄条：4px 厚骑段边界全高、**顶部水平对齐且两角圆角 2px**、底部直角；3 个 2×2 握点（#222628）骑条中央间距 4——手柄边比其他边厚一倍（设计稿实测左右 4px vs 顶底 2px）
5. 波形双留白定稿：外侧边缘内缩 2px、分割侧紧贴手柄条（手柄 4px 正好占满两段各 2px 留白）

**实现（3 文件）**：`IndustrialDesignTokens`（clip 底不透明/音量线 #BFD8D6@55%/新增手柄·握点·选中框色）+ `EditorWaveformView`（waveRect 2px 内缩三路径/圆角 2 去描边/SplitSegment 段选择/整框+手柄绘制/旧虚线退役/mouseDown 选段+手柄热区吞点击）+ `EditorViewController`（handleSplit 默认选中左段/lite 断言）。

**验收标准（全过）**：
- [x] 波形距 clip 左右各 2px（放大截图比对）
- [x] clip 背景无描边、圆角 2、配色逐项一致
- [x] 切割后选中左/右段整框跟随、分割侧 4px 手柄条顶圆角 2 + 3 握点
- [x] build exit 0 / SDK 148/148 / lite 19 步全 PASS（split 断言含 selected=left）

**遗留（老板「后续再调整」口子）**：手柄拖拽行为（拖动重切）未做，仅视觉+热区；未切分时无选中框。

**证据**：`docs/证据/2026-11-15-UI049-交付证据.md`；worktree loop/UI-049（9340a4f/0c8fa4a/104ecc9 + 本收尾）。
**关联**：UI-045 R2（波形口径）、UI-029/FIX-019（描边去留史）、UI-048（选区柄去留）、FIX-024（静音视觉）、UI-047（播放头盾牌）。

## UI-048 编辑页去掉选区两侧的红/青绿粗竖线（Trim 柄 + 选区拖柄） | P3 | S | done ✅ 2026-11-15 老板验收

> **验收**：2026-11-15 老板「好的 验收通过，没有了」；master = merge loop/UI-048（e697227，代码 6366551）。
> 来源：老板 2026-11-15 截图（波形区两组「红粗线 + 青绿粗线」并排）+ 口述「这个鼠标拖动的效果，有一个红色和绿色的线条，去掉吧，这个没啥用」。同日二次发同款图「这个清理了」=需求审核通过，按方案 A 执行。

**根因（两层视觉叠画）**：
1. 青绿 4pt 短柄 = `drawSelectionHandles`（`EditorWaveformView.swift:831-859`）：选区两端拖柄，色 `editorHandle`=primary，高 60%、居中边界、带 3 条半透明抓手纹理
2. 红色 4pt 全高柄 = `drawTrimHandles`（同文件 `1375-1411`）：UI-020 B 稿 Trim 拖柄，色 `editorTrimHandle`=waveformAccent，画在边界**外侧 ±5px**（截图两线并排错开的成因）
3. 绘制入口 `draw(_:)` 原 497-498 行连调两者，选区常显

**实现（2 文件 +4/−85）**：两函数与调用点摘除；孤儿常量 `editorHandle` / `editorTrimHandle` / `editorHandleWidth` 清理。

**方案 A（只删视觉，功能零损失）**：14px 边界拖拽热区（`editorHandleHitZone`）与 `resizeLeftRight` 光标保留——选区边缘仍可拖拽微调；`drawSelectionOverlay` 的选区外压暗遮罩零改动（选区靠遮罩分界表达）。方案 B（连边界拖拽一起退役）未执行，如后续要需明示。

**自验与独立复测**：
- 自验（Loocap 执行侧）：build exit 0 / SDK 148:0 / lite 16 项 PASS / grep 零残留
- 独立复测（交付前另一会话按 LOOP-adapter §6 重跑，不采信自述数字）：build exit 0（仅 1 条预存 warning `halfHandle`，UI-049 遗留）/ SDK `Executed 148 tests, 0 failures`（`test_logs/sdk_test_UI048_recheck_20261115-190854.log`）/ lite RESULT: PASS 16 项 / `git merge-tree master loop/UI-048` 无冲突
- 合并态回归（merge e697227 后）：build exit 0 / SDK 148:0（`test_logs/sdk_test_UI048_merged_*.log`）/ lite 15 步 + 草稿恢复全 PASS（RESULT: PASS）

**验收时发现（另单跟进，不属本单）**：切割后选中段的白框四边统一 4px，与 UI-049 自身记录口径「白框 2px、仅分割侧手柄边 4px」不一致——归因 UI-049 的 `frame.lineWidth = splitHandleWidth * 2`（`EditorWaveformView.swift:1407`）一刀切，本单未触碰该函数。

**证据**：`test_logs/sdk_test_UI048_recheck_*.log`、`test_logs/sdk_test_UI048_merged_*.log`；worktree loop/UI-048（6366551）。
**关联**：UI-020（B 稿引入这两层）、UI-047（Fade 拖柄另撤）、FIX-019（选中描边已退役，本单延续减视觉噪音方向）、UI-049（白框口径来源）。

## UI-050 切割后选中段白框回设计稿（框 2px / 分割侧 4px / 圆角 2） | P2 | S | done ✅ 2026-11-16 老板验收

> **验收**：2026-11-16 老板「好的，这个验收通过」；master = merge loop/UI-050（81e19c1，代码 534e34c）。
> 来源：老板 2026-11-15 UI-048 交付验收时提问「但是是什么修改，导致选中框变粗了？」；入池后 11-16「是的，改」=需求审核通过。

**归因**：非 UI-048（只删两根彩色竖柄，选中框函数零改动）。UI-049（`9340a4f`）把切分点 1.5px 白虚线换成「选中段整框白描边」时写成 `frame.lineWidth = Self.splitHandleWidth * 2`，而 `splitHandleWidth = 4`（`:467`）→ **四边全 8px**（注释「4px」与常量自相矛盾）。

**关键认知修正**：设计稿是**两笔**——`72:43` 选中段 stroke `#F2F2F4` **2px** 圆角框（圆角 2）+ `74:15` **4×76** `#F2F3F4` 独立手柄条（圆角 左上0/右上2/右下2/左下0）骑在分割点。「分割侧比其他三边厚一倍」是 2px 框 + 4px 条叠出来的，不是整框加粗。

**实现（1 文件 +117/−9）**：
1. `frame.lineWidth`：`splitHandleWidth * 2`（8px）→ **2**
2. `r`：4 → **2**
3. 新增手柄条：`4 × clipRect.height` 骑 `splitX` 填充
4. 新增 `splitHandleBarPath(in:roundRight:radius:)`——靠段外一侧两角圆角 2、段内直角（贝塞尔 k=0.5523；非 flipped 视图视觉右上=(maxX,maxY)，选右段镜像）
5. `halfHandle` 转正为手柄条定位（消除 `never used` warning）
6. 握点改以 `splitX` 为轴（与 segRect 边界等价）

未动：切分逻辑、手柄热区口径（`splitHandleWidth/2 + 2`）、`splitX.rounded()` 像素对齐、握点尺寸间距、波形 2px 留白、clip 底色。

**三关卡**：worktree 态 build 0 / SDK 148:0 / lite PASS；**合并态回归**（merge 81e19c1 后）build exit 0 / SDK `Executed 148 tests, 0 failures` / lite `RESULT: PASS`（15 步 + UITest2 草稿恢复）。

**证据**：`docs/证据/2026-11-16-UI050-交付证据.md`；`test_logs/sdk_test_UI050_*.log`、`test_logs/sdk_test_UI050_merged_*.log`。
**关联**：UI-049（引入方）、UI-048（观感放大器，同日 done）、UI-045（轨道几何）。
