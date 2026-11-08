import Cocoa

/// 电平表样式（UI-046 抽共享件）：一套绘制代码，主界面/编辑页各自注入样式参数。
/// 主界面默认样式 .legacy = UI-003 v3 现行规格逐值保留（主表零回归）；
/// 编辑页样式 .editorDBMeter = ardot「Loocap 主界面」frame 3:32 节点 43:37 规格
/// （2026-11-08 执行侧 batch_read 独立核对：容器 #13151A gap8 padding 8/8/10/10、
/// 标题 DB METER Inter Medium 9px #8A9096、刻度 0/-6/-12/-24/-48 Inter Regular 8px #6B7178 列宽16、
/// 声道条宽8 圆角2 槽底 #22262C、渐变 #F2BF40@0 → #5CC7A8@0.30 → #339985@1 垂直、无 tick 线/峰值读数/clip 指示节点）。
/// 字体注明：工程未内嵌 Inter（全仓无 NSFont(name:) 用法），按尺寸/字重/色值以系统字体近似。
struct MeterStyle {
    let title: String
    let titleFont: NSFont
    let titleColor: NSColor
    let titleKern: CGFloat
    let dbTicks: [Float]
    let tickLabelFont: NSFont
    let tickLabelColorActive: NSColor
    let tickLabelColorInactive: NSColor
    let showsTickLines: Bool
    let labelAreaWidth: CGFloat
    let tickLength: CGFloat
    let tickGap: CGFloat
    let barWidth: CGFloat
    let barGap: CGFloat
    let fillWidth: CGFloat
    let slotColor: NSColor
    let slotFillAlpha: CGFloat
    let slotStrokeColor: NSColor?
    let gradBottom: NSColor
    let gradMid: NSColor
    let gradMidLocation: CGFloat
    let gradTop: NSColor
    /// legacy：峰值线进顶部 5% 区转顶部色；ardot：恒白
    let peakLineFollowsTopColor: Bool
    let channelLabelFont: NSFont
    let channelLabelColorActive: NSColor
    let channelLabelColorInactive: NSColor
    let showsPeakValueReadout: Bool
    let showsClipIndicator: Bool
    /// dB 尺度底（0dB 恒在顶）；ardot 刻度到 -48，几何与刻度对齐取 -48
    let minDB: Float
    let containerBackground: NSColor
    let containerCornerRadius: CGFloat
    /// 电平条区距容器顶（需容纳标题绘制）；距底（需容纳 L/R 标签）
    let topPadding: CGFloat
    let bottomPadding: CGFloat

    /// 主界面现行样式（UI-003 v3 / UI-008 / UI-011 逐值保留，勿动）
    static let legacy = MeterStyle(
        title: "电平表".localized,
        titleFont: .systemFont(ofSize: 10, weight: .semibold),
        titleColor: NSColor(hex: "#C2C2C2"),
        titleKern: 3.5,
        dbTicks: [0, -3, -6, -12, -24, -48],
        tickLabelFont: .monospacedDigitSystemFont(ofSize: 8, weight: .regular),
        tickLabelColorActive: IndustrialColors.onSurfaceVariant.withAlphaComponent(0.55),
        tickLabelColorInactive: IndustrialColors.onSurfaceVariant.withAlphaComponent(0.3),
        showsTickLines: true,
        labelAreaWidth: 20,
        tickLength: 4,
        tickGap: 2,
        barWidth: 10,
        barGap: 4,
        fillWidth: 6,
        slotColor: NSColor(hex: "#171717"),
        slotFillAlpha: 0.90,
        slotStrokeColor: NSColor.white.withAlphaComponent(0.10),
        gradBottom: NSColor(hex: "#10B981"),
        gradMid: NSColor(hex: "#34D399"),
        gradMidLocation: 0.5,
        gradTop: NSColor(hex: "#FBBF24"),
        peakLineFollowsTopColor: true,
        channelLabelFont: .monospacedDigitSystemFont(ofSize: 10, weight: .bold),
        channelLabelColorActive: NSColor(hex: "#A3A3A3").withAlphaComponent(0.95),
        channelLabelColorInactive: NSColor(hex: "#A3A3A3").withAlphaComponent(0.35),
        showsPeakValueReadout: true,
        showsClipIndicator: true,
        minDB: -60,
        containerBackground: IndustrialColors.surfaceContainerLow,
        containerCornerRadius: IndustrialCornerRadius.sm,
        topPadding: 24,
        bottomPadding: 20
    )

    /// 编辑页 DB METER（ardot 节点 43:37，规格见类头注释）
    static let editorDBMeter = MeterStyle(
        title: "DB METER",
        titleFont: .systemFont(ofSize: 9, weight: .medium),
        titleColor: NSColor(hex: "#8A9096"),
        titleKern: 0,
        dbTicks: [0, -6, -12, -24, -48],
        tickLabelFont: .systemFont(ofSize: 8, weight: .regular),
        tickLabelColorActive: NSColor(hex: "#6B7178"),
        tickLabelColorInactive: NSColor(hex: "#6B7178"),
        showsTickLines: false,
        labelAreaWidth: 16,
        tickLength: 0,
        tickGap: 0,
        barWidth: 8,
        barGap: 4,
        fillWidth: 8,
        slotColor: NSColor(hex: "#22262C"),
        slotFillAlpha: 1.0,
        slotStrokeColor: nil,
        gradBottom: NSColor(hex: "#339985"),
        gradMid: NSColor(hex: "#5CC7A8"),
        gradMidLocation: 0.3,
        gradTop: NSColor(hex: "#F2BF40"),
        peakLineFollowsTopColor: false,
        channelLabelFont: .systemFont(ofSize: 9, weight: .medium),
        channelLabelColorActive: NSColor(hex: "#8A9096"),
        channelLabelColorInactive: NSColor(hex: "#8A9096"),
        showsPeakValueReadout: false,
        showsClipIndicator: false,
        minDB: -48,
        containerBackground: NSColor(hex: "#13151A"),
        containerCornerRadius: 0,
        // ardot padding 8/8/10/10 为容器内边距；标题/L/R 标签浮动绘制在其上方/下方，
        // 几何上取能容纳二者的值（标题 ~15px + gap、标签 ~11px + gap 6）
        topPadding: 20,
        bottomPadding: 18
    )
}

/// Right-side vertical level meter card — L/R channels, segmented LED style, dB scale, peak hold
/// REQ-2.0-04: Full UI optimization with professional audio tool standards
/// Layout (left to right): dB scale text + tick lines + LED bar L + gap + LED bar R
/// UI-046: 样式参数化（MeterStyle），一套绘制代码服务主界面 .legacy 与编辑页 .editorDBMeter
class LevelMeterCardView: NSView {

    private let style: MeterStyle

    // MARK: - Properties
    private var leftLevel: Float = 0.0
    private var rightLevel: Float = 0.0
    private var hasAudioData = false
    private var leftPeak: Float = 0.0
    private var rightPeak: Float = 0.0
    private var peakHoldTime: TimeInterval = 1.5  // REQ: 1.5s hold time
    private var peakDecayRate: Float = 0.08       // REQ: easeOut decay (exponential)
    private var leftPeakTimestamp: Date?
    private var rightPeakTimestamp: Date?

    // Clip indicator state
    private var clipTriggered: Bool = false
    private var clipTimestamp: Date?
    private let clipHoldDuration: TimeInterval = 3.0  // REQ: 3s clip hold

    // dB scale range — REQ: maxDB = 0 (0dB at top)；minDB 由样式给出（legacy -60 / 编辑页 -48）
    private var minDB: Float { style.minDB }
    private let maxDB: Float = 0

    // Layout constants — 由样式注入（值见 MeterStyle）
    private var barWidth: CGFloat { style.barWidth }
    private var fillWidth: CGFloat { style.fillWidth }
    private var barGap: CGFloat { style.barGap }
    private var labelAreaWidth: CGFloat { style.labelAreaWidth }
    private var tickLength: CGFloat { style.tickLength }
    private var tickGap: CGFloat { style.tickGap }
    private var topPadding: CGFloat { style.topPadding }
    private var bottomPadding: CGFloat { style.bottomPadding }

    // Clip indicator size
    private let clipSize: CGFloat = 6           // REQ: 6x6px clip indicator

    // 渐变（由样式注入；legacy=UI-003 v3 Figma 渐变，编辑页=ardot 43:47 渐变 stops）
    private var gradBottom: NSColor { style.gradBottom }
    private var gradMid: NSColor { style.gradMid }
    private var gradTop: NSColor { style.gradTop }
    private let ledRed = NSColor(hex: "#FF3B30")  // 仅用于实际削波指示（UI-002：红色只用于实际峰值/削波）

    // MARK: - Initialization
    /// UI-046: 样式注入入口（不传 = .legacy，主界面调用方行为与历史完全一致）
    init(frame frameRect: NSRect = .zero, style: MeterStyle = .legacy) {
        self.style = style
        super.init(frame: frameRect)
        setupView()
    }

    required init?(coder: NSCoder) {
        self.style = .legacy
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        wantsLayer = true
        layer?.backgroundColor = style.containerBackground.cgColor
        layer?.cornerRadius = style.containerCornerRadius
        layer?.borderWidth = 0
        setAccessibilityLabel("未监测".localized)
    }

    // MARK: - Public Methods

    func updateLevels(left: Float, right: Float) {
        hasAudioData = true
        setAccessibilityLabel("实时电平".localized)
        let now = Date()
        let targetLeft = max(0, min(1, left))
        let targetRight = max(0, min(1, right))

        let attackRate: Float = 0.8
        let releaseRate: Float = 0.12

        leftLevel += (targetLeft > leftLevel)
            ? (targetLeft - leftLevel) * attackRate
            : (targetLeft - leftLevel) * releaseRate
        rightLevel += (targetRight > rightLevel)
            ? (targetRight - rightLevel) * attackRate
            : (targetRight - rightLevel) * releaseRate

        updatePeak(level: leftLevel, peak: &leftPeak, timestamp: &leftPeakTimestamp, now: now)
        updatePeak(level: rightLevel, peak: &rightPeak, timestamp: &rightPeakTimestamp, now: now)

        // REQ: Clip detection — trigger when level >= 1.0 (0dB)
        if leftLevel >= 1.0 || rightLevel >= 1.0 {
            clipTriggered = true
            clipTimestamp = now
        }

        // REQ: Auto-clear clip after 3 seconds
        if clipTriggered, let ts = clipTimestamp, now.timeIntervalSince(ts) > clipHoldDuration {
            clipTriggered = false
            clipTimestamp = nil
        }

        needsDisplay = true
    }

    func updateLevel(_ level: Float) {
        updateLevels(left: level, right: level)
    }

    func reset() {
        hasAudioData = false
        setAccessibilityLabel("未监测".localized)
        leftLevel = 0; rightLevel = 0
        leftPeak = 0; rightPeak = 0
        leftPeakTimestamp = nil; rightPeakTimestamp = nil
        clipTriggered = false; clipTimestamp = nil
        needsDisplay = true
    }

    // MARK: - Mouse Events (Clip reset)

    override func mouseDown(with event: NSEvent) {
        guard style.showsClipIndicator else { return super.mouseDown(with: event) }
        let location = convert(event.locationInWindow, from: nil)
        let clipRect = clipIndicatorRect()
        // REQ: Expand click area to 12x12 for usability
        let expandedClipRect = clipRect.insetBy(dx: -3, dy: -3)
        if expandedClipRect.contains(location) && clipTriggered {
            clipTriggered = false
            clipTimestamp = nil
            needsDisplay = true
            return
        }
        super.mouseDown(with: event)
    }

    // MARK: - Drawing

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        // macOS coordinate system: y=0 at bottom, y increases upward
        // meterBottom = top of meter area (higher y), meterTop = bottom of meter area (lower y)
        let meterTop = bottomPadding          // bottom of meter bars (lower y)
        let meterBottom = bounds.height - topPadding  // top of meter bars (higher y)
        let meterHeight = meterBottom - meterTop
        guard meterHeight > 20 else { return }

        // Calculate layout: content centered; 刻度列与条之间的间隙——legacy 有 tick 线，ardot 直接 gap 4（43:39）
        let interGap: CGFloat = style.showsTickLines ? tickLength + tickGap : 4
        let totalBarsWidth = barWidth * 2 + barGap
        let totalContentWidth = labelAreaWidth + interGap + totalBarsWidth
        let contentStartX = (bounds.width - totalContentWidth) / 2
        let barsStartX = contentStartX + labelAreaWidth + interGap

        // 0. 顶部标题（legacy「电平表」/ 编辑页「DB METER」）
        drawTitle()

        // 1. Draw background slots
        drawBarSlot(x: barsStartX, meterTop: meterTop, meterHeight: meterHeight)
        drawBarSlot(x: barsStartX + barWidth + barGap, meterTop: meterTop, meterHeight: meterHeight)

        // 2. Draw L/R channel gradient fills (fill from bottom up)
        if hasAudioData {
            drawGradientChannel(level: leftLevel, peak: leftPeak, x: barsStartX, meterTop: meterTop, meterHeight: meterHeight)
            drawGradientChannel(level: rightLevel, peak: rightPeak, x: barsStartX + barWidth + barGap, meterTop: meterTop, meterHeight: meterHeight)
        }

        // 3. Draw dB scale (text + tick lines)
        drawDBScale(labelX: contentStartX, tickEndX: barsStartX - (style.showsTickLines ? tickGap : 0), meterTop: meterTop, meterBottom: meterBottom, meterHeight: meterHeight)

        // 4. Draw L/R labels below bars
        drawChannelLabels(barsStartX: barsStartX, meterTop: meterTop)

        if hasAudioData {
            if style.showsPeakValueReadout {
                drawPeakValue(barsStartX: barsStartX, meterTop: meterTop)
            }
            if style.showsClipIndicator {
                drawClipIndicator(barsStartX: barsStartX, meterBottom: meterBottom)
            }
        }
        // UI-008（2026-10-12 老板定）：「未监测」浮层文字已删——未监测态用置灰空条表达，AX 标签保留
    }

    // MARK: - Title

    /// legacy（UI-011 B 仪表标准式）：10pt semibold + kern 3.5 + #C2C2C2；编辑页：ardot Medium 9px #8A9096 无字距
    private func drawTitle() {
        let kern = style.titleKern
        let attrs: [NSAttributedString.Key: Any] = [
            .font: style.titleFont,
            .foregroundColor: style.titleColor,
            .kern: kern
        ]
        let text = style.title
        // kern 会在末尾多出一个字距宽度，视觉居中需扣掉
        let size = (text as NSString).size(withAttributes: attrs)
        (text as NSString).draw(at: NSPoint(x: (bounds.width - (size.width - kern)) / 2,
                                            y: bounds.height - size.height - 6), withAttributes: attrs)
    }

    // MARK: - Bar Slot & Gradient Fill

    /// 槽底：legacy #171717@0.90 + 白@0.10 描边（Figma §3）；编辑页 #22262C 不透明无描边（ardot 43:46）
    private func drawBarSlot(x: CGFloat, meterTop: CGFloat, meterHeight: CGFloat) {
        let slotRect = NSRect(x: x, y: meterTop, width: barWidth, height: meterHeight)
        let path = NSBezierPath(roundedRect: slotRect, xRadius: 2, yRadius: 2)
        style.slotColor.withAlphaComponent(style.slotFillAlpha).setFill()
        path.fill()
        if let strokeColor = style.slotStrokeColor {
            strokeColor.setStroke()
            path.lineWidth = 1
            path.stroke()
        }
    }

    /// 渐变填充：mid 色位置由样式给出（legacy 0.5 / ardot 0.3）
    private func drawGradientChannel(level: Float, peak: Float, x: CGFloat, meterTop: CGFloat, meterHeight: CGFloat) {
        let fillHeight = CGFloat(level) * meterHeight
        let fillX = x + (barWidth - fillWidth) / 2

        if fillHeight > 0 {
            let clipPath = NSBezierPath(roundedRect: NSRect(x: fillX, y: meterTop + 1, width: fillWidth, height: fillHeight), xRadius: 2, yRadius: 2)
            NSGraphicsContext.saveGraphicsState()
            clipPath.addClip()
            // 渐变绘制在整个槽高上（颜色位置对应 dB 范围），clip 只显示底部填充
            let gradient = NSGradient(colorsAndLocations:
                (gradBottom, 0.0),
                (gradMid, CGFloat(style.gradMidLocation)),
                (gradTop, 1.0)
            )
            gradient?.draw(in: NSRect(x: fillX, y: meterTop + 1, width: fillWidth, height: meterHeight - 2), angle: 90)
            NSGraphicsContext.restoreGraphicsState()
        }

        // 峰值保持横线（legacy：白 / 顶部峰值转黄；编辑页：恒白短线）
        if peak > 0.01 {
            drawPeakHoldLine(peak: peak, x: x, meterTop: meterTop, meterHeight: meterHeight)
        }
    }

    /// Peak hold line — 2px；legacy 白@0.9（峰值进顶部 5% 区转顶部色），编辑页恒白
    private func drawPeakHoldLine(peak: Float, x: CGFloat, meterTop: CGFloat, meterHeight: CGFloat) {
        let peakY = meterTop + CGFloat(peak) * meterHeight
        let peakColor: NSColor
        if style.peakLineFollowsTopColor && peak >= 0.95 {
            peakColor = gradTop
        } else {
            peakColor = NSColor.white.withAlphaComponent(0.9)
        }
        peakColor.setStroke()
        let peakLine = NSBezierPath()
        peakLine.lineWidth = 2.0
        peakLine.move(to: NSPoint(x: x + 1, y: peakY))
        peakLine.line(to: NSPoint(x: x + barWidth - 1, y: peakY))
        peakLine.stroke()
    }

    // MARK: - dB Scale Drawing

    /// Draw dB scale with 0dB at top; reserve red for actual peaks and clipping.
    private func drawDBScale(labelX: CGFloat, tickEndX: CGFloat, meterTop: CGFloat, meterBottom: CGFloat, meterHeight: CGFloat) {
        let dbValues = style.dbTicks

        let tickColor = IndustrialColors.onSurfaceVariant.withAlphaComponent(0.2)

        for db in dbValues {
            // 0dB at top (meterBottom), minDB at bottom (meterTop)
            // normalized: 0dB → 1.0, minDB → 0.0
            let normalized = (db - minDB) / (maxDB - minDB)
            let y = meterTop + CGFloat(normalized) * meterHeight

            let labelColor = hasAudioData ? style.tickLabelColorActive : style.tickLabelColorInactive

            let labelAttrs: [NSAttributedString.Key: Any] = [
                .font: style.tickLabelFont,
                .foregroundColor: labelColor
            ]

            // dB text (right-aligned within label area)
            let label = db == 0 ? " 0" : "\(Int(db))"
            let size = label.size(withAttributes: labelAttrs)
            let textX = labelX + labelAreaWidth - size.width - 1
            label.draw(at: NSPoint(x: textX, y: y - size.height / 2), withAttributes: labelAttrs)

            // Tick line（legacy 专属；编辑页无 tick 线节点）
            if style.showsTickLines {
                tickColor.setStroke()
                let tick = NSBezierPath()
                tick.lineWidth = 0.5
                tick.move(to: NSPoint(x: labelX + labelAreaWidth, y: y))
                tick.line(to: NSPoint(x: tickEndX, y: y))
                tick.stroke()
            }
        }
    }

    // MARK: - Channel Labels

    /// Draw L/R labels below bars — legacy: mono 10px w700 #A3A3A3；编辑页: Medium 9px #8A9096
    private func drawChannelLabels(barsStartX: CGFloat, meterTop: CGFloat) {
        let labelColor = hasAudioData ? style.channelLabelColorActive : style.channelLabelColorInactive
        let lAttrs: [NSAttributedString.Key: Any] = [
            .font: style.channelLabelFont,
            .foregroundColor: labelColor
        ]
        let rAttrs: [NSAttributedString.Key: Any] = [
            .font: style.channelLabelFont,
            .foregroundColor: labelColor
        ]

        let lSize = "L".size(withAttributes: lAttrs)
        let rSize = "R".size(withAttributes: rAttrs)

        // REQ: 6px gap between label and bar bottom — labels below bars
        let labelY = meterTop - 6 - lSize.height
        "L".draw(at: NSPoint(x: barsStartX + (barWidth - lSize.width) / 2, y: labelY), withAttributes: lAttrs)
        "R".draw(at: NSPoint(x: barsStartX + barWidth + barGap + (barWidth - rSize.width) / 2, y: labelY), withAttributes: rAttrs)
    }

    // MARK: - Peak Value Display（legacy 专属；编辑页 ardot 规格无此元素）

    /// Draw peak dB value at bottom (REQ: monospacedDigit 9px, dynamic color)
    private func drawPeakValue(barsStartX: CGFloat, meterTop: CGFloat) {
        // REQ: Display higher of L/R peak
        let peakLevel = max(leftLevel, rightLevel)
        guard peakLevel > 0.001 else { return }

        // Convert level to dB
        let peakDB: Float
        if peakLevel <= 0 {
            peakDB = minDB
        } else {
            peakDB = 20 * log10(peakLevel)
        }
        let clampedDB = max(minDB, min(0, peakDB))

        // REQ: Color based on level — UI-003 v3 无红段：危险 #FBBF24、偏高 #34D399、正常灰
        let valueColor: NSColor
        if clampedDB > -3 {
            valueColor = gradTop           // Danger (> -3dB) — 顶黄（无红段）
        } else if clampedDB > -6 {
            valueColor = gradMid           // High (-6 ~ -3dB)
        } else {
            valueColor = IndustrialColors.onSurfaceVariant  // Normal (< -6dB)
        }

        let valueAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 9, weight: .medium),
            .foregroundColor: valueColor
        ]

        // Format: -XX.X
        let valueText = String(format: "%.1f", clampedDB)
        let valueSize = valueText.size(withAttributes: valueAttrs)

        // Center below the bars in bottom padding area
        let centerX = barsStartX + barWidth + barGap / 2
        let valueX = centerX - valueSize.width / 2
        let valueY: CGFloat = 6  // Near the very bottom of the view

        valueText.draw(at: NSPoint(x: valueX, y: valueY), withAttributes: valueAttrs)
    }

    // MARK: - Clip Indicator（legacy 专属；编辑页 ardot 规格无此元素）

    /// Calculate clip indicator rect (at top of bars)
    private func clipIndicatorRect() -> NSRect {
        let meterBottom = bounds.height - topPadding
        let interGap: CGFloat = style.showsTickLines ? tickLength + tickGap : 4
        let totalBarsWidth = barWidth * 2 + barGap
        let totalContentWidth = labelAreaWidth + interGap + totalBarsWidth
        let contentStartX = (bounds.width - totalContentWidth) / 2
        let barsStartX = contentStartX + labelAreaWidth + interGap
        let centerX = barsStartX + barWidth + barGap / 2
        // Clip indicator sits just above the top of the meter bars
        return NSRect(x: centerX - clipSize / 2, y: meterBottom + 2, width: clipSize, height: clipSize)
    }

    /// Draw Clip indicator (REQ: 6x6 red square, 3s hold, click to reset)
    private func drawClipIndicator(barsStartX: CGFloat, meterBottom: CGFloat) {
        let centerX = barsStartX + barWidth + barGap / 2
        // Clip indicator at top of meter area
        let clipRect = NSRect(x: centerX - clipSize / 2, y: meterBottom + 2, width: clipSize, height: clipSize)

        if clipTriggered {
            // REQ: Bright red when triggered
            ledRed.setFill()
        } else {
            IndustrialColors.onSurfaceVariant.withAlphaComponent(0.15).setFill()
        }
        NSBezierPath(rect: clipRect).fill()
    }

    // MARK: - Private Helpers

    /// Update peak with easeOut decay (REQ: non-linear decay)
    private func updatePeak(level: Float, peak: inout Float, timestamp: inout Date?, now: Date) {
        if level > peak {
            peak = level
            timestamp = now
        } else if let ts = timestamp, now.timeIntervalSince(ts) > peakHoldTime {
            // REQ: easeOut decay (exponential, not linear)
            peak *= 0.92
            if peak < 0.01 {
                peak = 0
                timestamp = nil
            }
        }
    }
}
