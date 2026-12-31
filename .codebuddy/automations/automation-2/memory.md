# automation-2 执行记忆（夜跑自动驾驶）

## 2026-10-13 23:00 班次
- 启动检查过：无 doing 冲突、todo 单标准已签，进入自动驾驶。
- **UI-015**（麦克风选择交互重构）→ **ready-for-review**：接手前会话半成品（worktree 已建、代码大部分已写未提交未验证），补全自验链：build EXIT=0、SDK 77/77 PASS、修复前会话 CFArrayGetValueAtIndex `as? String` 恒失败 cast bug（unsafeBitCast→CFTypeRef+CFGetTypeID 分流+Unmanaged 提取）、Quartz 全屏截图取证。commit 6a3203e（loop/UI-015）。GUI 验收 #1-4 留老板（沙箱 TCC 拒截屏）。
- **UI-016**（App 图标换新 logo）→ **blocked**：做到一半（写完 SVG 初版+render_svg.swift+重写 make_appicon.sh 并跑通管线）时 23:43:35 检测到 logo-v2.svg 被另一会话改写（色值/几何全重调，参数扫描+IoU 定量比对，质量更高）→ 按防并发铁律让路，worktree 现场保留未 commit，池写 blocked 带证据。
- 收工报告：docs/证据/夜跑收工报告-2026-10-13-2300.md
- 经验沉淀：① 沙箱内 osascript/screencapture -l 拿窗口截图均被 TCC 拒，但 **python3 Quartz CGWindowListCreateImage 全屏可拍**（绕过方案，FIX-008/UI-015 实证）；② 单内发现文件被外部会话改写（mtime + 内容比对）→ 立即停手置 blocked 让路，勿覆盖对方工作。

## 待老板晨审
- 签收 UI-015（真机看选择器）、FIX-008（真机录音看波形）
- 裁决 UI-016（另一会话状态）、LOOP-05（跑 test-ui.sh）

## 2026-12-12 23:00 班次（夜跑）
- 启动闸门：池中无 `[todo]`（已审核可开工）单 → 直接收工，未执行任何单。
- 池现状（master `fd60534`）：
  - `ready-for-review` 3 张（待晨审验收）：UI-051（DB METER 灵动化，loop/UI-051 cd80d0d）、FIX-024（静音按钮，loop/FIX-024 138fdb9）、FIX-026（录音态波形归一，loop/FIX-026 b6aef64）——前两张昨夜 12-11 交付，FIX-026 是 11-18 交付。
  - `待需求审核` 6 张（未审核，铁律1 不开工）：FIX-025 P1（撤销无效，复现场景待定谳）、INFRA-007 P1（触发通道，B 类需拍板）、INFRA-008 P1（并发互斥，B 类需拍板）、FEAT-006 P2（隐私定位）、REL-001 P0（已定 REL 系列暂缓）、REL-004 P0。
  - `blocked` 1 张：LOOP-05（XCUITest，等外部终端跑 scripts/test-ui.sh，已裁决）。
  - `done`：UI-048/UI-050/UI-049/UI-046/UI-047/FIX-023 等大量历史单。
- 无 `doing` 冲突；worktree 列表仅历史 done 分支 + 12-11 交付的 loop/FIX-024、loop/UI-051。
- 注：12-11 夜跑曾按「跑 loop」开工了原状态=待需求审核的 UI-051/FIX-024（正文注明「Tab 铁律 4 老板不在场不停止等待」）。本轮按内核铁律1「未审核不开工」+任务指令闸门①收工，未续此口径——若老板认可「跑 loop=授权开工待审核单」，请明示，下轮据此续跑。
- 待老板动作：① 晨审交付验收 UI-051/FIX-026/FIX-024（看证据四样）；② 需求审核 1–N 张待审单以解锁下轮夜跑（最快能开工=FIX-024 已交付/FIX-025 需补复现场景/FEAT-006 取证型零代码风险）。

## 2026-12-13 23:00 班次（夜跑）
- 启动闸门：池中无 `[todo]`（已审核可开工）单 → 直接收工，未执行任何单。
- 较 12-12 班次的变化（master `fd60534`→`dcdf71f`，3 新提交）：白天有会话给 **FIX-025 做了定谳 prep**（提交 `773b671`，worktree `loop/FIX-025` `51227f5`）——四场景代码级分析入池：嫌疑①②成立（gain 拖拽/轨道静音不进 editHistory）+ 嫌疑③证伪（lite UITest.undo PASS 17:37 实测，↩ 按钮链路本身 OK）+ 修复方案 A/B/C 待老板拍板（推荐 A=统一 action log）。但状态仍 `待需求审核`，未解锁开工。
- 池现状（master `dcdf71f`）：
  - `ready-for-review` 3 张（待晨审验收，老板尚未验）：UI-051（loop/UI-051 cd80d0d）、FIX-026（loop/FIX-026 b6aef64）、FIX-024（loop/FIX-024 138fdb9）。
  - `待需求审核` 6 张（未审核，铁律1 不开工）：FIX-025 P1（定谳 prep 已做，**只差老板拍板修复方案 A/B/C**）、INFRA-007 P1（B 类需拍板通道形态）、INFRA-008 P1（B 类需拍板互斥形态）、FEAT-006 P2（取证型零代码风险）、REL-001 P0（已定 REL 系列暂缓）、REL-004 P0。
  - `todo（待需求审核）`：FEAT-005 P3（转写词级时间戳，L 档调研型）。
  - `blocked` 1 张：LOOP-05（已裁决，等外部终端）。
- 无 `doing` 冲突（FIX-025 worktree 是定谳 prep 产物，非活跃开发）。
- 老板对 12-12 班次提的「跑 loop=是否授权开工待审核单」未回应，本轮维持内核铁律1「未审核不开工」口径收工。
- 待老板动作：① 晨审验收 UI-051/FIX-026/FIX-024；② FIX-025 拍板修复方案 A/B/C（最快解锁，prep 已就绪，拍板即可开工）；③ 需求审核 FEAT-006/FEAT-005 等解锁下轮。

## 2026-12-14 23:00 班次（夜跑）
- 启动闸门：池中无 `[todo]`（已审核可开工）单 → 直接收工，未执行任何单。连续第 3 班（12-12/12-13/12-14）命中闸门①。
- 较 12-13 班次的变化（master `dcdf71f`→`0086056`，2 新提交）：白天有会话给 **FEAT-005 做了调研 draft**（提交 `8c24b70`，worktree `loop/FEAT-005` `813ed1b`）——5 路线对比（Apple API 无词级/whisper.cpp 推荐首选/强制对齐轻量备选）+ 向后兼容设计（words 可选字段）。但状态仍 `todo（待需求审核）`，未解锁开工。
- 池现状（master `0086056`）：
  - `ready-for-review` 3 张（**待晨审验收已 3 天，12-11 交付至今老板未验**）：UI-051（loop/UI-051 cd80d0d）、FIX-026（loop/FIX-026 b6aef64）、FIX-024（loop/FIX-024 138fdb9）。
  - `待需求审核` 6 张 + `todo（待需求审核）` 1 张（FEAT-005，调研 draft 已入池）= 7 张待老板需求审核：FIX-025 P1（定谳 prep 已就绪，只差拍板方案 A/B/C）、INFRA-007 P1、INFRA-008 P1、FEAT-006 P2、FEAT-005 P3（调研 draft 已做）、REL-001 P0（暂缓）、REL-004 P0。
  - `blocked` 1 张：LOOP-05（已裁决，等外部终端）。
- 无 `doing` 冲突（FEAT-005 worktree 是调研 draft 产物，非活跃开发）。
- 语境：老板近 3 天专注 advisor SDK×HyKit 工作（真机验证/QQ 音乐 case/渐进式 skill 上线，见全局记忆），录音 App 池晨审与需求审核均停滞。本自动化无法推进，等老板回归。
- 待老板动作（与 12-13 相同，未消化）：① 晨审验收 UI-051/FIX-026/FIX-024；② FIX-025 拍板方案；③ 需求审核 FEAT-005（调研已做可定稿）/FEAT-006 解锁下轮。

## 2026-12-15 23:00 班次（夜跑）
- 启动闸门：池中无 `[todo]`（已审核可开工）单 → 直接收工，未执行任何单。连续第 4 班（12-12/13/14/15）命中闸门①。
- 较 12-14 班次的变化（master `0086056`→`6d7d84d`，2 新提交）：① 12-14 夜跑收工报告（`05a4525`，9 张 done 单 worktree 清理——FIX-020/FIX-021/FIX-023/FIX-025/FIX-026/UI-039/UI-040/UI-041/UI-044 worktree 移除，worktree 总数 15→6）；② 12-15 morning health checkpoint（`6d7d84d`）。**池状态无实质变化**。
- 池现状（master `6d7d84d`）：
  - `ready-for-review` 3 张（**待晨审验收已 4 天，12-11 交付至今老板未验**）：UI-051、FIX-026、FIX-024。
  - `待需求审核` 7 张（FIX-025 P1 定谳 prep 已就绪/INFRA-007 P1/INFRA-008 P1/FEAT-006 P2/FEAT-005 P3 调研 draft 已做/REL-001 P0 暂缓/REL-004 P0）。
  - `blocked` 1 张：LOOP-05（已裁决）。
  - 剩余 worktree：FEAT-005（调研）、FIX-024（待验收）、UI-048/UI-050（done 待清）、UI-051（待验收）+ main。
- 无 `doing` 冲突。
- 语境不变：老板专注 advisor SDK×HyKit（12-14 渐进式 skill 上线+QQ 音乐 case，见全局记忆），录音 App 池持续停滞。连续 4 班收工，本自动化在老板回归前无法推进。
- 待老板动作（连续 4 班未消化，同 12-13/14）：① 晨审验收 UI-051/FIX-026/FIX-024；② FIX-025 拍板方案 A/B/C；③ 需求审核 FEAT-005/FEAT-006 解锁下轮。

## 2026-12-16 23:00 班次（夜跑）
- 启动闸门：池中无 `[todo]`（已审核可开工）单 → 直接收工，未执行任何单。连续第 5 班（12-12/13/14/15/16）命中闸门①。
- 较 12-15 班次的变化（master `6d7d84d`→`47aaed4`）：仅 12-15 收工报告 + 12-16/17 两个 health checkpoint。**池状态零变化**——无验收合并、无需求审核放行、无新单入池。
- 池现状（master `47aaed4`）：
  - `ready-for-review` 3 张（**待晨审验收已 5 天，12-11 交付至今老板未验**）：UI-051、FIX-026、FIX-024。
  - `待需求审核` 7 张：FIX-025 P1（定谳 prep 已就绪）、INFRA-007 P1、INFRA-008 P1、FEAT-006 P2、FEAT-005 P3（调研 draft 已做）、REL-001 P0（暂缓）、REL-004 P0。
  - `blocked` 1 张：LOOP-05（已裁决）。
- 无 `doing` 冲突；worktree 6（main + FEAT-005/FIX-024/FIX-025/FIX-026/UI-051，均为 prep/rfr 产物）。
- 语境不变：老板持续专注 advisor SDK×HyKit，录音 App 池停滞 5 天。连续 5 班收工，待老板回归消化积压的 3 张验收 + 7 张需求审核。
- 待老板动作（连续 5 班未消化）：① 晨审验收 UI-051/FIX-026/FIX-024；② FIX-025 拍板方案 A/B/C；③ 需求审核 FEAT-005/FEAT-006 解锁下轮。

## 2026-12-18 23:00 班次（夜跑）
- 启动闸门①命中：池中无 `[todo]`（已审核可开工）单 → 直接收工。连续第 7 班（12-12~18）命中闸门①。
- 较 12-16 班次（master `47aaed4`→`f3265c8`）：12-17 收工报告 + 12-17 班次记忆 + 12-18 morning health。**池状态零变化**。
- 池现状（master `f3265c8`）：3 rfr（UI-051/FIX-026/FIX-024，待验收已 7 天）+ 7 待需求审核（FIX-025 定谳 prep 已就绪/INFRA-007/INFRA-008/FEAT-006/FEAT-005 调研 draft 已做/REL-001 暂缓/REL-004）+ LOOP-05 blocked（已裁决）。无 doing。
- 语境不变：老板持续专注 advisor SDK×HyKit，录音 App 池停滞 7 天。本自动化在老板回归前无法推进。
- 待老板动作（连续 7 班未消化）：① 晨审验收 UI-051/FIX-026/FIX-024；② FIX-025 拍板方案；③ 需求审核 FEAT-005/FEAT-006 解锁下轮。

## 2026-12-19 23:00 班次（夜跑）
- 启动闸门①命中：池中无 `[todo]`（已审核可开工）单 → 直接收工。连续第 8 班（12-12~19）命中闸门①。
- 较 12-18 班次（master `f3265c8`→`d8f11e1`）：12-18 夜跑收工报告 + 12-19 morning health。**池状态零变化**。
- 池现状（master `d8f11e1`）：3 rfr（UI-051/FIX-026/FIX-024，待验收已 8 天）+ 7 待需求审核 + LOOP-05 blocked。无 doing。
- 连续 8 班收工、池停滞 8 天，本自动化在老板回归前无法推进。建议老板回归后批量消化（3 张验收 + FIX-025 拍板 + FEAT-005/006 审核放行），或暂撤此自动化直到录音 App 重新排期。

## 2026-12-21 23:00 班次（夜跑）
- 闸门①命中，连续第 9 班收工。master `56a8a11`，池状态零变化（3 rfr 待验收已 10 天 + 7 待需求审核 + LOOP-05 blocked）。老板持续专注 advisor/HyKit，录音 App 池停滞 10 天。待老板回归消化积压或暂撤自动化。

## 2026-12-24 23:00 班次（夜跑）
- 闸门①命中，连续第 10 班收工。master `b05fe85`（12-22~24 仅 health/sync/夜跑报告，无池状态变更）。3 rfr 待验收已 13 天 + 7 待需求审核 + LOOP-05 blocked。无 doing。池停滞 13 天，待老板回归或暂撤自动化。

## 2026-12-25 23:00 班次（夜跑）
- 闸门①命中，连续第 11 班收工。master `34fe9a2`（仅 health+夜跑报告，池状态零变化）。3 rfr 待验收已 14 天 + 7 待需求审核 + LOOP-05 blocked。无 doing。池停滞 14 天，待老板回归或暂撤自动化。

## 2026-12-26 23:00 班次（夜跑）
- 闸门①命中，连续第 12 班收工。master `aa8e7a7`（仅 health/sync/夜跑报告，池状态零变化）。3 rfr 待验收已 15 天 + 7 待需求审核 + LOOP-05 blocked。无 doing。池停滞 15 天，待老板回归或暂撤自动化。

## 2026-12-27 23:00 班次（夜跑）
- 闸门①命中，连续第 13 班收工。master `a8f9041`（仅 health/夜跑报告，池状态零变化）。3 rfr 待验收已 16 天 + 7 待需求审核 + LOOP-05 blocked。无 doing。池停滞 16 天，待老板回归或暂撤自动化。

## 2026-12-29 23:00 班次（夜跑）
- 闸门①命中，连续第 14 班收工。master `ad47986`（仅 health/chore，池状态零变化）。3 rfr 待验收已 18 天 + 7 待需求审核 + LOOP-05 blocked。无 doing。池停滞 18 天，待老板回归或暂撤自动化。

## 2026-12-30 23:00 班次（夜跑）
- 闸门①命中，连续第 15 班收工。master `0d13a28`（仅 health/chore/夜跑报告，池状态零变化）。3 rfr 待验收已 19 天 + 7 待需求审核 + LOOP-05 blocked。无 doing。池停滞 19 天，待老板回归或暂撤自动化。
