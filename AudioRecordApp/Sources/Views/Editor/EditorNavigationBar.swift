import Cocoa
import AVFoundation

// MARK: - Delegate Protocol
protocol EditorNavigationBarDelegate: AnyObject {
    func editorNavigationBarDidTapBack(_ bar: EditorNavigationBar)
    func editorNavigationBarDidTapUndo(_ bar: EditorNavigationBar)
    func editorNavigationBarDidTapRedo(_ bar: EditorNavigationBar)
    func editorNavigationBarDidSelectTool(_ bar: EditorNavigationBar, tool: EditorToolType)
}

// MARK: - EditorNavigationBar
/// 编辑器导航栏 — UI-024 全量对齐 ardot 设计稿（2026-11-15）：
/// 无边框线性图标（常态无底色、hover 才出底色）、按功能分组、组间分隔线；激活工具=青绿着色
/// 布局: ↩ ↪ | C|Ɔ切分 ⋮[删左 ]⋮删右 | 音波⊘静音 🗑删除
/// （返回键按稿移除；裁剪/标准化/淡入淡出不在稿中，功能代码保留、工具栏不显示）
class EditorNavigationBar: NSView {

    // MARK: - UI Components
    private let undoButton = IndustrialCompactIconButton(symbol: "↩")
    private let redoButton = IndustrialCompactIconButton(symbol: "↪")
    private let separatorView2 = NSView()
    private var toolButtons: [EditorToolType: IndustrialCompactIconButton] = [:]
    private let bottomSeparator = CALayer()

    /// UI-024: 按设计稿分两组——切割组合 | 静音裁剪+删除
    private let toolGroups: [[EditorToolType]] = [
        [.split, .deleteSplitLeft, .deleteSplitRight],
        [.silenceTrim, .delete],
    ]
    
    // MARK: - Properties
    weak var delegate: EditorNavigationBarDelegate?
    private var selectedTool: EditorToolType?
    
    // MARK: - Initialization
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        wantsLayer = true
        // UI-044: 菜单/工具栏底色对齐设计稿
        layer?.backgroundColor = IndustrialColors.editorToolbarSurface.cgColor
        
        bottomSeparator.backgroundColor = IndustrialColors.editorDivider.cgColor
        layer?.addSublayer(bottomSeparator)
        
        setupButtons()
        setupConstraints()
    }
    
    private func setupButtons() {
        // 撤销/重做（UI-024: ard ot 设计稿原始帧图标，裸图标无常态底块）
        undoButton.translatesAutoresizingMaskIntoConstraints = false
        undoButton.isEnabled = false
        undoButton.hasRestingBackground = false
        if let img = Self.templateImage(named: "icon-undo") { undoButton.setImage(img) }
        undoButton.onClick = { [weak self] in
            guard let self else { return }
            self.delegate?.editorNavigationBarDidTapUndo(self)
        }
        addSubview(undoButton)

        redoButton.translatesAutoresizingMaskIntoConstraints = false
        redoButton.isEnabled = false
        redoButton.hasRestingBackground = false
        if let img = Self.templateImage(named: "icon-redo") { redoButton.setImage(img) }
        redoButton.onClick = { [weak self] in
            guard let self else { return }
            self.delegate?.editorNavigationBarDidTapRedo(self)
        }
        addSubview(redoButton)

        // 分隔线 2（撤销/重做组与工具组之间）
        setupSeparator(separatorView2)
        
        // 编辑工具图标（UI-024: 只创建设计稿内的工具；裁剪/标准化/淡入淡出功能代码保留但工具栏不显示）
        for tool in toolGroups.flatMap({ $0 }) {
            let button = IndustrialCompactIconButton(symbol: "")
            button.hasRestingBackground = false
            if let custom = Self.designIcon(for: tool) {
                button.setImage(custom)
            } else if let image = NSImage(systemSymbolName: tool.iconName, accessibilityDescription: tool.rawValue.localized) {
                let config = NSImage.SymbolConfiguration(pointSize: 13, weight: .medium)
                button.setImage(image.withSymbolConfiguration(config))
            }
            button.toolTip = tool.rawValue.localized  // REL-003: rawValue=中文 key，显示点走本地化
            button.translatesAutoresizingMaskIntoConstraints = false
            button.onClick = { [weak self] in
                guard let self else { return }
                self.selectTool(tool)
                self.delegate?.editorNavigationBarDidSelectTool(self, tool: tool)
            }
            addSubview(button)
            toolButtons[tool] = button
        }
    }
    
    @discardableResult
    private func setupSeparator(_ sep: NSView = NSView()) -> NSView {
        sep.wantsLayer = true
        // UI-044: 组间分隔线对齐设计稿（较亮灰）
        sep.layer?.backgroundColor = IndustrialColors.editorDividerStrong.cgColor
        sep.translatesAutoresizingMaskIntoConstraints = false
        addSubview(sep)
        return sep
    }
    
    private func setupConstraints() {
        // 设计稿布局（2026-11-15）: ↩ ↪ | 切分 删左 删右 | 静音裁剪 删除
        var all: [NSLayoutConstraint] = [
            undoButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            undoButton.centerYAnchor.constraint(equalTo: centerYAnchor),

            redoButton.leadingAnchor.constraint(equalTo: undoButton.trailingAnchor, constant: 2),
            redoButton.centerYAnchor.constraint(equalTo: centerYAnchor),

            separatorView2.leadingAnchor.constraint(equalTo: redoButton.trailingAnchor, constant: 6),
            separatorView2.centerYAnchor.constraint(equalTo: centerYAnchor),
            separatorView2.widthAnchor.constraint(equalToConstant: 1),
            separatorView2.heightAnchor.constraint(equalToConstant: 18),
        ]

        // UI-026: 工具按功能分组布局；UI-024: 组数动态（3 组 2 线），分隔线按需创建
        var prevView: NSView = separatorView2
        var isAfterSeparator = true
        for (groupIndex, group) in toolGroups.enumerated() {
            for tool in group {
                guard let button = toolButtons[tool] else { continue }
                all.append(button.leadingAnchor.constraint(equalTo: prevView.trailingAnchor, constant: isAfterSeparator ? 6 : 2))
                all.append(button.centerYAnchor.constraint(equalTo: centerYAnchor))
                prevView = button
                isAfterSeparator = false
            }
            if groupIndex < toolGroups.count - 1 {
                let sep = setupSeparator()
                all.append(sep.leadingAnchor.constraint(equalTo: prevView.trailingAnchor, constant: 6))
                all.append(sep.centerYAnchor.constraint(equalTo: centerYAnchor))
                all.append(sep.widthAnchor.constraint(equalToConstant: 1))
                all.append(sep.heightAnchor.constraint(equalToConstant: 18))
                prevView = sep
                isAfterSeparator = true
            }
        }
        NSLayoutConstraint.activate(all)
    }
    
    override func layout() {
        super.layout()
        bottomSeparator.frame = CGRect(x: 0, y: 0, width: bounds.width, height: 1)
    }
    
    // MARK: - Public Methods

    func setFileName(_ name: String) {
        // 文件名不再在导航栏中显示（空间让给工具图标）
    }

    /// 设置完整文件信息（V2.1 文件联动）
    /// 显示: 文件名 | 时长 | 采样率·位深·声道 | 大小
    func setFileInfo(_ file: RecordedFileInfo, format: AVAudioFormat? = nil) {
        // 在 backButton 右侧或状态栏中显示信息
        // 当前导航栏空间紧张，文件信息通过 EditorStatusBar 展示
        // 此方法预留用于未来扩展或 tooltip
    }
    
    func updateUndoRedoState(canUndo: Bool, canRedo: Bool) {
        undoButton.isEnabled = canUndo
        redoButton.isEnabled = canRedo
    }

    func setToolEnabled(_ tool: EditorToolType, enabled: Bool) {
        toolButtons[tool]?.isEnabled = enabled
    }

    func setAllToolsEnabled(_ enabled: Bool) {
        for button in toolButtons.values {
            button.isEnabled = enabled
        }
    }

    /// UI-024: 切割点快捷删除可用性——无切分点时「删左/删右」置灰
    func updateSplitDeleteState(hasSplit: Bool) {
        toolButtons[.deleteSplitLeft]?.isEnabled = hasSplit
        toolButtons[.deleteSplitRight]?.isEnabled = hasSplit
    }
    
    /// UI-024: 工具图标按 ardot 设计稿对齐。
    /// 原始帧模板 PNG（@3x 去黑底，Resources/Assets/icon-*.png）：
    ///   split=icon-split（C|Ɔ） trim=icon-trim normalize=icon-normalize delete=icon-delete
    /// silenceTrim 按稿为「音波⊘」→ 走 SF Symbol（waveform.badge.minus 同形）
    /// 删左/删右无帧，按老板截图自绘：⋮[（左虚点列+左括号）/ ]⋮（镜像）——虚=被删半边，[=保留段
    private static func designIcon(for tool: EditorToolType) -> NSImage? {
        switch tool {
        case .split: return templateImage(named: "icon-split")
        case .trim: return templateImage(named: "icon-trim")
        case .normalize: return templateImage(named: "icon-normalize")
        case .delete: return templateImage(named: "icon-delete")
        case .deleteSplitLeft, .deleteSplitRight:
            return drawSplitSideIcon(isLeft: tool == .deleteSplitLeft)
        case .silenceTrim, .fade:
            return nil  // 音波⊘/淡入淡出走 SF Symbol
        }
    }

    /// 加载 bundle 内模板 PNG（缺失返回 nil，调用方回退 SF Symbol）
    private static func templateImage(named name: String) -> NSImage? {
        guard let img = NSImage(named: name) else { return nil }
        img.isTemplate = true
        return img
    }

    /// 删左/删右自绘：删左 = ⋮[（虚点列+左括号）；删右 = ]⋮（镜像）。
    /// 方括号直角连接（与 icon-split 的 C 形同语言），线宽 1.4 圆头。
    private static func drawSplitSideIcon(isLeft: Bool) -> NSImage? {
        let img = NSImage(size: NSSize(width: 16, height: 16), flipped: false) { _ in
            let ink = NSColor.black
            let lw: CGFloat = 1.4
            let midY: CGFloat = 8
            let halfH: CGFloat = 4.8
            let arm: CGFloat = 2.8

            func dots(_ x: CGFloat) {
                ink.setFill()
                for dy: CGFloat in [-4.2, 0, 4.2] {
                    let r: CGFloat = 0.85
                    NSBezierPath(ovalIn: NSRect(x: x - r, y: midY + dy - r, width: r * 2, height: r * 2)).fill()
                }
            }
            // 方括号：竖线在 x，横臂向 opening 方向延伸（[=向右 / ]=向左）
            func bracket(_ x: CGFloat, opening: Bool) {
                let p = NSBezierPath()
                p.lineWidth = lw
                p.lineCapStyle = .round
                let dir: CGFloat = opening ? 1 : -1
                p.move(to: NSPoint(x: x + arm * dir, y: midY + halfH))
                p.line(to: NSPoint(x: x, y: midY + halfH))
                p.line(to: NSPoint(x: x, y: midY - halfH))
                p.line(to: NSPoint(x: x + arm * dir, y: midY - halfH))
                ink.setStroke()
                p.stroke()
            }

            if isLeft {
                dots(4.2)                     // 左半被删（虚）
                bracket(8.6, opening: true)   // [ 保留右段
            } else {
                bracket(7.4, opening: false)  // ] 保留左段
                dots(11.8)                    // 右半被删（虚）
            }
            return true
        }
        img.isTemplate = true
        return img
    }

    // MARK: - Private

    private func selectTool(_ tool: EditorToolType) {
        // UI-026: 选中态=青绿着色（无边框语义）；再点同工具取消激活
        let wasActive = (selectedTool == tool)
        selectedTool = wasActive ? nil : tool
        for (type, button) in toolButtons {
            button.isTintColorActive = (type == selectedTool)
        }
    }
}
