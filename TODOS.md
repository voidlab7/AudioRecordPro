# 需求队列（TODOS）— Loop 需求池

> **唯一状态真相**：单子/验收标准/状态/证据。开发方式唯一：Loop 协议——内核正本 `SKILL仓库/工程与运维/loop-engine/SKILL.md` + 本工程适配层 `docs/LOOP-adapter.md`；薄桩 `.codebuddy/rules/loop-protocol.md`。  
> 状态六态：todo / doing / self-verify / ready-for-review / blocked / done。  
> 老板只做三件事：**确定需求审核**（定义）、拍板（裁决）、**交付验收**（看证据）。  
> **两道关卡术语（2026-10-14 老板定，「签收」「签」「待签」一词废止，防与交付验收混淆）**：
> - **确定需求审核**：发生在**入库时**——需求台起草标准，老板确认「这个需求可以做」。通过即「需求已审」，**Loop 直接做，无二次开工确认**；未通过/未审的单不开工。状态词：`待需求审核` → `已审核`。
> - **交付验收**：发生在 **Loop 结束后**——老板验证成果（ready-for-review → done 的那次）。状态词：`待验收` → `done ✅ 已验收`。
> - **对老板提问必须带前缀** `【需求审核·还没开发】` / `【交付验收·已做完】`，不得单独说「签/要签吗」（loop-engine 内核 §六，2026-10-15）。
> - 两道关卡在一张单上先后各一次，**不得互相借用词汇**：说「审核」只指需求，说「验收」只指交付。历史记录里的旧词「签收/已签」按其时点自行对应（入库前=需求审核，done 时=交付验收），**不回改**。  
> **验收即归档**（2026-10-12 老板定，原名「签收即归档」）：单子交付验收当天，正文迁 `docs/归档/TODOS-done-YYYY-MM.md`，本池只留索引行——控制每次「重读池」的上下文成本。  
> **编号规范**：已移内核 `loop-engine/SKILL.md §十一`（TYPE-NNN 全局递增、入池查重、历史单不回改）。品牌：**Loocap｜路文**（2026-10-11 起，旧名 Tapture 见 `docs/产品/品牌更名-2026-10-11.md`，历史单不回改）。  
> **双会话分工**：入池权归需求台；执行侧状态上限 `ready-for-review`；小粒度精确编辑；写前重读；**单间必重读池**（2026-10-12 增，铁律 4）。

## 池速览（一行一单，签收/入池即更新此表）

| 单号         | 标题                                 | P  | 状态          | 备注                                     |
| ---------- | ---------------------------------- | -- | ----------- | -------------------------------------- |
| UI-046     | 编辑界面右侧加 DB METER 电平条（复用主界面电平表规格，播放时实时电平，暂停/停止回落） | P2 | done ✅ | 2026-11-09 老板交付验收；master = merge loop/UI-046（终版 8b384cb）；合并态 build 16 / SDK 148/148 / lite PASS；正文迁归档 TODOS-done-2026-11.md；worktree 待清 |
| UI-047     | 编辑工具栏形态对齐 ardot 设计（Play/Undo/Redo/Split/Trim/SilenceTrim/Normalize/Delete 图标全换）+ 淡入淡出入口与功能先移除 + 播放头手柄盾牌化（现椭圆） | P2 | 待需求审核 | 来源老板 2026-11-09 截图（工具栏绿框）+口述；ardot 已核对：图标帧 9 枚 24×24（3:312~3:337，节点名即语义）+参考图 27:1；手柄现状=圆角矩形 9×14 r3（PlayheadOverlayView.swift:87-128，UI-045 引入冲掉 UI-033 盾牌）；详情见活跃单 |
| FIX-023    | FILE 列表点击录音未切换到轨道编辑模式（行视图累积 207/12 实锤，复现路径待定谳） | P1 | ready-for-review | R1 定谳+死区路由交付后，老板 2026-11-10 验收拍板口径：**切到 FILE 立马选中首个/上次选中录音并开轨道编辑器**（原疑点3 定案）；R2 已交付（`24da5ac`，FILE Tab=编辑区语义）；worktree 构建已重启待老板复验；详情见活跃单 |
| REL-001    | 分发收款链路启动：Apple Dev 个人账号 + Paddle Individual + Payoneer | P0 | 待需求审核 | 老板拍板 2026-10-19：直售+Paddle+免费Pro买断；**护照是 Paddle 验证硬前置**；⚠️ 老板定：REL 系列先调研证实，功能完善优先 |
| INFRA-005  | 自进化循环机制 LoopBuddy MVP：观察→提案→分诊→执行→自测→交付→反哺的调度无关循环体；夜跑/手动/定时均只是触发方式 | P0 | done ✅ | 老板 2026-10-19 审核通过；R3 轮（10-25）七步真实跑通，观察 6/6 源 → 2 提案全 A 类零扩权 → FIX-013 + build TCC 修复双交付；**2026-10-25 21:46 老板会话内「验收」闭环**；战报 docs/LoopBuddy/R3-2026-10-25-战报.md |
| INFRA-006  | UI 自验 lite 通道：触发器 uitest 位 + App 内脚本化命令序列 + 外部 UXEvents 断言脚本 | P1 | done ✅ | 10-24 老板交付验收（merge 980cacf）；验收现场复跑 6/6 PASS，AX 18 按钮可达；即 INFRA-005 自测步正式入口 |
| FIX-013    | Loocap master 二进制启动 ~17s 可复现 SIGSEGV（10-22 晚 ×3） | P1 | done ✅ | R3 轮（10-25）符号化实锤同根因（loadAudio UAF，修复实体=INFRA-006）；复测 3/3 零崩溃；**2026-10-25 验收** merge 3c3bac0；证据 docs/证据/2026-10-25-FIX013-符号化与复测结论.md |
| INFRA-007  | LoopBuddy 触发通道：14:30 自动化沙箱无 shell，观察 6 源缺 3、执行步不可达、心跳 fail（停摆 96h+） | P1 | 待需求审核 | R2 实证：同循环体两触发器能力不对等（R1 手动会话 5/6 源 vs 本自动化 2/6 源）；B 类：通道形态需老板拍板（自动化接 shell 执行器 / 执行轮改有 shell 会话跑 / 本自动化定格为只读巡逻） |
| INFRA-008  | LoopBuddy 并发互斥：多会话/多轮同刻执行无保护（worktree 双占用/独占资源互踩/池双写） | P1 | 待需求审核 | R4 轮（10-26 23:08）实证：本会话观察步期间另一并发会话同刻在 `.worktrees/UI-028` 跑 swift-test；本轮 UI-028 靠执行侧自律让路，非机制保证；B 类：互斥形态需老板拍板（lockfile / 调度约定 / 仅检测告警） |
| INFRA-009  | lite 通道去蜂鸣：移除测试音外放（440Hz afplay 对断言链无判定作用，老板 10-26 反馈难受） | P3 | done ✅ | 2026-10-26 老板交付验收（merge fcd9128）：删 440Hz 蜂鸣 → 声源查找链 env→婚礼音乐→Downloads→琶音兜底；合并态回归 build 0 / SDK 89/89 / lite 6/6 |
| REL-002    | i18n R1：基建 + TCC 权限文案（审核红线）+ CFBundleDisplayName | P0 | done ✅ | 2026-10-27 老板交付验收（merge e6b7c74）；正文迁归档；解锁 REL-003 |
| REL-003    | i18n R2：全量字符串迁移（en base / zh-Hans lproj） | P0 | done ✅ | 2026-10-27 老板交付验收（merge 941abaf）；正文迁归档；i18n 两期闭环，海外审核红线解除 |
| REL-004    | 官网英文落地页 + 定价（免费/Pro $29 首发 $19）+ 三政策页 + Paddle checkout | P0 | 待需求审核 | 三政策页（条款/隐私/退款）是 Paddle 网站审核前置，**先于 REL-001 的 Paddle 提交** |
| FEAT-006   | 本地优先隐私定位：转写全离线取证 + 「音频不出设备、不训练」承诺落地（取证+文案层） | P2 | 待需求审核 | 来源 MicroRadar 2026-10-23（reddit r/software 无 AI 转写需求，dc:reddit:1xamt7c）；与 REL-004 FAQ/隐私政策、FEAT-005 whisper 路线联动，不改转写代码 |
| UI-018     | 编辑页整体重设计：调研+两套设计稿（只出设计，不改代码） | P2 | done ✅ | **老板已拍板方案 B（轨道主导）**；设计稿+8 状态 PNG 进 git（be73879，10-17） |
| UI-019     | 编辑页重设计 R1：布局骨架（三段式 + 轨道头 88 + 转写分栏可拖拽） | P1 | done ✅ | 10-17 老板交付验收（merge a49d925）；真机拖拽/折叠留日常观察 |
| UI-020     | 编辑页重设计 R2：Clip 上下文工具条 + 选区读数可键入 + Trim 柄 | P2 | done ✅ | 10-17 老板交付验收（merge a53d5d1）；删除/切分缺口已拆 UI-022/UI-023 |
| UI-021     | 编辑页重设计 R3：转写联动（点句跳转 / 逐词高亮 / 搜索定位） | P2 | done ✅ | 10-18 老板交付验收（merge 053709d）；点句/搜索键入等交互留日常观察；正文迁归档 |
| FIX-009    | 录音态波形：按时间聚合+单源喂入（条间空隙根治，兼 UI-014 真根因） | P1 | done ✅ | 10-17 老板交付验收（merge 261d4a5）；临时探针拆除归 FIX-011 |
| FIX-010    | 两态波形幅度映射统一为全局线性（老板选 B；头部杂音不再强调可见） | P2 | done ✅ | 10-17 老板交付验收（merge 0e6d5ae）；running max 只增不减为 B 方案固有特性 |
| FIX-011    | 拆除 FIX009Probe 临时探针（Kit/Utils 4 打点）        | P3 | done ✅ | 10-17 老板交付验收（merge 0e6d5ae）；全仓零残留 |
| UI-022     | 删除选区命令 DeleteSelectionCommand（含 undo）+ 工具条删除按钮解除置灰 | P3 | done ✅ | 10-18 老板交付验收（merge fb0894e）；12 断言 + afinfo 1.0s；顺带抓修逆向区间 Range 崩溃 |
| UI-023     | SplitAudioClipCommand WIP 桩转正（真 clip 拆分，P0 编辑器遗留） | P2 | done ✅ | 10-18 老板交付验收（merge 827b810）；口径 A 样本级真拆分，23 断言 + afinfo 两段各 1.000000s；clip 级独立裁剪降级回池 UI-024 |
| UI-024     | 切割点快捷删除：一键「删切割左边」/「删切割右边」（剪映分割组合，老板 11-09 缩范围定基础能力即可） | P2 | todo（待需求审核）| 2026-11-09 老板缩范围：不需要完整 clip 级迁移，切割+删左/删右基础能力即可（发剪映分割组合图标三枚）；技术口径=selection [0,split]/[split,duration] 复用 DeleteSelectionCommand（UI-022 现成，undo 继承）；S 档；原 L 档 clip 级迁移愿景退为 backlog 注记（另起单再议） |
| UI-025     | 波纹样式重设计：颜色+形状对标参考图（青绿实心镜像剪影） | P2 | done ✅ | 2026-10-27 老板交付验收（merge a2b934b：剪影+明度分层；strip 柱状注记已接受）；R2（10-25 深夜，老板对比图打回柱状→回改剪影）：编辑页 3 路径+录制窗 2 处共 5 点包络化 + WaveformEnvelopeRenderer 共用件（填充+平滑），配色 #75BFB8/#84CFC7 拍板保留；build 0 / SDK 89/89 / lite 6/6；⚠️ 本环境截屏 TCC 缺→形态对照并入验收实机看（判据在证据文档）；录制中 strip 条带保持柱状待定夺；证据 docs/证据/2026-10-25-UI025-R2-实心镜像剪影-硬验证.md；worktree loop/UI-025 67a547e |
| UI-026     | 编辑工具栏照抄剪映风格重构：无边框线性图标+hover 效果+分组分隔线+去保存按钮 | P2 | done ✅ | 2026-10-30 老板随批交付验收（随 UI-036 统一验收，10-29 定不单独验收）；R13 轮交付；正文迁归档；⚠️ save()/finalizeEdit 覆盖原文件链路拆除归 FEAT-007 |老板 2026-10-25 下发双截图 + 10-27 补充无边框 hover；**10-27 需求审核通过（「一起过审核」）**；工具集合已按 UI-028 定稿（6 动作在顶栏）；「保存」按钮无用去除 | R13 轮（10-29 凌晨）交付：save 全链清零、按钮组件加剪映风开关（默认关）、工具分组[裁剪 切分 删除|静音裁剪 标准化 淡入淡出]+组间分隔线、选中=青绿着色；修复 sep3 漏 addSubview 崩溃（crash 栈实锤）；build 0 / SDK 92/92 / lite PASS（修复前 2 连 crash）；⚠️ 形态对照（无框/hover/分组/激活色）并入验收实机看；worktree loop/UI-026 e4f133f |
| UI-027     | 麦克风选择区重构方案 A：开关行+行内选择器去重（设备名 3 次→1 次，✓ 替 radio，大面积绿底退出） | P2 | done ✅ | 2026-10-26 老板交付验收（merge 2068edb）：标准开关行+设备名去重+✓列+分隔线+空态；合并态回归 build 0 / SDK 89/89 / lite 6/6；形态像素对照实机日常观察 |
| UI-028     | 移除浮动上下文工具条（裁剪/切分/静音裁剪/标准化/淡入淡出/删除），6 动作并入顶部工具栏 | P1 | done ✅ | 2026-10-26 老板交付验收（merge e98a572）：浮动条删除、split/delete 并入顶栏（R5 独立复测全绿）；「切分/切割统一」=入口统一（剪刀≠切分均保留）；顶栏形态实机日常观察 |
| UI-029     | clip 描边默认移除：编辑器 clip 不默认画青绿选中框 | P2 | done ✅ | 2026-10-27 老板交付验收（merge 见 git log）：默认无框/点击出描边/重进重置，实机过；worktree 已清 |
| UI-030     | 播放头剪映化：红线+底部三角 → 白色细线+顶部 U 形手柄 | P2 | done ✅ | 2026-10-27 老板交付验收（merge 2514ff3，预览版实机连看 030+031）；正文迁归档 |
| UI-031     | 轨道头重构：去橙色卡片、波形图标绿色化、静音改喇叭图标（去 M）、删 S、音量保留 | P2 | done ✅ | 2026-10-27 老板交付验收（merge e4ba777）；正文迁归档；TrackPanelView（旧面板 M/S）留观另开单 |
| UI-032     | 打开音频后轨道带垂直居中于轨道区（对标剪映，不贴顶） | P3 | done ✅ | 2026-10-29 老板交付验收（merge 156cee3）；合并态回归 build 0 / SDK 92/92 / lite PASS |
| UI-033     | 播放头手柄形态迭代：U 形 → 盾牌形（正方形+下尖三角） | P3 | done ✅ | 2026-10-29 老板交付验收（merge 914371a）；合并态回归 build 0 / SDK 92/92 / lite PASS |
| UI-034     | 剪映式音量包络：波形单边显示+上缘音量线拖拽调增益+高度实时跟随+过载变色；轨道头滑条移除 | P2 | done ✅ | 2026-10-30 老板随批交付验收（随 UI-036）；R14 轮交付 + R15b-i 验收期演进（溢出段红/删圆点/删暗轮廓/dB 气泡/橙高亮/0dB 水位 38%/+20dB 量程）；正文迁归档 |「波纹只显示 1 半，音量调节线就在上面……我觉得非常好！这个体验」；**10-27 需求审核通过，拍板 a（导出不应用增益，仅播放预览+界面可视化，导出应用另开单）**；R14 轮（10-29 凌晨）三轮一次交付：单边渲染（三路径+fillUpward 共用件）、音量线+拖拽圆点随播放头（热区圆点±14/线±8）、暗轮廓层（gain≠100% 原始包络 alpha 0.30）、过载变色（>100% 切 #FF6B4A）、播放联动（didChangeGain→playerNode.volume）、轨道头滑条全链拆除（VolumeSliderView 类/delegate/onTrackVolumeChange/Track.volume，静音喇叭保留）；build 0 / SDK 92/92 / lite 6/6（App 内 7/7）；⚠️ 形态对照（单边/暗轮廓/拖拽/过载色）并入验收实机看（截屏 TCC 缺）；⚠️ gain>100% 播放不增响（playerNode 钳 1.0+拍板 a）；undo 未纳入（gain 非 buffer 变换，EditCommand 是 buffer 协议）；worktree loop/UI-034 94a83f1 |
| UI-035     | 移除波形底部操作引导文字（drawGuideText） | P3 | done ✅ | 2026-10-29 老板交付验收（merge 8a10125）；合并态回归 build 0 / SDK 92/92 / lite PASS |
| UI-036     | 轨道设计再优化（参考剪映）+承接 UI-026/034：轨道头只留静音喇叭+去截断文字+轨道边框+过载仅顶部变红+工具栏剪映风随单对照 | P2 | done ✅ | 2026-10-30 老板交付验收（随批吸收 026+034，merge 见 git log「验收 UI-036」）；R15 交付 + R15b-i 八轮实机返工（溢出段红/删圆点删暗轮廓/右端截断映射修复/dB 气泡/橙高亮/0dB 水位 38%/+20dB/基线对齐边框）；合并态回归 build 0 / SDK 92/92 / lite PASS；正文迁归档；遗留小项：轨道头编号/电平条去留未裁决（不阻塞，随时 S 级微调） |
| UI-038     | 录制态灰色默认线与绿色点行不重合（看起来两条线）：对齐为同一条线，保持「灰→变绿→起波纹」 | P2 | done ✅ | 2026-10-30 老板交付验收（「验收通过，解决了跳变问题」；merge 见 git log「验收 UI-038」，worktree loop/UI-038 200268b）；R1 轮：centerlineY 单一基准 + 方案②录制中虚线让位；R2 轮（验收反馈「点击录制会闪一下灰线才变绿」）：根因=三处门控挂「已有波形数据」、首条数据要等引擎启动数百 ms，修法=条带层常显满宽静音点行 +灰虚线让位去 isEmpty 门控，点击瞬间整条变绿、从右往左推进——老板认可该交互（「什么都没有，直接就是绿色的线过来」）；合并态回归 build 0 / SDK 105/105 / lite PASS；正文迁归档 |
| REL-006    | 商店对齐：砍 ffmpeg 导出链（导出面收敛 WAV/M4A，bundle −77MB） | P1 | done ✅ | 老板 2026-11-04 需求审核+实机验收同日闭环（四格式 afinfo 校验通过）；master 51ca9c9 = merge loop/REL-006（49b4b89）；FLAC 保留走 CoreAudio 原生；正文迁归档 TODOS-done-2026-11.md；合并态 build 0/SDK 148/148/bundle 5.6M 唯一可执行文件=主二进制 |
| UI-045     | 编辑页布局对齐剪映参考图 + 波形归一化并单（FIX-022）：轨道头/行高/clip 几何/标尺 + 波形打满不满顶/增益叠加 | P2 | done ✅ | 2026-11-07 老板交付验收（「欧克 验收通过」，含 R2b/c/d 三轮实机修复同日闭环）；master `74aa102` = merge loop/UI-045（终版 ac2e6e0）；合并态回归 build 14 / SDK 148/148 / lite PASS；正文迁归档 TODOS-done-2026-11.md；worktree 待清 |
| UI-044     | 编辑页配色对齐剪映参考图：菜单/轨道头/轨道颜色/电平背景/波纹颜色（波纹形态不动） | P2 | done ✅ | 2026-11-07 老板交付验收（「颜色OK」，随 FIX-022 波形反馈同场）；master `7651bf3` = merge loop/UI-044（终版 c0f4ac1 含 R2 clip 底色半透明微调）；合并态回归 build 13 / SDK 148/148 / lite PASS；正文迁归档 TODOS-done-2026-11.md；worktree 已清 |
| UI-039     | 编辑器空格键播放/暂停切换（toggle；输入框聚焦不误触） | P2 | done ✅ | 2026-10-31 老板交付验收（「验收通过」）；master 578610d（worktree loop/UI-039 d61ffbf cherry-pick）；R1 轮交付：局部事件监视器方案（keyDown 链无焦点保障=旧 R10 实锤不可靠）+ SpaceKeyPolicy 三态纯函数（Kit 单测 6 例，显式位判定固化 R10 坑1 回归）+ 初始焦点收归 + lite 第 14 步 space_toggle 六断言（真窗口文本焦点隔离闭环 R10 遗留实机项）；R1→R3 排障：isKeyWindow 上移监视器层（跑批主窗口非 key 属常态）；build 0/SDK 133/133/lite 14/14；正文迁归档 |
| UI-040     | 主界面空格键开始/停止录音（对标剪映「Press record or hit Space」；输入框聚焦不误触） | P2 | done ✅ | 2026-10-31 老板交付验收（「可以 merge」；merge 723da5d，worktree loop/UI-040 99f082e）；R1 轮交付：MainWindowView keyDown 链（编辑态守卫/isARepeat 吞/修饰键全无）+toggleRecordingFromMenu 同入口+焦点抢/恢复（编辑器返回可空格再录）+lite space_record 步骤（mock 态零产物）；与并行合入的 UI-039 监视器方案冲突合流，合并态回归 build 0 / SDK 133/133 / lite PASS（双空格链路共存实测无冲突）；文案未加常驻提示（保守档，随时 S 级微调）；正文迁归档 |
| FIX-019    | 单轨场景移除 clip 选中态青绿边框（选中描边整体退役） | P3 | done ✅ | 2026-11-08 老板交付验收（「好的，验收通过」；11-07 一度回退后同日重启、11-08 实机确认）；master `01145e7` = merge loop/FIX-019-r2；合并态回归 build 15 / SDK 148/148 / lite PASS；正文迁归档 TODOS-done-2026-11.md；worktree 待清 |
| UI-037     | 编辑页时间标尺贴轨道区顶部 + 播放头从标尺顶贯穿到轨道区底部（轨道带仍居中） | P2 | done ✅ | 2026-10-30 老板交付验收（merge 712d952，worktree loop/UI-037 7d0387a）；R1 轮一次过：标尺贴顶/播放头贯穿全高/轨道带居中/空白区 seek 实机全过；build 0 / SDK 93/93 / lite 7/7（含 seek_align 往返零误差）；正文迁归档 |
| FEAT-007   | 非破坏编辑模型（剪映式）：原始录音永不覆盖+草稿自动保存+撤销全程+导出=渲染编辑结果 | P1 | done ✅ | 2026-10-30 老板交付验收（「不太好验，直接就验收通过」；merge c00aa5f，worktree loop/FEAT-007 9c7ea82）；R16 轮交付：finalizeEdit/save 覆盖链路物理删除、草稿=命令栈 JSON 随编辑自动落盘+重开重放恢复（防双放）、导出=原始+草稿渲染（增益默认进导出）；合并态回归 build 0 / SDK 105/105 / lite 11 步全 PASS（草稿三断言+UI-037 seek_align 合并态合计）+ UITest2 draft_restored 219648==219648；⚠️ 验收期两肉眼项（重开 App 恢复/真机导出时长）老板免验，逻辑由 EditDraftTests 单测+lite 硬断言承载；正文迁归档 |
| FIX-020    | 编辑器拖音量线后播放声音大小无变化：新一轮播放不应用当前增益（playerNode 重建回默认 1.0）+ 升益 >0dB 被 playerNode.volume 钳 1.0 + clipGain 内部上限 2.0 与 UI +20dB 标尺不一致 | P1 | done ✅ | 2026-10-31 老板交付验收（「验收通过」）；master fa93ded（worktree loop/FIX-020 fe085be cherry-pick）；需求审核=老板 10-31「开始修复」（反馈 2026-10-30）；三因修复交付（回放链 EQ globalGain 化+建链即应用+GainScale 单一来源，playerNode.volume 双路径全删）；build 0/SDK 119/119/lite 12/12；⚠️ macOS 26 SDK 移除 AVAudioUnitDynamicsProcessor，过载走需求单备选「接受削波」与导出 ±1 同口径（限幅器组件仍在、async 预热可做后续单）；worktree loop/FIX-020 fe085be；证据 docs/证据/2026-10-31-FIX020-回放增益三因修复-硬验证.md；正文迁归档 |
| UI-041     | 编辑器波形逐列真峰值渲染（分辨率随缩放）：安静区放大呈自然波纹（对照剪映），替代预降采样桶复制的死平带 | P2 | done ✅ | 2026-10-31 老板交付验收（「符合预期。验收通过」）；master f1e556e（worktree loop/UI-041 0d5358c cherry-pick）；R1 轮一次过：Kit WaveformViewportPeaks（判定+逐列真峰值+stride 护栏+门限保留，单测 8 例）+ View 持 buffer/视口缓存/放大态分流（精细层不平滑保留波纹）；三关卡 build 0 / SDK 127/127（+8）/ lite 13/13（fine_peaks 真实录音 peak_range=0.138）；正文迁归档 |
| FIX-021    | 麦克风混录三连缺：①mic 混入在峰值回调之后——波形/DB表/无效守卫永远只看到系统侧峰值，mic 声音进文件但不进任何 UI/守卫 ②录音中切麦克风设备不生效（AUHAL 拒换设备，UI 无提示） ③失效聚合设备（历史会话残留 #376234/#60274）可被选中且静默降级 | P1 | done ✅ | 2026-11-02 老板交付验收（「验收通过」；master 73d5b3e = merge loop/FIX-021，worktree db4aa19）；需求审核=老板 10-31 复测催修放行+拍板「切麦=生效」；R17 轮三因全修（电平取样与写盘同源/录音中切麦重建注入引擎/列表过滤 Tap 聚合+死设备）；build 0/SDK 111/111（+6）/lite 验收期补跑后老板实机过；证据 docs/证据/2026-10-31-FIX021-交付证据.md；战报 docs/LoopBuddy/R17-FIX021-2026-10-31-战报.md（与 UI-039 同日 R17 撞名分立）；正文迁归档（TODOS-done-2026-11.md） |
| FIX-022    | 编辑器波形显示归一化对齐剪映：per-clip 峰值归一（波纹可打满但不顶最顶部）+ 音量线增益叠加上涨 | P1 | done ✅（随 UI-045） | 2026-11-07 老板「颜色OK 需求合并」并入 UI-045 R2 实现随单验收闭环（含 R2b/c/d 三轮实机修复）；master `74aa102`；正文见归档 UI-045 节；**取代 FIX-010 拍板 B 的「全局线性固定满刻度」**（仅编辑器显示层） |
| UI-042     | 拖动窗口边框时轨道与时间标尺不重排（时间-像素映射锁定，对标剪映） | P2 | done ✅ | 2026-11-01 老板交付验收（「验收通过」；master 807467d = merge loop/UI-042）；R1 轮交付 + R2-R4 验收期演进（冻结首列实证/lite 真实窗口 resize/滚动条对齐内容区/轨道头列整体布局块）；合并态回归 build 0 / SDK 142/142 / lite 15/15（合并态 lite 待 App 空闲补跑，worktree 终版 15/15）；正文迁归档（TODOS-done-2026-11.md）；遗留小项：留白态（拖宽超全显）zoomLevel<1 的显示钳制已做，无未决项 |
| UI-043     | 麦克风选择器改设备勾选列表：开关/分组头全退役，勾选即开关（R1 去伪行 → R2 checkbox 列表 → R3 去开关 → R4 去分组头） | P2 | done ✅ | 2026-11-07 老板交付验收（「好的，审核通过」）；master `ad4e9c3` = merge loop/UI-043（终版 dfd350e）；合并态回归 build 12 / SDK 148/148 / lite PASS；正文迁归档 TODOS-done-2026-11.md；worktree 待清 |
| REL-005    | i18n R3：主界面漏网站点收尾（中英混排修复，语言全量跟随系统） | P1 | done ✅ | 2026-10-30 老板实机交付验收（merge 03d44e6）；11 处接线+en 字典 5 条，实机全中文；i18n 三期（R1+R2+R3）闭环；正文迁归档 |
| FIX-018    | 录音态波纹电平高度不稳定：突发大声后 running max 抬高并回溯重映射，前面已画出的条整体变矮，用户看到的整体电平标尺中途改变 | P2 | done ✅ | 2026-10-30 老板交付验收（merge 030b229，方案A固定满刻度）；SDK 93/93 / lite 6/6 / build 0；实拍对照留老板实机（截屏 TCC 缺）；正文迁归档 |
| FIX-017    | 录制中可改源：侧边栏未锁，录制开始后点选应用只改 selectedPIDs 不影响正在跑的管线，用户以为在录 A 实际录 B | P1 | done ✅ | 2026-11-04 老板交付验收（「验收通过」；master 32b3562 = merge(FIX-017)；worktree loop/FIX-017 be90171）；范围仅①锁源；证据 docs/证据/2026-11-04-FIX017-录制中锁源-交付证据.md；正文迁归档 TODOS-done-2026-11.md |
| FIX-016    | 静默进程 Tap 聚合设备 IO 不运转：tap/聚合设备/IOProc 全部成功，但被 tap 进程不出声时 0 回调，落盘 0 帧 | P0 | done ✅ | 2026-10-28 23:00 老板实机验收（22:56:57 起录，静默环境 IO 持续运转，2 分钟 2 万+ 回调）；⚠️ 本次实录走的是 systemMixdown 且麦克风关（开录后 1.5s 才选 TM，即 FIX-017），TM 进程源+麦克风混录组合留日常观察。根因（CLI 最小复现 /tmp/taprepro.swift 实证）：聚合设备 TapAutoStart=true 时只在被 tap 进程「正在输出」时跑 IO——腾讯会议/微信 tap 3s 0 回调 isRunning=0，正在出声的 afplay 86 回调/s；改 false 后静默进程同样 86 回调/s。下午能录=TM 恰好在出声。修复 AggregateDeviceManager.swift 描述 TapAutoStart→false + 删运行时设回 1 的死代码；App 静默环境 5s 自检写入 224256 帧=5.085s（修前同环境 0 帧）；进程源实机待老板复测；SilentOutputKeepAlive.retarget 无调用方待清理 |
| FIX-015    | 麦克风混录 unit 路径首帧崩溃：环惰性初始化条件永假（micMaxRingSize 默认 192000≠0）致写空数组 EXC_BREAKPOINT | P0 | done ✅ | 2026-10-28 老板实测崩溃（Thread16 IO 线程，选择非默认麦克风+开「同时录入麦克风」）；修复 CoreAudioProcessTapRecorder.swift:114 条件改「容量≠环长重建」+sampleRate≤0 丢帧守卫；⚠️ 回归测试债：环逻辑 5 属性+共享锁内嵌私有闭包，抽 MicSampleRing 类型后才可单测，回池排期 |
| FIX-014    | uitest 自验豁免 BUG-1 峰值拦截：深夜/系统静音下外放声源不可达，lite 连挂 4 次 | P1 | done ✅ | 2026-10-27 老板交付验收（merge 6e8c33f）：uitest 自验豁免 BUG-1 峰值拦截；同环境 4 连挂→lite 6/6 PASS；静音断链根治；正文见战报 docs/LoopBuddy/R7-2026-10-27-战报.md |
| FIX-012    | 实时转写落盘竞态：finishAndCollect 完成晚于加密管线读 collectedTranscript，live 文稿经常丢 | P1 | done ✅ | 10-18 老板交付验收（merge 2509ffc）；双向握手（管线登记落点+finish 后到触发）；硬验证 79ms 竞态救回（via=handshake），证据 docs/证据/2026-10-17-FIX012-握手落盘硬验证.md |
| FEAT-005   | 转写词级时间戳（逐词高亮前置）——引擎升级或自定义对齐 | P3 | todo（待需求审核）| UI-021 限制回池（TranscriptSegment 仅 start/end，Apple audioTimeRange 粒度不够逐词）；L 档，涉及转写引擎 |
| UI-017     | 麦克风选择器下拉箭头不明显                         | P3 | done ✅ | 10-17 老板交付验收（merge 7cdec2f）；hover/展开留日常观察 |
| LOOP-05    | XCUITest 11 个失败修复 ≡INFRA-001       | P1 | **blocked** | 10-20 诊断锁死系统层（Runner 沙盒初始化陷阱 + containermanagerd 僵死 3 实例，等重启验证）；80% 覆盖已由 INFRA-006 lite 通道补位，本单降级为深度回归补齐 |
| FIX-008    | 录音态波形动画卡顿（连续平移+右端冒头 R2）      | P2 | done ✅ | 10-17 老板交付验收（merge 409993b）；真实速度重核归 FIX-009 |
| LOOP-08    | 录音准备态与实时采集态视觉分离 ≡UI-002            | P1 | done ✅ | 10-17 老板交付验收；细项留日常观察                          |
| FIX-006    | 开麦混录说话无电平（原「QQ音乐电平」误报口径）      | P2 | done ✅ | 10-13 12:12 签收                              |
| UI-014     | 录音态波形滚动降速（两轮返工后全量回退）              | P3 | reverted     | 10-13 16:19 老板裁决：**先不做**（需求取消）   |
| FEAT-004R2 | 麦克风按所选设备采集（自建 AUHAL unit）              | P2 | done ✅ | 10-13 15:17 签收（≥2设备对质留老板外接）        |
| FEAT-004   | 麦克风设备探测与选择 R1                              | P2 | done ✅ | 10-13 15:17 签收（≥2设备对质留老板外接）        |
| INFRA-004  | 改名残留：PRODUCT_NAME/进程名→Loocap                | P1 | done ✅ | 10-13 15:17 签收（TCC 免重授权实证）            |
| FEAT-003   | 下掉实时翻译浮窗（代码留开关）                        | P1 | done ✅ | 10-13 15:17 签收                              |
| FIX-007    | 录音中开麦开关录不进麦克风声音                     | P1 | done ✅ | 10-13 15:17 签收（动态注入修复）                |
| FIX-005    | 拖动窗口右缘出现漂移白条                        | P2 | done ✅ | 10-13 11:45 签收（真实拖动手感复验通过）           |
| UI-012     | 网格铺满整个画布、与底部面板间零空隙                | P2 | done ✅ | 10-13 11:45 签收                              |
| UI-011     | DB METER 标签字体优化（B 仪表标准式）              | P3 | done ✅ | 10-13 11:45 签收                              |
| FIX-004    | 录音中无实时波形（含源指示小补）          | P1 | done ✅ | 10-13 11:32 签收                              |
| UI-010     | 录音态波形改绿色圆头竖条风格                | P2 | done ✅ | 10-13 11:32 签收（R1 留白收窄并入）        |
| INFRA-003  | App 更名 Loocap（Bundle ID 迁移）           | P1 | done ✅ | 10-13 11:32 签收（重新授权+录音终验通过）  |
| FEAT-002   | 导出 txt（实时翻译砍掉）                      | P1 | done ✅ | 10-13 10:34 签收                              |
| UI-009     | Dock 图标观感偏小——可见边界调大        | P2 | done ✅ | 10-13 10:34 签收                          |
| LOOP-01~04 | 测试盘点 / localized 断裂 / 计时器脱节 / 单测卡死 | P0 | done ✅      | 09-20/21 签收                            |
| LOOP-06    | localized %@ 残留清理 ≡FIX-001         | P0 | done ✅      | 10-11 签收                               |
| LOOP-07    | 待录制界面隐藏时间刻度 ≡UI-001                | P2 | done ✅      | 10-11 签收                               |
| FIX-002    | EditorStatusBar 裸 Int 崩溃           | P0 | done ✅      | 10-11 真机签收                             |
| FIX-003    | 点击波形选点播放从头开始                       | P1 | done ✅      | 10-11 签收                               |
| UI-003     | 主界面视觉重构（Stitch v2）                 | P1 | done ✅      | 10-12 13:15 签收                         |
| UI-004     | 侧栏初始化宽度 260pt                      | P2 | done ✅      | 10-12 13:15 签收                         |
| UI-005     | 红钮画布视觉居中                           | P2 | done ✅      | 10-12 13:15 签收                         |
| FEAT-001   | 语音转文字（双引擎+导出 MD）                   | P1 | done ✅      | 10-11 16:12 签收                         |
| INFRA-002  | 稳定开发签名（LoocapDev 证书）               | P1 | done ✅      | 10-12 13:54 签收                         |

> done 单正文全部在 `docs/归档/TODOS-done-2026-10.md`；更早 backlog 在 `docs/归档/TODOS-archive-20260920.md`（捡回规则：补验收标准回池，P0 > P1 > P2）。

---

## 活跃单

### UI-046 编辑界面右侧加 DB METER 电平条 | P2 | [done ✅ 2026-11-09 老板交付验收 → 正文见 `docs/归档/TODOS-done-2026-11.md`]

---

### UI-047 编辑工具栏形态对齐 ardot 设计 + 淡入淡出先移除 + 播放头手柄盾牌化 | P2 | M | [待需求审核]

> 需求审核记录：**待老板审核**（2026-11-09 入池）。
> 来源：老板 2026-11-09 截图（编辑工具栏，绿框标注）+ 口述「工具栏变成这个形式。注意 UI，可以使用连接器 ardot」「淡入淡出的入口可以先去掉，淡入淡出的功能先去掉」「这个指针箭头也要改成像盾牌形状的，不是现在的一个椭圆」。

**ardot 核对结论（2026-11-09）**：目标按钮组在设计文件里有现成 24×24 图标帧 ×2 组（节点名即语义）：`3:312` Play / `3:314` Undo / `3:317` Redo / `3:320` Split / `3:323` Trim / `3:326` Silence Trim / `3:331` Normalize / `3:335` Fade / `3:337` Delete（第二组 x1220 起每 44px 一枚；第一组 `3:2`~`3:27` 同名）。参考图 `27:1` 剪映风格音频编辑（1920×1080）。老板截图绿框即此工具栏形态。实现以 ardot 为唯一 UI 真相（老板明示可用连接器）。

**做什么**：
1. 工具栏按钮集合与顺序对齐设计帧：**Play / Undo / Redo / Split / Trim / Silence Trim / Normalize / Delete**，图标按 ardot 帧逐枚还原（剪映线性风格，含分组分隔线）；现 UI-026 R13 形态（裁剪/切分/删除|静音裁剪/标准化/淡入淡出）退役
2. **淡入淡出移除**：入口（工具栏按钮）与功能（Fade 命令/`drawFadeHandles` 三角拖柄链路）整体先撤，后续要恢复另开单回池
3. **播放头手柄盾牌化**：现状=实心圆角矩形 9×14 r3（`PlayheadOverlayView.swift:87-128`，UI-045 对齐 mockup 3:303 时引入，视觉呈椭圆/药丸，把 UI-033 盾牌形冲掉）→ 改盾牌形（方形+下尖三角，对齐老板截图参考），0:00/末端 clamp 内收行为不回归

**不做什么**：不改录音链路；不动转写分栏拖拽与轨道布局（UI-045 成果零回归）；Normalize 功能不动（老板未点名，仅随单换图标）

**边缘情况**：
- Trim 交互语义核对：设计帧 Trim 与现「选区式裁剪」是否同义（一键裁到播放头 vs 选区裁剪），实现前对照参考图确认
- Play 按钮进顶栏后，现底部预览播放键去留（设计帧 Play 为顶栏首枚，默认按设计执行）
- Fade 移除后 undo/redo 队列兼容：历史草稿含 Fade 命令时重放需容错（跳过未知命令不崩）

**验收标准**（草案，需求审核后定稿）：
- [ ] 工具栏按钮集合/顺序/图标形态 == ardot 帧集合 − Fade（实机对照截图，逐枚核对）
- [ ] 淡入淡出按钮与拖柄全链消失；含 Fade 命令的历史草稿可正常打开重放（跳过容错）
- [ ] 播放头手柄呈盾牌形（方+下尖三角），非椭圆；clamp/贴顶行为不回归
- [ ] 合并态回归 `build-app.sh` exit 0 / SDK 全过 / lite PASS

**预估**：M（图标逐枚还原 + Fade 全链拆除 + 手柄改形 + 草稿容错）

---

### FIX-023 FILE 列表点击录音未切换到轨道编辑模式 | P1 | S-M | [ready-for-review]

> 需求审核记录：**已审核**——老板 2026-11-09「tab 执行 FIX-023」口令即通过（通过即开工）。
> 来源：老板 2026-11-09 截图（主界面 FILE 列表，红框=FILE 按钮，第一行 173212 已高亮选中）+ 口述「点击这个没有切换到轨道编辑模式」。

**现象**：侧边栏切到 FILE 列表后点击录音，主区域停留在「Ready to Record」，未进入轨道编辑器。

**定谳结论（2026-11-09 执行侧，硬证据）**：
1. **「行视图累积」证伪**：磁盘 `~/Library/Containers/com.microlab.loocap/Data/Library/Application Support/Recordings/` 实有 **210 个 .arlock**（`ls | wc -l` 实数）；后获取证会话 6B58D036（1.1.16，23:16-23:42）`FileList.load count=210` 与磁盘一致。**207 行 = 210 − 3 解密失败跳过**（fileStack 高度 13252px = 2+207×64+2 精确吻合）。列表与磁盘 1:1 忠实，`rebuildFileRows` 无 bug——前取证「实际仅 ~12 个」是数错目录（Documents/AudioRecordings 是 V1 .wav 旧仓）。
2. **「点击不切换」未在任何日志复现**：9EE0C85A（1.1.15）7 次行点击 + 6B58D036（1.1.16）完整会话，行点击→`enter_editor`→`editor_shown` 均 100% 触发且 file 字段与点击行一致。疑点2（累积→点击失败因果）随前提消解。剩余不可归因的静默早退路径只有两条（录制中 / 同文件已开），本轮已补打点，未来任何「没反应」可归因。
3. **实锤缺陷 = FILE/RECORD 按钮上缘 6pt 布局边距死区**：按钮 32pt 高居中于 44pt tabBarView，上下各 6pt 边距点击落在 tabBarView 无人响应（23:02:41-42 连续 2 次 miss 实录；老板红框正是 FILE 按钮）。已修。

**交付（loop/FIX-023 `1032035`，3 文件 +57/−8）**：
- `TabContainerView.swift`：新增 `TabBarHitRouteView`——Tab 栏死区点击按水平范围路由到所属按钮（整个栏高=按钮热区），视觉零变化
- `MainViewController.swift`：`enterEditor` 两个静默早退分支补 UXEvent（`enter_editor_denied{reason:recording}` / `enter_editor_noop{reason:already_open}`）；`FileList.load` 打点补 `disk/skipped` 口径
- `RecordedFilesView.swift`：refresh 路径对齐补 `FileList.scan{count,disk,skipped}`——列表行数与磁盘数的证据链从此单事件可查

**自验证据**：
- `bash build-app.sh` exit 0（worktree 构建，产物 build/Loocap.app @ e4770f2+1032035）
- SDK 回归 `swift test --disable-sandbox`：**148 tests / 0 failures**（基线自 89 增至 148，全绿）
- ⚠️ **lite 通道与实机复验待补**：老板 Loocap 实例正在运行（23:42 会话后未退出），lite 需 `pkill -x Loocap` 拉起，按独占资源约定让路未跑。老板关闭 App 后跑 `bash scripts/test-ui-lite.sh`（worktree 构建）或下次发版复验即可

**R2（2026-11-10 验收反馈驱动，`24da5ac`）**：老板看 R1 构建后拍板口径——「我点 file 的时候，编辑区域没有选中第一个音频，右边不是轨道；核心修复：从录音切到 file，立马选中第一个，或者选中之前选中的那个录音」= 原疑点3 定案，**FILE Tab 承担进编辑语义**。已实现：
- `RecordedFilesView`：暴露 `selectedFileInfo`/`firstFileInfo` + `setSelectedFile`（高亮不触发 delegate 回环）
- `SidebarView`：协议新增 `sidebarViewDidEnterFilesTab(preferredFile:)`；切 recordedFiles Tab 时解析 preferred（上次选中 ?? 首个）、列表行同步高亮、交外层开编辑器
- `MainWindowView`/`MainViewController`：转发 + `enterEditor(preferred)`（空列表维持 Ready to Record；录制中被既有守卫拦下留痕）
- 新构建已重启（会话 9D561945），待老板复验

**待老板（复验清单）**：
- [ ] RECORD→FILE 切换：立马选中首个（或上次选中的）录音并显示轨道编辑器
- [ ] 点列表其他行：编辑器切换到该行文件（原行为，回归确认）
- [ ] FILE/RECORD 按钮上/下边缘 6pt 内点击可命中（R1 死区路由）
- [ ] lite 补跑 PASS

**不做什么**：不改编辑器本体；不改录音链路；不动 UI-046 电平条

**证据**：UXEvents jsonl `uxevents_20261109-231626_6B58D036.jsonl`（本盘现存，173KB/142 事件；9EE0C85A 已随容器清理，关键数字抄录上文）；磁盘实数 `Application Support/Recordings/*.arlock = 210`

---

### UI-043 麦克风选择器改设备勾选列表：开关/分组头全退役，勾选即开关 | P2 | [done ✅ 2026-11-07 老板交付验收 → 正文见 `docs/归档/TODOS-done-2026-11.md`]

---

### FIX-022 编辑器波形显示归一化对齐剪映 | P1 | [merged ⧉ 2026-11-07 老板「需求合并」→ 并入 UI-045 R2 一起实现一起验收 → 细项见 UI-045 节]

### UI-044 编辑页配色对齐剪映参考图 | P2 | [done ✅ 2026-11-07 老板交付验收（「颜色OK」）→ 正文见 `docs/归档/TODOS-done-2026-11.md`]

---

### UI-045 编辑页布局对齐剪映 + 波形归一化并单（FIX-022） | P2 | [done ✅ 2026-11-07 老板交付验收（「欧克 验收通过」）→ 正文见 `docs/归档/TODOS-done-2026-11.md`]

---

### FIX-019 单轨场景移除 clip 选中态青绿边框 | P3 | [done ✅ 2026-11-08 老板交付验收 → 正文见 `docs/归档/TODOS-done-2026-11.md`]

---

### LOOP-05 XCUITest 11 个失败修复（mock 注入失效） | P1 | [blocked] ≡INFRA-001

**预估**：1天

> 代码部分已完成：mock 进程注入（1001-1006 Chrome/Safari/Music/Zoom/Teams/Slack）+ mock 录制状态机（MainViewController，--ui-testing 参数）。  
> **重大进展（2026-10-13 19:45 会话内破局）**：包解析死点已修——根因 = Xcode 包引擎评估 SPM manifest 时 spawn sandbox-exec，在 WorkBuddy 沙箱容器内嵌套 sandbox_apply 被系统拒 EPERM（诊断三证：`log` 拒跑 Cannot run while sandboxed、osascript privilege violation、crontab/launchctl operation not permitted；与 pbxproj/xcodegen 无关）。修复 = **工程摘除 SnapshotTesting 包与 AudioRecordMacSnapshotTests target**（project.yml，snapshot 测试同死于此死点属死资产；测试源码保留，脚本挂停用牌，原 manifest 备份 Package.swift.tools60.orig）→ 包图空解析通过 → **App + UITests-Runner 编译/签名全链通**（10-11 三种打法死在包解析的时代结束）。  
> **新阻塞点（更深层）**：`AudioRecordMacUITests-Runner` bootstrap 失败——`exited with code 1 before establishing connection`（无 crash 报告，主动退出；系统级 TCC Accessibility 表无 Xcode/Runner 授权记录）。会话内诊断通道全被沙箱拦，无法分辨「WorkBuddy 环境影响」vs「系统层 TCC/兼容性」。  
> **解除路径（仍只剩 A，且成本大降）**：老板普通终端跑一次 `bash scripts/test-ui.sh`：①测试真跑起来 → 拿到失败清单回会话内修（mock 机制代码俱在）；②runner 在真实终端也死 → 系统层问题，方向：系统设置→隐私与安全性→辅助功能，给 Xcode 与 AudioRecordMacUITests-Runner 授权后重跑。解除后说「继续跑 loop」续验。  
> 补充证据（2026-09-26）：CUA helper 的**屏幕录制**授权也失效——Tapture/系统授权弹窗截图全黑、曾拍成功的终端重截报「窗口截图失败」，判定 TCC 授权整体损坏（本地 DR 签名 helper 同 bundle id 多拷贝互踩）。人工授权时「辅助功能 + 屏幕录制」一起勾，可同时解锁本单与 CUA 截图；授权后需重启 helper 进程生效。

> 来源：LOOP-02 自验发现。UI 测试第一次真跑：19 执行 8 过 11 挂，11 个失败全是「ProcessRow-1001 找不到」（V2.0 重构后 mock 进程注入机制/accessibility 标识失效）+ RecordingFlow 停止后按钮断言。

**做什么**：恢复 App 的测试 mock 注入机制（launch arguments）或更新测试适配 V2.0 视图结构，让 `test-ui.sh` 全绿。

**不做什么**：不改产品功能代码

**验收标准**：

- [ ] `test-ui.sh` 19/19 PASS，或逐项判定「测试已无意义」并删除且记录理由
- [ ] 日志落盘 `test_logs/ui_test_*.log` 完整

---

### FIX-008 录音态波形动画卡顿（20Hz 步进顿挫 + 全量重绘开销） | P2 | M | [done ✅ 2026-10-17 老板交付验收]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`（merge 409993b）。

---

### LOOP-08 录音准备态与实时采集态视觉分离 | P1 | [done ✅ 2026-10-17 老板交付验收] ≡UI-002

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

### INFRA-006 UI 自验 lite 通道（AX + App 内 selftest，绕开 XCUITest Runner） | P1 | M | [done ✅ 2026-10-24 老板交付验收 → merge 980cacf]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`；验收现场复跑 6/6 PASS（含 loadAudio UAF 修复），即 INFRA-005 LoopBuddy 自测步正式入口。

---

### FIX-013 Loocap master 二进制启动 ~17s 可复现 SIGSEGV（10-22 晚 ×3） | P1 | S-M | [done ✅ 2026-10-25 老板交付验收 → merge 3c3bac0]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

### INFRA-005 R3 轮附带：build-app.sh 清理步 TCC 兼容 | P3 | S | [done ✅ 2026-10-25 老板交付验收 → merge 3c3bac0]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

### INFRA-007 LoopBuddy 触发通道：14:30 自动化沙箱无 shell 通道 | P1 | S | [待需求审核]

> 来源：LoopBuddy R2（2026-10-23 首次尝试由定时自动化执行完整一轮，失败）。
> 实证：本自动化主会话与 general-purpose 子代理均无 Bash——git worktree / build-app.sh / swift test 全不可执行；观察 6 源仅 ⑤崩溃日志（Glob 直读）⑥读池 可达（2/6）；④执行步不可达。
> 后果链：心跳 fail（health.jsonl 10-23 `fails:[heartbeat]`，R1 后 96h+ 停摆）；FIX-013 这类 A 类单只能入池无人能领。
> 对照：R1（10-19）由老板手动触发的有 shell 会话跑通 5/6 源并完成 A 类修复闭环——循环体本身没问题，**是触发器能力不对等**。

**做什么**（老板拍板通道形态后执行，方向三选一）：
1. **自动化接 shell 执行器**：给 14:30 班次配置可执行 shell 的运行通道（观察/构建/自测全恢复 6/6）
2. **执行轮改有 shell 会话跑**：14:30 自动化定格为「只读巡逻」（观察源⑤⑥+提案入池+晨报素材），执行轮由老板手动「跑 loop」触发（现状最优路径的显式化）
3. **混合**：巡逻自动提案 + 晨批后老板一键触发执行轮

**验收标准**（待需求审核，起草）：
- [ ] 选定形态落进 LOOP-adapter §6（环境约束）与本自动化 prompt，触发器能力与循环步的映射关系成文
- [ ] 新形态下连续 2 轮 LoopBuddy 心跳 verdict=ok（health.jsonl 佐证）
- [ ] 观察源覆盖 ≥5/6（LOOP-05 豁免除外）

---

### INFRA-003 App 更名 Loocap（代码侧 + Bundle ID 迁移） | P1 | M | [done ✅ 2026-10-13 11:32 老板签收（重新授权+录音终验通过）]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

### FEAT-002 转写导出 txt（实时翻译砍掉） | P1 | S | [done ✅ 2026-10-13 10:34 老板签收]

> 10-13 09:59 追改：导出按钮文案「导出 MD」→「导出」（双格式后旧文案失义），L10n 废弃 key 已删，commit 0ffdce9。
> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

### UI-009 Dock 图标观感偏小（可见边界调大） | P2 | S | [done ✅ 2026-10-13 10:34 老板签收]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

### FIX-004 录音中无实时波形（计时走、画布空） | P1 | M | [done ✅ 2026-10-13 11:32 老板签收（含源指示）]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

### UI-010 录音态波形改现代竖条风格（旧包络方案保留备用） | P2 | S | [done ✅ 2026-10-13 11:32 老板签收（R1 留白收窄并入）]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

### UI-011 DB METER 标签字体优化（B 仪表标准式，老板已选） | P3 | S | [done ✅ 2026-10-13 11:45 老板签收]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

### FIX-005 拖动窗口右缘出现漂移白条 | P2 | M | [done ✅ 2026-10-13 11:45 老板签收]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

### UI-012 网格铺满整个画布、与底部面板间零空隙 | P2 | S | [done ✅ 2026-10-13 11:45 老板签收]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

### FIX-006 开麦混录说话无电平（原口径「播放 QQ 音乐时电平不启动」） | P2 | M | [done ✅ 2026-10-13 12:12 老板签收]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

---

---

### UI-017 麦克风选择器下拉箭头不明显 | P3 | S | [done ✅ 2026-10-17 老板交付验收（merge 7cdec2f）]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`（merge 7cdec2f）。

---

### FIX-009 录音态波形：按时间聚合 + 单源喂入（条间空隙根治，兼 UI-014 / FIX-008 真根因） | P1 | M | [done ✅ 2026-10-17 老板交付验收（merge 261d4a5）]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`（merge 261d4a5）。

---

### UI-019 编辑页重设计 R1：布局骨架（三段式 + 轨道头 88 + 转写分栏可拖拽） | P1 | L | [done ✅ 2026-10-17 老板交付验收（merge a49d925）]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`（merge a49d925）。

---

### FIX-010 录音态 / 编辑态波形幅度映射统一为全局线性（老板选 B） | P2 | M | [done ✅ 2026-10-17 老板交付验收（merge 0e6d5ae）]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`（merge 0e6d5ae）。
---

### UI-020 编辑页重设计 R2：Clip 上下文工具条 + 选区读数可键入 + Trim 柄 | P2 | M | [done ✅ 2026-10-17 老板交付验收（merge a53d5d1）]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`（merge a53d5d1）。
---

### UI-021 编辑页重设计 R3：转写联动（点句跳转 / 逐词高亮 / 搜索定位） | P2 | M | [done ✅ 2026-10-18 老板交付验收（merge 053709d）]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`（merge 053709d）。
---

---

| 单号               | 标题                             | 签收         |
| ---------------- | ------------------------------ | ---------- |
| LOOP-01          | 单测盘点：测试用例解决什么问题                | 2026-09-20 |
| LOOP-02          | String.localized 分层断裂修复        | 2026-09-21 |
| LOOP-03          | 计时器与录制管线脱节修复（BUG-1）            | 2026-09-21 |
| LOOP-04          | SDK 单测执行卡死修复                   | 2026-09-21 |
| LOOP-06 ≡FIX-001 | localized %@ 残留清理（App 层）       | 2026-10-11 |
| LOOP-07 ≡UI-001  | 待录制界面隐藏时间刻度                    | 2026-10-11 |
| FIX-002          | EditorStatusBar 裸 Int 喂 %@ 崩溃  | 2026-10-11 |
| FIX-003          | 点击波形选点播放总从头开始                  | 2026-10-11 |
| UI-003           | 主界面视觉重构（Stitch v2 → Figma 校准）  | 2026-10-12 |
| UI-004           | 侧栏初始化宽度 260pt                  | 2026-10-12 |
| UI-005           | 红钮画布视觉居中                       | 2026-10-12 |
| UI-006           | 画布网格线铺满（含 R2 顶部留白）             | 2026-10-12 |
| UI-007           | App 图标 LC 字标（含 R2 Dock 生效）     | 2026-10-12 |
| UI-008           | DB METER 全高右栏（R2 裁决贯穿到底 + 删浮层） | 2026-10-12 |
| FEAT-002         | 转写导出 txt（实时翻译砍掉，按钮改「导出」）        | 2026-10-13 |
| UI-009           | Dock 图标观感偏小——描边提亮+主体满铺            | 2026-10-13 |
| FIX-004          | 录音中无实时波形（静音保活根因修复+源指示）       | 2026-10-13 |
| UI-010           | 录音态绿色圆头竖条风格（R1 留白收窄并入）          | 2026-10-13 |
| INFRA-003        | App 更名 Loocap（Bundle ID 迁移+数据迁移）       | 2026-10-13 |
| FIX-005          | 拖动窗口右缘漂移白条（窗口背景根因修复）           | 2026-10-13 |
| UI-011           | DB METER 标签 B 仪表标准式                     | 2026-10-13 |
| UI-012           | 网格满铺+面板零空隙                            | 2026-10-13 |
| FIX-006          | 开麦混录说话无电平（三层根因修复）                 | 2026-10-13 |
| FEAT-001         | 语音转文字（SpeechAnalyzer + 导出 MD）  | 2026-10-11 |
| INFRA-002        | 稳定开发签名（LoocapDev 证书）           | 2026-10-12 |
| FIX-007          | 录音中开麦动态注入麦克风通道                   | 2026-10-13 |
| FEAT-003         | 下掉实时翻译浮窗（feature flag 留恢复）        | 2026-10-13 |
| INFRA-004        | PRODUCT_NAME/进程名改名残留清零               | 2026-10-13 |
| FEAT-004 (R1+R2) | 麦克风设备探测/选择/按所选设备采集              | 2026-10-13 |
| UI-014           | 波形滚动降速（回退取消，老板裁决先不做）       | 2026-10-13 |

---

### UI-022 删除选区命令 DeleteSelectionCommand（含 undo） | P3 | S | [done ✅ 2026-10-18 老板交付验收 → 正文见 `docs/归档/TODOS-done-2026-10.md`]

---

### UI-023 SplitAudioClipCommand WIP 桩转正（真 clip 拆分） | P2 | M | [done ✅ 2026-10-18 老板交付验收 → 正文见 `docs/归档/TODOS-done-2026-10.md`]

---

### UI-024 切割点快捷删除：一键删切割左边 / 删切割右边（剪映分割组合） | P2 | S | [todo（待需求审核，2026-11-09 老板缩范围重定义）]

> **范围演进（2026-11-09 老板定）**：原单为 L 档「clip 级编辑迁移」（多段各自选中/拖动/独立裁剪，调研先行）。老板看后发剪映分割组合图标三枚（左 Trim / 切割 / 右 Trim）：「当前版本只支持切割，然后删除切割左边的，或者删除切割右边的。类似这种基础能力就行了。」——**缩范围为 S 档基础能力**；原 L 档 clip 级迁移愿景（AudioClip 区间接线渲染/播放/导出）退为 backlog 注记，未来多 clip 需求真实出现时另起单。
> 来源链：UI-023 交付降级回池（切分产出真两段 segments，但单 buffer 检视器无法分段操作）→ 本单给切分点配快捷删除。

**做什么**：
1. 工具栏新增两枚动作（图标随 UI-047 的 ardot 工具栏对齐工作取图）：「删除切割点左侧」「删除切割点右侧」
2. 语义：`删除左边` = 选中 [0, splitPointTime] 后执行 DeleteSelectionCommand；`删除右边` = 选中 [splitPointTime, duration] 同理——**复用 UI-022 现成命令**（undo/redo、FEAT-007 草稿链天然继承），零模型迁移
3. 可用性：无切分点时两按钮置灰；切分后启用；删除后 splitPointTime 重置（命令栈一致）
4. 归一化联动：删除后波形随新 buffer 重算（UI-045 R2 链路天然支持）

**不做什么**：不做多段独立选中/拖动/裁剪（backlog 另议）；不做跨 clip 选择；不改转写链路

**验收标准**（起草，待需求审核）：
- [ ] 切一刀 → 点「删左边」：左侧消失，`afinfo` 时长 = 原 total − split 位置；「删右边」对称
- [ ] 删除后 undo/redo 全程可用，重开 App 草稿恢复一致（FEAT-007 链）
- [ ] 无切分点时按钮置灰；连续切分+删除多次稳定
- [ ] `build-app.sh` exit 0；SDK 单测基线不回退；lite PASS

**预估**：S ｜ **关联**：UI-022（DeleteSelectionCommand 复用）、UI-023（splitPointTime）、UI-047（工具栏图标取图）、FEAT-007（草稿链）、UI-045 R2（归一化重算）｜ **证据**：（开工后附）

---

### FEAT-005 转写词级时间戳（逐词高亮前置） | P3 | L | [todo（待需求审核）]

> 来源：UI-021 交付验收（merge 053709d）限制回池——**逐词高亮降级为整句高亮**，根因 `TranscriptSegment` 只有 `start`/`end`，Apple `audioTimeRange` 给不到逐词粒度。
> UI-021 已交付：句映射 + 点句跳转 + 搜索定位 + 进行中紫环 + 波形区间高亮（全部整句粒度）。本单只补「词级」。

**第一步必须是调研**（产出 `docs/设计稿/转写词级时间戳-调研.md`）：
1. 现状取证：跑一段中文录音，量出现有句级 `start`/`end` 与实际起音的偏差（ms）
2. 路线对比（≥2 条，各给可行性/成本/体积/离线与否/中文准确率）：
   - **路线一 · 换或加引擎**：Apple `SpeechAnalyzer` 新 API 是否给词级 token 时间；或接 whisper.cpp / sherpa-onnx 等本地引擎（体积、首载、M 系列性能、是否需联网）
   - **路线二 · 自定义对齐**：保留现有句子文本，用强制对齐（forced alignment / CTC 段对齐）把词挂到音频
3. 结论必须回答：**值不值得做**、走哪条、增量体积多少、老录音（无词级数据）怎么办

**做什么**（调研结论确认后；执行侧不得跳过调研直接写代码）：
- 数据模型加词级时间戳，且**向后兼容**（旧录音按句级渲染，不报错）
- 逐词高亮：播放时逐词前进；点词定位到该词起点
- 导出不受影响（md/txt 文本不变）

**不做什么**：不改 UI-021 已交付联动（点句/搜索/紫环）；不重做转写面板布局；不接云端付费转写（除非调研证明本地不可行，须回来问老板）

**验收标准**（待需求审核）：
- [ ] `docs/设计稿/转写词级时间戳-调研.md` 存在：现状偏差实测 + ≥2 路线对比（成本/体积/中文准确率/离线）+ 明确推荐
- [ ] 词级高亮与音频对齐误差 ≤150ms（已知朗读文本实测，附对照）
- [ ] 点词跳转落点误差 ≤150ms
- [ ] 旧录音（无词级数据）打开正常，只走句级高亮，不崩溃（实拍）
- [ ] 导出 md/txt 与 UI-021 版本逐字一致（无回归）
- [ ] `build-app.sh` exit 0；SDK 单测通过

---

### FEAT-006 本地优先隐私定位：转写全离线取证 + 「音频不出设备、不训练」承诺落地 | P2 | S-M | [todo（待需求审核）]

> 来源（MicroRadar 反哺 2026-10-23）：reddit r/software「Looking for a speech to text software without AI」（痛点卡 `dc:reddit:1xamt7c`，3.5 分）——在线学生拒绝 Word（付费 + 数据用于训练），求无云端/无训练的讲座转写工具；市面转写工具清一色以 AI 为卖点，**「隐私优先转写」定位无人占位**。同日 APP 轴弱竞品 Voice recorder, audio recorder（iOS 4.14★/815 评：崩溃/无蓝牙麦/付费无快进）印证录音工具底子差。
> 核心洞察：用户嘴上说 no AI，工程上等价于 **no cloud / no training / no generative**（所有现代 ASR 都是神经网络，反 AI 用户真正拒绝的是上云+训练+生成式功能）。Loocap 转写走 Apple SpeechAnalyzer（FEAT-001，本机执行），大概率天然满足，但从未作为卖点说出来——这是当前**成本最低的一条差异化路**：不用换引擎、不用加功能，取证 + 把事实写出来。

**做什么**（先取证，后写文案）：
1. **离线取证**：断网状态实测 录音→转写→导出 全流程；抓网络请求证据（nettop/console 或抓包）确认当前转写引擎零外发。若发现任何联网环节，**单列修复单**，不回改本单
2. **承诺文案**：设置页/关于页（或转写面板脚注）明示「Transcription runs entirely on your device. Your audio never leaves your Mac and is never used to train any model.」（en/zh 双语，走 REL-003 i18n 通道，不新增硬编码中文）
3. **REL-004 联动**：落地页 FAQ 起草两条「Do you upload my audio? / Do you train AI models?」答案；Privacy Policy 写明 on-device transcription 条目（随 REL-004 一并上线）
4. **卖点克制**：不宣称 "no AI"（技术上是神经网络 ASR，站不住），统一口径 **"on-device / your audio never leaves your device / no training"**

**不做什么**：不换转写引擎（whisper.cpp 路线属 FEAT-005 调研范围）；不改转写代码逻辑；**不加任何生成式功能**（摘要/问答/AI 润色——本单来源人群明确反感，保持 Capture & Transcribe 定位）；不动 REL-001 分发链路

**验收标准**（待需求审核）：
- [ ] 断网全流程实测通过，网络请求证据落盘 `docs/证据/FEAT006-离线取证/`（截图/抓包记录 + 结论一行）
- [ ] 承诺文案 en/zh 双语上界面（实拍；中文系统与英文系统各一张）
- [ ] REL-004 FAQ 两条 + Privacy Policy 条目草稿落盘（交付物进 `projects/MicroVSite/loocap/` 对应单）
- [ ] `build-app.sh` exit 0；无新增硬编码中文（REL-003 扫描口径不回退）

---

### REL-001 分发收款链路启动：Apple Dev 个人账号 + Paddle Individual + Payoneer | P0 | [待需求审核]

> 背景（2026-10-19 老板拍板）：上架走**官网直售**（MAS 二期），收款 **Paddle**（Individual），定价**免费档 + Pro 买断**。全链路个人身份可走通，无需公司（个人年度 $5 万结汇额度内）。

**做什么**：
1. 注册 Apple Developer Program 个人账号（$99/年，支付宝可付）→ 具备 Developer ID 签名+公证能力
2. Paddle 注册（业务类型 Individual，大陆地址）：护照身份验证 + 域名邮箱（Zoho 免费版绑自有域名，禁 @gmail）+ 网站审核（三政策页前置，依赖 REL-004）
3. Payoneer 个人账户开通并与 Paddle 绑定提现（外币入账约 1%）

**验收标准**：
- [ ] Apple Developer 账号 active，可签 Developer ID 证书
- [ ] 收到 Paddle 账号 approval 邮件（网站审核+身份验证全通过）
- [ ] Payoneer 绑定 Paddle 成功，提现路径验证（可小额测试）
- [ ] 首次提交即一次备齐审核材料（产品截图/定价页链接），避免多轮拖延

**老板动作**：①确认护照在手（不在则先办，1-2 周，关键路径）②支付 $99 Apple Developer 年费
**状态注（2026-10-19 00:25 老板定）**：REL 系列均需先调研证实（Paddle 收款合规细节 / 公证与分发的实际操作），**功能完善优先**，本单采购动作暂缓，待调研结论后再启动。

---

### REL-002 i18n R1：基建 + TCC 权限文案（审核红线）+ CFBundleDisplayName | P0 | [done ✅ 2026-10-27 老板交付验收 → merge e6b7c74]

> 正文已迁 `docs/归档/TODOS-done-2026-10.md`。

---

### REL-003 i18n R2：全量字符串迁移（en base / zh-Hans lproj） | P0 | [待需求审核]

**做什么**：按排查报告 A 级清单迁移用户可见中文：AppDelegate 菜单栏 20+ 处、App 侧 36 文件 ~480 处、Kit 侧 31 文件 ~300 处；⚠️ 09-20 报告之后的新代码（UI-019~023 编辑器重设计、FIX-009~012）新增字符串一并纳入，入池后先重跑全仓 `\p{Han}` 扫描取基线。

**验收标准**：
- [ ] 重跑 `\p{Han}` 扫描：用户可见字符串清零（注释/测试断言除外，测试断言改造单列不阻塞）
- [ ] en / zh-Hans 双语切换冒烟：录音→编辑（切分/删除/裁剪）→转写→导出全流程实拍
- [ ] `build-app.sh` exit 0；SDK 单测通过

---

### REL-004 官网英文落地页 + 定价 + 三政策页 + Paddle checkout | P0 | [待需求审核]

> 落点 `projects/MicroVSite/loocap/`（现仅 1 个 index.html）。三政策页是 **Paddle 网站审核前置**，本单须在 REL-001 的 Paddle 提交前交付。推广策略已定（Reddit r/macapps + Product Hunt + SEO 长尾），落地页 SEO 词由词根轴反哺。

**做什么**：
1. 英文落地页（Loocap｜路文，Capture & Transcribe）：功能亮点/截图/定价（Free / Pro $29 一次性，首发 $19）/FAQ
2. 三政策页：Terms of Service / Privacy Policy / Refund Policy（英文）
3. Paddle checkout 接入（Overlay checkout）+ License Key 发放验证

**验收标准**：
- [ ] 落地页+三政策页上线可访问（microv.site 或独立域），移动端可看
- [ ] Paddle 沙箱/test 购买走通：付款 → 收到 License Key 邮件
- [ ] App 内激活入口可用（激活页 UI 如缺，先走菜单栏占位，单列不阻塞）
- [ ] Lighthouse SEO/性能分 ≥90（截图）


---

### INFRA-005 自进化循环机制 LoopBuddy MVP（先建机制并 run 起来，调度形式后定） | P0 | [已审核 2026-10-19 00:39]

> 方向（2026-10-19 00:25 老板定，00:40 修订）：**人 out of loop**——MicroJarvis 自己进化：自己测试、自己发现问题、自己规划需求、自己修复、自己总结反哺。老板只在两处出现：**定大方向**（一次性，已定：30 天内 Loocap 上架）+ **两道关卡**（需求审核/交付验收，批量轻量、手机端完成）。调度（夜跑/手动/定时）只是触发器，**循环体才是资产**。

**核心：调度无关的循环体（LoopBuddy），每轮七步**（协议规格正本：`docs/需求/INFRA-005-LoopBuddy自进化循环机制.md`，含观察步五问/A-B 分诊边界/降级跑法）：
1. **观察**：build + 单测 + XCUITest + lint + 运行时冒烟 + 读「日常观察」项 → 收集问题信号
2. **提案**：信号 → 自己写需求单（证据 + 根因假设 + 验收判据）→ 入池（入池前重读池防撞号）
3. **分诊**：按授权级别分流——
   - **A 类（预先授权，视为已审核直接开工）**：测试失败修复、构建修复、回归 bug 且判据可硬验证、判据文档/知识库同步
   - **B 类（需老板审核）**：功能新增、方向性改动、L 档调研、有歧义需求
4. **执行**：开发 Agent 领 A 类单 / 已审核 B 类单 → git worktree 隔离、**禁动 master**
5. **自测**：硬验证证据落盘（afinfo/断言/录屏），修 ≤3 轮刹车
6. **交付**：状态写 ready-for-review + 战报（硬证据 + 回滚命令）
7. **反哺**：总结进判据文档/知识库 → 下一轮观察更准（自进化的闭环点）

**触发方式（循环体外挂，MVP 只需第一种）**：
- 手动：「跑一轮 LoopBuddy」——**机制 run 起来的最小形态，前置打通后立即可用**
- 定时班次：WorkBuddy 自动化挂载（白天班/夜班随意配，机制不变）
- 夜跑长班：22:00→08:00 跑到池空或刹车（caffeinate；此为原 NightLoop，降级为一种触发配置）

**前置依赖（必须先证实，未证实本单 blocked）**：
1. **LOOP-05**：XCUITest 在真实终端跑通——自测地基现在是坏的，循环无从谈起
2. build + SDK 单测在无人值守会话内跑通（沙箱外执行路径证实；`docs/夜跑收工-2026-10-13.md` 有先例可查）

**MVP 范围（先跑通单轮，再谈多轮/夜跑）**：
1. 单轮 LoopBuddy 打通：观察→提案→分诊→执行→自测→交付→反哺，全程零老板参与，产出战报
2. 分诊规则落文档：A/B 类授权边界写进 LOOP-adapter，避免执行侧自行扩权
3. 刹车三保险：同一单失败 ≤3 轮即停并记录；全程 worktree 隔离、**禁动 master**；战报必含回滚命令
4. 验收证据适配手机端：①动态交互=自动录屏（mock 状态机 + `screencapture -v`，≤60s，开头 3 秒点题）②静态视觉=标注截图 ③数据=战报文本；证据包经企业微信推送，老板手机端完成验收（rfr→done）

**验收标准**：
- [ ] 单轮 LoopBuddy 真实跑通 ≥1 次：观察产出真信号 → 自动提案入池 → A 类直接开工 → 自验硬证据 → rfr
- [ ] 分诊规则文档化且执行侧遵守（A 类零误扩权）
- [ ] 战报含硬验证证据与可执行的回滚命令
- [ ] master 零未授权变更（git log 佐证）
- [ ] 手机端验收闭环验证一次：证据包（≤60s 视频+标注截图+战报）成功推送企业微信，老板在手机端完成一次验收
- [ ] （后续）连续 3 晚定时班次真实运行后，才算机制稳定，再评估加码

---



### FIX-020 编辑器拖音量线后播放声音大小无变化 | P1 | S–M | [done ✅ 2026-10-31 老板交付验收 → 正文见 `docs/归档/TODOS-done-2026-10.md`]

---

### UI-041 编辑器波形逐列真峰值渲染（分辨率随缩放） | P2 | S–M | [done ✅ 2026-10-31 老板交付验收 → 正文见 `docs/归档/TODOS-done-2026-10.md`]

### REL-006 商店对齐：砍 ffmpeg 导出链（导出面收敛系统原生格式） | P1 | M | [done ✅ 2026-11-04 老板交付验收 → 正文见 `docs/归档/TODOS-done-2026-11.md`]
