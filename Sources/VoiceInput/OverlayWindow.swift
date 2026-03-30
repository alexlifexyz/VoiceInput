import AppKit

class OverlayWindow: NSPanel {
    private let waveformView = WaveformView(frame: NSRect(x: 0, y: 0, width: 44, height: 32))
    private let textLabel = NSTextField()
    private let containerView = NSView()
    private var currentWidth: CGFloat = 200

    init() {
        let screen = NSScreen.main ?? NSScreen.screens.first!
        let screenFrame = screen.frame
        let initialWidth: CGFloat = 200
        let height: CGFloat = 56
        let x = (screenFrame.width - initialWidth) / 2
        let y = screenFrame.height - height - 40

        super.init(contentRect: NSRect(x: x, y: y, width: initialWidth, height: height),
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered,
                   defer: false)

        self.level = .floating
        self.ignoresMouseEvents = true
        self.isOpaque = false
        self.backgroundColor = NSColor.clear
        self.currentWidth = initialWidth

        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        let visualEffect = NSVisualEffectView()
        visualEffect.material = .hudWindow
        visualEffect.blendingMode = .behindWindow
        visualEffect.state = .active
        visualEffect.wantsLayer = true
        visualEffect.layer?.cornerRadius = 28
        visualEffect.layer?.masksToBounds = true

        contentView = visualEffect

        containerView.wantsLayer = true
        containerView.layer?.cornerRadius = 28
        visualEffect.addSubview(containerView)

        // Waveform view
        waveformView.wantsLayer = true
        containerView.addSubview(waveformView)

        // Text label
        textLabel.isEditable = false
        textLabel.isBezeled = false
        textLabel.drawsBackground = false
        textLabel.textColor = .white
        textLabel.font = NSFont.systemFont(ofSize: 14, weight: .medium)
        textLabel.alignment = .left
        textLabel.lineBreakMode = .byTruncatingTail
        containerView.addSubview(textLabel)

        // Layout
        waveformView.frame = NSRect(x: 8, y: 12, width: 44, height: 32)
        textLabel.frame = NSRect(x: 60, y: 16, width: 120, height: 24)
    }

    func show() {
        self.orderFront(nil)
        self.alphaValue = 0

        NSAnimationContext.runAnimatingGroup({ context in
            context.duration = 0.35
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            self.animator().alphaValue = 1
        })
    }

    func hide() {
        NSAnimationContext.runAnimatingGroup({ context in
            context.duration = 0.22
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            self.animator().alphaValue = 0
        }, completionHandler: {
            self.orderOut(nil)
        })
    }

    func updateWaveform(rms: Float) {
        waveformView.updateRMS(rms)
    }

    func setStatus(_ status: String) {
        DispatchQueue.main.async {
            self.textLabel.stringValue = status
        }
    }

    func updateText(_ text: String) {
        DispatchQueue.main.async {
            self.textLabel.stringValue = text

            // Calculate new width based on text length
            let estimatedWidth = CGFloat(text.count) * 8 + 80
            let newWidth = min(max(estimatedWidth, 160), 560)

            if abs(newWidth - self.currentWidth) > 1 {
                self.currentWidth = newWidth
                let screen = NSScreen.main ?? NSScreen.screens.first!
                let screenFrame = screen.frame
                let x = (screenFrame.width - newWidth) / 2
                let y = screenFrame.height - 56 - 40

                NSAnimationContext.runAnimatingGroup({ context in
                    context.duration = 0.25
                    context.timingFunction = CAMediaTimingFunction(name: .easeInOut)
                    self.animator().setFrame(NSRect(x: x, y: y, width: newWidth, height: 56), display: true)
                })
            }
        }
    }
}
