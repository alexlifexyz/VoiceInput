import AppKit

class WaveformView: NSView {
    private let barCount = 5
    private let weights: [Float] = [0.5, 0.8, 1.0, 0.75, 0.55]
    private var bars: [CAShapeLayer] = []
    private var smoothedLevels: [Float] = []
    private var rmsLevel: Float = 0
    private var displayLink: CVDisplayLink?
    private let maxHeight: CGFloat = 32
    private let barWidth: CGFloat = 4
    private let barSpacing: CGFloat = 3

    override init(frame: NSRect) {
        super.init(frame: frame)
        setupBars()
        startDisplayLink()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupBars()
        startDisplayLink()
    }

    private func setupBars() {
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        smoothedLevels = Array(repeating: 0, count: barCount)

        for _ in 0..<barCount {
            let bar = CAShapeLayer()
            bar.fillColor = NSColor.white.cgColor
            layer?.addSublayer(bar)
            bars.append(bar)
        }
    }

    private func startDisplayLink() {
        var displayLink: CVDisplayLink?
        CVDisplayLinkCreateWithActiveCGDisplay(&displayLink)

        if let displayLink = displayLink {
            CVDisplayLinkSetOutputCallback(displayLink, { _, _, _, _, _, userInfo in
                let view = Unmanaged<WaveformView>.fromOpaque(userInfo!).takeUnretainedValue()
                view.updateBars()
                return kCVReturnSuccess
            }, Unmanaged.passUnretained(self).toOpaque())

            CVDisplayLinkStart(displayLink)
            self.displayLink = displayLink
        }
    }

    func updateRMS(_ rms: Float) {
        rmsLevel = rms
    }

    private func updateBars() {
        let startX: CGFloat = 8

        for i in 0..<barCount {
            let targetLevel = rmsLevel * weights[i]
            let jitter = Float.random(in: 0.96...1.04)
            smoothedLevels[i] = targetLevel * jitter

            let height = CGFloat(smoothedLevels[i]) * maxHeight
            let x = startX + CGFloat(i) * (barWidth + barSpacing)
            let y = (bounds.height - height) / 2

            let barPath = NSBezierPath(roundedRect: NSRect(x: x, y: y, width: barWidth, height: height),
                                       xRadius: 2, yRadius: 2)

            DispatchQueue.main.async {
                self.bars[i].path = barPath.cgPath
            }
        }
    }

    deinit {
        if let displayLink = displayLink {
            CVDisplayLinkStop(displayLink)
        }
    }
}
