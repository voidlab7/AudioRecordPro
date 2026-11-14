// UI-024 硬验证 harness — 切割点快捷删除（删左/删右 = DeleteSelectionCommand 参数组合口径）
// 锁定 UI 层（EditorViewController.performDeleteSplitSide）的区间换算：
//   删左 = [0, split)；删右 = [split, total)。切分点重置/按钮置灰属视图状态，lite 通道覆盖。
// 复跑（仓库根）：
//   python3 -c "import wave,math,struct; f=wave.open('/tmp/ui023_src.wav','w'); f.setnchannels(1); f.setsampwidth(2); f.setframerate(48000); [f.writeframesraw(struct.pack('<h', int(12000*math.sin(2*math.pi*440*i/48000)))) for i in range(96000)]; f.close()"
//   mkdir -p /tmp/ui024_h && cp e2e/harness/ui024_delete_split_side_harness.swift /tmp/ui024_h/main.swift
//   swiftc /tmp/ui024_h/main.swift AudioRecordKit/Sources/Utils/*.swift \
//     AudioRecordApp/Sources/Views/DeleteSelectionCommand.swift -o /tmp/ui024_h/harness && /tmp/ui024_h/harness
// 通过判据：8 项断言 ALL PASS + afinfo /tmp/ui024_right.wav = 0.500000s。
// ⚠️ harness 写 wav 必须用 do 块让 AVAudioFile 出作用域（否则 header 不 flush，afinfo 读 0 帧——UI-020 同款坑）。

import Foundation
import AVFoundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    print(cond ? "PASS  \(name)" : "FAIL  \(name)")
    if !cond { failures += 1 }
}

// ---- 载入源（2s 48kHz mono float32，96000 帧；split @ 0.5s = 24000 帧）----
let srcURL = URL(fileURLWithPath: "/tmp/ui023_src.wav")
let file = try! AVAudioFile(forReading: srcURL)
let fmt = file.processingFormat
let src = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: AVAudioFrameCount(file.length))!
try! file.read(into: src)
let ch0 = src.floatChannelData![0]
check(Int(src.frameLength) == 96000, "源样本数 96000")
let splitTime: TimeInterval = 0.5
let totalDuration = Double(src.frameLength) / fmt.sampleRate

// ---- 1. UI-024 删左口径 [0, split)：2.0s → 1.5s（72000 帧），保留段 = 原 [24000..) 逐位 ----
let leftCmd = DeleteSelectionCommand(startTime: 0, endTime: splitTime,
                                     sampleRate: fmt.sampleRate, totalFrames: src.frameLength)
let leftRet = leftCmd.execute(on: src)
check(leftRet != nil, "删左 execute([0, 0.5s)) 成功")
check(Int(leftRet?.frameLength ?? 0) == 72000, "删左后 72000 帧 (实际 \(leftRet?.frameLength ?? 0))")
if let l = leftRet {
    let lo = l.floatChannelData![0]
    var lMatch = true
    for i in 0..<72000 where lo[i] != ch0[24000 + i] { lMatch = false; break }
    check(lMatch, "删左保留段 72000 样本逐位保真（原 [24000,96000) 无漂移）")
}

// ---- 2. 删左 undo → 96000 帧逐位还原 ----
let leftUndo = leftCmd.undo(on: leftRet!)
check(leftUndo != nil && Int(leftUndo!.frameLength) == 96000, "删左 undo 还原 96000 帧")
if let u = leftUndo {
    let uo = u.floatChannelData![0]
    var uMatch = true
    for i in 0..<96000 where uo[i] != ch0[i] { uMatch = false; break }
    check(uMatch, "删左 undo 后逐位还原")
}

// ---- 3. UI-024 删右口径 [split, total)：删 0.5s→2.0s 段，剩 0.5s（24000 帧），保留段 = 原 [0,24000) 逐位 ----
let rightCmd = DeleteSelectionCommand(startTime: splitTime, endTime: totalDuration,
                                      sampleRate: fmt.sampleRate, totalFrames: src.frameLength)
let rightRet = rightCmd.execute(on: src)
check(rightRet != nil, "删右 execute([0.5s, 2.0s)) 成功")
check(Int(rightRet?.frameLength ?? 0) == 24000, "删右后 24000 帧 (实际 \(rightRet?.frameLength ?? 0))")
if let r = rightRet {
    let ro = r.floatChannelData![0]
    var rMatch = true
    for i in 0..<24000 where ro[i] != ch0[i] { rMatch = false; break }
    check(rMatch, "删右保留段 24000 样本逐位保真（原 [0,24000) 无漂移）")
}

// ---- 4. 删右落盘（外部 afinfo）----
try? FileManager.default.removeItem(at: URL(fileURLWithPath: "/tmp/ui024_right.wav"))
// AVAudioFile 必须出作用域析构才 flush header（UI-020 教训）
do {
    let w = try! AVAudioFile(forWriting: URL(fileURLWithPath: "/tmp/ui024_right.wav"),
                             settings: rightRet!.format.settings,
                             commonFormat: .pcmFormatFloat32, interleaved: false)
    try! w.write(from: rightRet!)
}

print(failures == 0 ? "\nALL PASS" : "\n\(failures) FAILURES")
exit(failures == 0 ? 0 : 1)
