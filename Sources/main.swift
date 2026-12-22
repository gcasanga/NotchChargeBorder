import AppKit
import CoreGraphics
import QuartzCore
import IOKit
import IOKit.ps
import IOKit.pwr_mgt

// MARK: - Localization (ES / EN)

enum L10n {
    static let isSpanish: Bool = {
        (Locale.preferredLanguages.first ?? "en").lowercased().hasPrefix("es")
    }()

    static var charging: String { isSpanish ? "Cargando" : "Charging" }
    static var hiddenNotCharging: String { isSpanish ? "Oculto (sin cargar)" : "Hidden (not charging)" }
    static var hiddenFull: String { isSpanish ? "Oculto (100% completa)" : "Hidden (100% charged)" }
    static var hiddenFullScreen: String { isSpanish ? "Oculto (pantalla completa)" : "Hidden (full screen)" }
    static var hiddenVideo: String { isSpanish ? "Oculto (reproduciendo vídeo)" : "Hidden (playing video)" }
    static var liveMode: String { isSpanish ? "En vivo (batería real)" : "Live (Real Battery)" }
    static var previewMenu: String { isSpanish ? "Probar colores" : "Preview Colors" }
    static var shapeMenu: String { isSpanish ? "Forma" : "Shape" }
    static var shapeNotch: String { isSpanish ? "Notch (adaptativo)" : "Notch (Adaptive)" }
    static var shapePill: String { isSpanish ? "Pill (isla flotante)" : "Pill (Floating Island)" }
    static var adjustMenu: String { isSpanish ? "Ajustar al notch / isla" : "Fit to Notch / Island" }
    static var widthAuto: String { isSpanish ? "Auto (Notch físico)" : "Auto (Physical Notch)" }
    static var widthCompact: String { isSpanish ? "DynamicLake Compacto (+56 pt)" : "DynamicLake Compact (+56 pt)" }
    static var widthSlim: String { isSpanish ? "DynamicLake Slim (+100 pt)" : "DynamicLake Slim (+100 pt)" }
    static var widthWide: String { isSpanish ? "DynamicLake Grande (+140 pt)" : "DynamicLake Wide (+140 pt)" }
    static var wider2: String { isSpanish ? "Ancho +2 pt" : "Width +2 pt" }
    static var narrower2: String { isSpanish ? "Ancho -2 pt" : "Width -2 pt" }
    static var wider10: String { isSpanish ? "Ancho +10 pt" : "Width +10 pt" }
    static var narrower10: String { isSpanish ? "Ancho -10 pt" : "Width -10 pt" }
    static var heightPlus: String { isSpanish ? "Alto +1 pt" : "Height +1 pt" }
    static var heightMinus: String { isSpanish ? "Alto -1 pt" : "Height -1 pt" }
    static var radiusPlus: String { isSpanish ? "Curvatura +1 pt" : "Corner Radius +1 pt" }
    static var radiusMinus: String { isSpanish ? "Curvatura -1 pt" : "Corner Radius -1 pt" }
    static var resetAuto: String { isSpanish ? "Restablecer ajustes automáticos" : "Reset to Auto Fit" }
    static var thicknessMenu: String { isSpanish ? "Grosor de línea" : "Line Thickness" }
    static var thin: String { isSpanish ? "Fina (2.0 pt)" : "Thin (2.0 pt)" }
    static var medium: String { isSpanish ? "Media (3.0 pt)" : "Medium (3.0 pt)" }
    static var bold: String { isSpanish ? "Gruesa (4.5 pt)" : "Bold (4.5 pt)" }
    static var directionMenu: String { isSpanish ? "Dirección de avance" : "Progress Direction" }
    static var dirLeftToRight: String { isSpanish ? "Izquierda → Derecha" : "Left → Right" }
    static var dirSymmetric: String { isSpanish ? "Simétrico desde el centro" : "Symmetric from Center" }
    static var styleMenu: String { isSpanish ? "Estilo visual" : "Visual Style" }
    static var styleGlass: String { isSpanish ? "Liquid Glass (difuminado)" : "Liquid Glass (Diffused)" }
    static var styleNeon: String { isSpanish ? "Neón nítido" : "Crisp Neon" }
    static var glowToggle: String { isSpanish ? "Brillo neón (Glow)" : "Neon Glow" }
    static var flowToggle: String { isSpanish ? "Animación de carga continua" : "Continuous Charging Animation" }
    static var hideFullScreenToggle: String { isSpanish ? "Ocultar en pantalla completa" : "Hide in Full Screen" }
    static var hideVideoToggle: String { isSpanish ? "Ocultar al reproducir vídeos" : "Hide During Video Playback" }
    static var quit: String { isSpanish ? "Salir" : "Quit" }
}

// MARK: - Battery State

struct BatteryInfo: Equatable {
    let isACPower: Bool
    let isCharging: Bool
    let isCharged: Bool
    let percent: Int

    var shouldShow: Bool {
        return isCharging && !isCharged && percent < 100
    }

    static func color(for percent: Int) -> NSColor {
        if percent <= 10 {
            return NSColor(calibratedRed: 1.0, green: 0.27, blue: 0.23, alpha: 1.0) // Red #FF453A
        } else if percent <= 60 {
            return NSColor(calibratedRed: 1.0, green: 0.84, blue: 0.04, alpha: 1.0) // Yellow #FFD60A
        } else {
            return NSColor(calibratedRed: 0.19, green: 0.82, blue: 0.35, alpha: 1.0) // Green #30D158
        }
    }

    static func colorName(for percent: Int) -> String {
        if percent <= 10 {
            return L10n.isSpanish ? "Rojo" : "Red"
        } else if percent <= 60 {
            return L10n.isSpanish ? "Amarillo" : "Yellow"
        } else {
            return L10n.isSpanish ? "Verde" : "Green"
        }
    }

    static func read() -> BatteryInfo {
        var isACPower = false
        var isCharging = false
        var isCharged = false
        var percent = 0

        if let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
           let list = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef] {
            for source in list {
                guard let desc = IOPSGetPowerSourceDescription(snapshot, source)?.takeUnretainedValue() as? [String: Any] else {
                    continue
                }
                let type = desc[kIOPSTypeKey] as? String
                if type != nil && type != kIOPSInternalBatteryType { continue }

                if let powerState = desc[kIOPSPowerSourceStateKey] as? String {
                    isACPower = (powerState == kIOPSACPowerValue)
                }
                isCharging = (desc[kIOPSIsChargingKey] as? Bool) ?? false
                isCharged = (desc[kIOPSIsChargedKey] as? Bool) ?? false
                let cur = (desc[kIOPSCurrentCapacityKey] as? Int) ?? 0
                let maxCap = (desc[kIOPSMaxCapacityKey] as? Int) ?? 100
                percent = maxCap > 0
                    ? min(100, max(0, Int((Double(cur) / Double(maxCap) * 100.0).rounded())))
                    : min(100, max(0, cur))
                break
            }
        }
        return BatteryInfo(isACPower: isACPower, isCharging: isCharging, isCharged: isCharged, percent: percent)
    }
}

// MARK: - Preferences

enum BorderShapeMode: String {
    case notch
    case pill
}

enum ProgressDirection: String {
    case leftToRight
    case symmetric
}

enum VisualStyle: String {
    case liquidGlass
    case neon
}

final class BorderPrefs {
    private let defaults = UserDefaults.standard

    var visualStyle: VisualStyle {
        get { VisualStyle(rawValue: defaults.string(forKey: "visualStyle") ?? "liquidGlass") ?? .liquidGlass }
        set { defaults.set(newValue.rawValue, forKey: "visualStyle") }
    }

    var shape: BorderShapeMode {
        get { BorderShapeMode(rawValue: defaults.string(forKey: "shape") ?? "notch") ?? .notch }
        set { defaults.set(newValue.rawValue, forKey: "shape") }
    }

    var extraWidth: CGFloat {
        get { CGFloat(defaults.double(forKey: "extraWidth")) }
        set { defaults.set(Double(newValue), forKey: "extraWidth") }
    }

    var extraHeight: CGFloat {
        get { CGFloat(defaults.double(forKey: "extraHeight")) }
        set { defaults.set(Double(newValue), forKey: "extraHeight") }
    }

    var extraCornerRadius: CGFloat {
        get { CGFloat(defaults.double(forKey: "extraCornerRadius")) }
        set { defaults.set(Double(newValue), forKey: "extraCornerRadius") }
    }

    var lineWidth: CGFloat {
        get {
            let v = defaults.double(forKey: "lineWidth")
            return v > 0 ? CGFloat(v) : 3.0
        }
        set { defaults.set(Double(newValue), forKey: "lineWidth") }
    }

    var direction: ProgressDirection {
        get { ProgressDirection(rawValue: defaults.string(forKey: "direction") ?? "leftToRight") ?? .leftToRight }
        set { defaults.set(newValue.rawValue, forKey: "direction") }
    }

    var glowEnabled: Bool {
        get {
            if defaults.object(forKey: "glowEnabled") == nil { return true }
            return defaults.bool(forKey: "glowEnabled")
        }
        set { defaults.set(newValue, forKey: "glowEnabled") }
    }

    var flowAnimationEnabled: Bool {
        get {
            if defaults.object(forKey: "flowAnimationEnabled") == nil { return true }
            return defaults.bool(forKey: "flowAnimationEnabled")
        }
        set { defaults.set(newValue, forKey: "flowAnimationEnabled") }
    }

    var hideInFullScreen: Bool {
        get {
            if defaults.object(forKey: "hideInFullScreen") == nil { return true }
            return defaults.bool(forKey: "hideInFullScreen")
        }
        set { defaults.set(newValue, forKey: "hideInFullScreen") }
    }

    var hideDuringVideo: Bool {
        get {
            if defaults.object(forKey: "hideDuringVideo") == nil { return true }
            return defaults.bool(forKey: "hideDuringVideo")
        }
        set { defaults.set(newValue, forKey: "hideDuringVideo") }
    }

    func resetAutoFit() {
        extraWidth = 0
        extraHeight = 0
        extraCornerRadius = 0
    }
}

// MARK: - Adaptive Notch Metrics

struct NotchMetrics {
    /// Width between the vertical side walls of the physical notch.
    let bodyWidth: CGFloat
    /// Height from the top edge of the display to the bottom edge of the notch.
    let height: CGFloat
    /// Concave top-shoulder ear radius where the notch flares into the top bezel.
    let topEarRadius: CGFloat
    /// Convex bottom corner radius of the notch silhouette.
    let bottomRadius: CGFloat
    /// Exact horizontal center of the notch in global screen coordinates.
    let centerXInScreen: CGFloat
    /// Whether this display reports a real hardware notch via NSScreen.
    let hasPhysicalNotch: Bool

    /// Derives exact notch silhouette proportions dynamically from any MacBook's NSScreen.
    /// Works across 13"/15" MacBook Air, 14"/16" MacBook Pro (M1-M5), and all scaled resolutions.
    static func detect(for screen: NSScreen, prefs: BorderPrefs) -> NotchMetrics {
        let safeTop = screen.safeAreaInsets.top

        var notchWidth: CGFloat = 185.0
        var baseHeight: CGFloat = 32.0
        var centerX: CGFloat = screen.frame.midX
        var hasPhysicalNotch = false

        if safeTop > 0,
           let leftArea = screen.auxiliaryTopLeftArea,
           let rightArea = screen.auxiliaryTopRightArea {
            let detectedWidth = rightArea.minX - leftArea.maxX
            if detectedWidth > 40 {
                notchWidth = detectedWidth
                baseHeight = safeTop
                centerX = (leftArea.maxX + rightArea.minX) / 2.0
                hasPhysicalNotch = true
            }
        }

        // Apple's physical notch width equals screen.frame.width - auxLeft.width - auxRight.width
        // (e.g. 185 pt on 14"/16" MacBook Pro, ~204 pt on MacBook Air).
        // The glowing border hugs the *outer* silhouette so 100% of the stroke sits on visible pixels
        // immediately outside the physical black cutout, with top ears flaring outward into the bezel.
        let height = max(22.0, baseHeight + prefs.extraHeight)
        let topEarRadius = max(4.0, (height * 0.16).rounded())
        let baseBottomRadius = (height * 0.30).rounded()
        let bottomRadius = max(4.0, min(height - topEarRadius - 2.0, baseBottomRadius + prefs.extraCornerRadius))
        let bodyWidth = max(100.0, notchWidth + prefs.extraWidth)

        return NotchMetrics(
            bodyWidth: bodyWidth,
            height: height,
            topEarRadius: topEarRadius,
            bottomRadius: bottomRadius,
            centerXInScreen: centerX,
            hasPhysicalNotch: hasPhysicalNotch
        )
    }

    /// Total horizontal span including both top concave ears.
    var totalSpanWidth: CGFloat {
        return bodyWidth + topEarRadius * 2.0
    }
}

// MARK: - Notch Border Path Builder

enum NotchPathBuilder {
    /// Builds a continuous path hugging the *outer* contour of a MacBook notch (or Pill).
    /// Coordinate system: CoreGraphics (y increases upward; top of screen = `topY`).
    ///
    /// For `.notch`, the stroke center is offset *outward* from the physical black notch cutout
    /// by `lineWidth / 2` so 100% of the glowing line sits on visible pixels right against the notch
    /// (zero pixels lost underneath the hardware black cutout and zero gap between notch and line).
    static func makePath(
        metrics: NotchMetrics,
        shape: BorderShapeMode,
        lineWidth: CGFloat,
        centerX: CGFloat,
        topY: CGFloat
    ) -> CGPath {
        let halfStroke = lineWidth / 2.0
        let path = CGMutablePath()

        switch shape {
        case .notch:
            // Offset outward by halfStroke so inner edge of stroke kisses the hardware notch
            let leftWallX = centerX - metrics.bodyWidth / 2.0 - halfStroke
            let rightWallX = centerX + metrics.bodyWidth / 2.0 + halfStroke
            let bottomY = topY - metrics.height - halfStroke

            // Concentric corner radii:
            // - Top concave ear turns around an outer center; offsetting outward shrinks inner ear slightly
            // - Bottom convex corner turns around an inner center; offsetting outward adds halfStroke
            let topR = max(3.0, metrics.topEarRadius)
            let bottomR = max(4.0, min(metrics.bottomRadius + halfStroke, (metrics.height - topR)))

            // 1. Start at top-left ear tip flush with the top edge of the display
            path.move(to: CGPoint(x: leftWallX - topR, y: topY))

            // 2. Concave top-left ear curving smoothly down into the left vertical wall
            // Circle center is at (leftWallX - topR, topY - topR), radius topR
            // From angle +pi/2 (top) clockwise to 0 (right -> tangent to leftWallX going downward)
            path.addArc(
                center: CGPoint(x: leftWallX - topR, y: topY - topR),
                radius: topR,
                startAngle: .pi / 2.0,
                endAngle: 0,
                clockwise: true
            )

            // 3. Left vertical wall downward
            path.addLine(to: CGPoint(x: leftWallX, y: bottomY + bottomR))

            // 4. Convex bottom-left corner curving smoothly into the bottom edge
            // Circle center is at (leftWallX + bottomR, bottomY + bottomR)
            // From angle pi (left) counter-clockwise to 3*pi/2 (bottom)
            path.addArc(
                center: CGPoint(x: leftWallX + bottomR, y: bottomY + bottomR),
                radius: bottomR,
                startAngle: .pi,
                endAngle: .pi * 1.5,
                clockwise: false
            )

            // 5. Bottom horizontal edge left -> right
            path.addLine(to: CGPoint(x: rightWallX - bottomR, y: bottomY))

            // 6. Convex bottom-right corner curving smoothly up into the right vertical wall
            // Circle center is at (rightWallX - bottomR, bottomY + bottomR)
            // From angle 3*pi/2 (bottom) counter-clockwise to 0 (right)
            path.addArc(
                center: CGPoint(x: rightWallX - bottomR, y: bottomY + bottomR),
                radius: bottomR,
                startAngle: .pi * 1.5,
                endAngle: 0,
                clockwise: false
            )

            // 7. Right vertical wall upward
            path.addLine(to: CGPoint(x: rightWallX, y: topY - topR))

            // 8. Concave top-right ear curving smoothly out to the top edge of the display
            // Circle center is at (rightWallX + topR, topY - topR)
            // From angle pi (left -> tangent to rightWallX going upward) clockwise to pi/2 (top)
            path.addArc(
                center: CGPoint(x: rightWallX + topR, y: topY - topR),
                radius: topR,
                startAngle: .pi,
                endAngle: .pi / 2.0,
                clockwise: true
            )

        case .pill:
            let pillWidth = metrics.bodyWidth + lineWidth
            let pillHeight = metrics.height + lineWidth
            let r = CGRect(
                x: centerX - pillWidth / 2.0,
                y: topY - pillHeight,
                width: pillWidth,
                height: pillHeight
            ).insetBy(dx: halfStroke, dy: halfStroke)
            let cr = min(r.height / 2.0, 16.0)
            let midX = r.midX

            path.move(to: CGPoint(x: midX, y: r.maxY))
            path.addLine(to: CGPoint(x: r.maxX - cr, y: r.maxY))
            path.addArc(center: CGPoint(x: r.maxX - cr, y: r.midY), radius: cr, startAngle: .pi / 2.0, endAngle: -.pi / 2.0, clockwise: true)
            path.addLine(to: CGPoint(x: r.minX + cr, y: r.minY))
            path.addArc(center: CGPoint(x: r.minX + cr, y: r.midY), radius: cr, startAngle: -.pi / 2.0, endAngle: .pi / 2.0, clockwise: true)
            path.closeSubpath()
        }

        return path
    }
}

// MARK: - Notch Border Overlay View

final class NotchBorderView: NSView {
    private let trackLayer = CAShapeLayer()
    private let ambientHaloLayer = CAShapeLayer()
    private let progressLayer = CAShapeLayer()
    private let flowHaloLayer = CAShapeLayer()
    private let flowLayer = CAShapeLayer()
    private var lastRenderSignature: String?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        layer?.masksToBounds = false

        for l in [trackLayer, ambientHaloLayer, progressLayer, flowHaloLayer, flowLayer] {
            l.fillColor = NSColor.clear.cgColor
            l.lineCap = .round
            l.lineJoin = .round
            l.masksToBounds = false
            layer?.addSublayer(l)
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(
        metrics: NotchMetrics,
        shape: BorderShapeMode,
        visualStyle: VisualStyle,
        lineWidth: CGFloat,
        direction: ProgressDirection,
        glow: Bool,
        flowAnimation: Bool,
        percent: Int,
        topMargin: CGFloat,
        animated: Bool
    ) {
        let clamped = max(0, min(100, percent))
        let signature = "\(bounds.size)|\(metrics.bodyWidth)|\(metrics.height)|\(metrics.topEarRadius)|\(metrics.bottomRadius)|\(shape.rawValue)|\(visualStyle.rawValue)|\(lineWidth)|\(direction.rawValue)|\(glow)|\(flowAnimation)|\(clamped)|\(topMargin)"
        if lastRenderSignature == signature {
            return
        }
        lastRenderSignature = signature

        let topY = bounds.maxY - topMargin
        let centerX = bounds.midX

        let path = NotchPathBuilder.makePath(
            metrics: metrics,
            shape: shape,
            lineWidth: lineWidth,
            centerX: centerX,
            topY: topY
        )

        for l in [trackLayer, ambientHaloLayer, progressLayer, flowHaloLayer, flowLayer] {
            l.frame = bounds
            l.path = path
        }

        let color = BatteryInfo.color(for: clamped)
        let isGlass = (visualStyle == .liquidGlass)

        if isGlass {
            // Liquid Glass: multi-layered translucent diffusion + soft pearlescent specular core
            let glassTint = color.blended(withFraction: 0.22, of: .white) ?? color
            let glassCore = color.blended(withFraction: 0.58, of: .white) ?? color

            trackLayer.lineWidth = lineWidth * 0.9
            trackLayer.strokeColor = NSColor.white.withAlphaComponent(0.11).cgColor

            ambientHaloLayer.isHidden = false
            ambientHaloLayer.lineWidth = lineWidth * 2.6
            ambientHaloLayer.strokeColor = color.withAlphaComponent(glow ? 0.22 : 0.14).cgColor
            ambientHaloLayer.shadowColor = color.cgColor
            ambientHaloLayer.shadowRadius = glow ? 15.0 : 8.0
            ambientHaloLayer.shadowOpacity = glow ? 0.90 : 0.45
            ambientHaloLayer.shadowOffset = .zero

            progressLayer.lineWidth = lineWidth * 0.95
            progressLayer.strokeColor = flowAnimation
                ? glassTint.withAlphaComponent(0.32).cgColor
                : glassCore.withAlphaComponent(0.68).cgColor
            progressLayer.shadowColor = color.cgColor
            progressLayer.shadowRadius = glow ? 9.0 : 4.0
            progressLayer.shadowOpacity = glow ? 0.70 : 0.30
            progressLayer.shadowOffset = .zero

            // Flow sweep: soft wide colored mist + delicate translucent specular ribbon
            flowHaloLayer.lineWidth = lineWidth * 2.5
            flowHaloLayer.strokeColor = color.withAlphaComponent(glow ? 0.34 : 0.22).cgColor
            flowHaloLayer.shadowColor = color.cgColor
            flowHaloLayer.shadowRadius = glow ? 14.0 : 7.0
            flowHaloLayer.shadowOpacity = glow ? 0.95 : 0.50
            flowHaloLayer.shadowOffset = .zero

            flowLayer.lineWidth = lineWidth * 0.78
            flowLayer.strokeColor = glassCore.withAlphaComponent(0.76).cgColor
            flowLayer.shadowColor = NSColor.white.cgColor
            flowLayer.shadowRadius = glow ? 4.5 : 2.0
            flowLayer.shadowOpacity = glow ? 0.75 : 0.35
            flowLayer.shadowOffset = .zero

            if !flowAnimation && glow {
                ensurePulseAnimation(on: ambientHaloLayer)
            } else {
                ambientHaloLayer.removeAnimation(forKey: "glowPulse")
            }
            progressLayer.removeAnimation(forKey: "glowPulse")
        } else {
            // Crisp Neon style
            let brightColor = color.blended(withFraction: 0.25, of: .white) ?? color

            trackLayer.lineWidth = lineWidth
            trackLayer.strokeColor = color.withAlphaComponent(0.16).cgColor

            ambientHaloLayer.isHidden = true
            ambientHaloLayer.removeAnimation(forKey: "glowPulse")

            progressLayer.lineWidth = lineWidth
            progressLayer.strokeColor = flowAnimation
                ? color.withAlphaComponent(0.42).cgColor
                : color.cgColor

            flowHaloLayer.isHidden = true
            flowLayer.lineWidth = lineWidth
            flowLayer.strokeColor = brightColor.cgColor

            if glow {
                let activeGlowLayer = flowAnimation ? flowLayer : progressLayer
                let otherLayer = flowAnimation ? progressLayer : flowLayer

                otherLayer.shadowOpacity = 0.0
                otherLayer.removeAnimation(forKey: "glowPulse")

                activeGlowLayer.shadowColor = color.cgColor
                activeGlowLayer.shadowRadius = 7.0
                activeGlowLayer.shadowOpacity = 0.90
                activeGlowLayer.shadowOffset = .zero
                if !flowAnimation {
                    ensurePulseAnimation(on: progressLayer)
                } else {
                    flowLayer.removeAnimation(forKey: "glowPulse")
                }
            } else {
                progressLayer.shadowOpacity = 0.0
                progressLayer.removeAnimation(forKey: "glowPulse")
                flowLayer.shadowOpacity = 0.0
                flowLayer.removeAnimation(forKey: "glowPulse")
            }
        }

        let fraction = CGFloat(clamped) / 100.0
        let targetStart: CGFloat
        let targetEnd: CGFloat
        switch direction {
        case .leftToRight:
            targetStart = 0.0
            targetEnd = fraction
        case .symmetric:
            let half = fraction / 2.0
            targetStart = max(0.0, 0.5 - half)
            targetEnd = min(1.0, 0.5 + half)
        }

        if animated {
            CATransaction.begin()
            CATransaction.setAnimationDuration(0.45)
            CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeInEaseOut))
            ambientHaloLayer.strokeStart = targetStart
            ambientHaloLayer.strokeEnd = targetEnd
            progressLayer.strokeStart = targetStart
            progressLayer.strokeEnd = targetEnd
            CATransaction.commit()
        } else {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            ambientHaloLayer.strokeStart = targetStart
            ambientHaloLayer.strokeEnd = targetEnd
            progressLayer.strokeStart = targetStart
            progressLayer.strokeEnd = targetEnd
            CATransaction.commit()
        }

        applyFlowAnimation(
            enabled: flowAnimation && clamped > 0,
            isGlass: isGlass,
            direction: direction,
            targetStart: targetStart,
            targetEnd: targetEnd
        )
    }

    private func applyFlowAnimation(
        enabled: Bool,
        isGlass: Bool,
        direction: ProgressDirection,
        targetStart: CGFloat,
        targetEnd: CGFloat
    ) {
        flowLayer.removeAnimation(forKey: "chargingFlow")
        flowHaloLayer.removeAnimation(forKey: "chargingFlow")

        guard enabled else {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            flowLayer.isHidden = true
            flowLayer.opacity = 0.0
            flowHaloLayer.isHidden = true
            flowHaloLayer.opacity = 0.0
            CATransaction.commit()
            return
        }

        let startInit: CGFloat = (direction == .symmetric) ? 0.5 : 0.0
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        flowLayer.isHidden = false
        flowLayer.strokeStart = startInit
        flowLayer.strokeEnd = startInit
        flowLayer.opacity = 0.0

        flowHaloLayer.isHidden = !isGlass
        flowHaloLayer.strokeStart = startInit
        flowHaloLayer.strokeEnd = startInit
        flowHaloLayer.opacity = 0.0
        CATransaction.commit()

        let duration: CFTimeInterval = 2.6
        let keyTimes: [NSNumber] = [0.0, 0.66, 0.82, 1.0]
        let ease = CAMediaTimingFunction(name: .easeInEaseOut)
        let linear = CAMediaTimingFunction(name: .linear)

        func makeGroup(peakOpacity: Float) -> CAAnimationGroup {
            var animations: [CAAnimation] = []
            if direction == .leftToRight {
                let endAnim = CAKeyframeAnimation(keyPath: "strokeEnd")
                endAnim.values = [0.0, targetEnd, targetEnd, targetEnd]
                endAnim.keyTimes = keyTimes
                endAnim.timingFunctions = [ease, linear, linear]
                animations.append(endAnim)
            } else {
                let startAnim = CAKeyframeAnimation(keyPath: "strokeStart")
                startAnim.values = [0.5, targetStart, targetStart, targetStart]
                startAnim.keyTimes = keyTimes
                startAnim.timingFunctions = [ease, linear, linear]
                animations.append(startAnim)

                let endAnim = CAKeyframeAnimation(keyPath: "strokeEnd")
                endAnim.values = [0.5, targetEnd, targetEnd, targetEnd]
                endAnim.keyTimes = keyTimes
                endAnim.timingFunctions = [ease, linear, linear]
                animations.append(endAnim)
            }

            let opacityAnim = CAKeyframeAnimation(keyPath: "opacity")
            opacityAnim.values = [0.0, peakOpacity, peakOpacity, 0.0]
            opacityAnim.keyTimes = [0.0, 0.12, 0.78, 1.0]
            opacityAnim.timingFunctions = [ease, linear, ease]
            animations.append(opacityAnim)

            let group = CAAnimationGroup()
            group.animations = animations
            group.duration = duration
            group.repeatCount = .infinity
            group.isRemovedOnCompletion = false
            return group
        }

        flowLayer.add(makeGroup(peakOpacity: isGlass ? 0.90 : 1.0), forKey: "chargingFlow")
        if isGlass {
            flowHaloLayer.add(makeGroup(peakOpacity: 0.95), forKey: "chargingFlow")
        }
    }

    private func ensurePulseAnimation(on targetLayer: CAShapeLayer) {
        if targetLayer.animation(forKey: "glowPulse") != nil { return }
        let pulse = CABasicAnimation(keyPath: "shadowOpacity")
        pulse.fromValue = 0.55
        pulse.toValue = 0.95
        pulse.duration = 2.0
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        targetLayer.add(pulse, forKey: "glowPulse")
    }
}

// MARK: - Full Screen & Video Playback Detector (Zero Special Permissions)

enum MediaContextDetector {
    private static let ignoredFullScreenOwners: Set<String> = [
        "Window Server", "Dock", "Finder", "Wallpaper", "SystemUIServer",
        "Control Center", "ControlCenter", "NotchChargeBorder", "DynamicLake Pro",
        "Notification Center", "Spotlight"
    ]

    private static let videoPlayerProcesses: Set<String> = [
        "vlc", "iina", "quicktime player", "tv", "infuse", "mpv", "plex", "elmedia player", "movist", "movist pro"
    ]

    private static let videoAssertionKeywords: [String] = [
        "video", "playing video", "video wake lock", "video-playing",
        "vlc media", "iina", "mpv", "infuse", "quicktime", "movie",
        "media playback", "avplayer", "netflix", "youtube", "plex", "webcore"
    ]

    /// Detects borderless or native full-screen windows covering the entire target display.
    static func isFullScreenActive(on screen: NSScreen) -> Bool {
        let primaryHeight = NSScreen.screens.first?.frame.height ?? screen.frame.height
        let qRect = CGRect(
            x: screen.frame.minX,
            y: primaryHeight - screen.frame.maxY,
            width: screen.frame.width,
            height: screen.frame.height
        )

        guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return false
        }

        for w in list {
            let owner = w[kCGWindowOwnerName as String] as? String ?? ""
            let layer = w[kCGWindowLayer as String] as? Int ?? 0
            let alpha = w[kCGWindowAlpha as String] as? Double ?? 1.0
            guard alpha > 0.01, layer >= 0, layer < 25, !ignoredFullScreenOwners.contains(owner) else {
                continue
            }
            if let bDict = w[kCGWindowBounds as String] as? NSDictionary,
               let bounds = CGRect(dictionaryRepresentation: bDict) {
                let coversFullDisplay = bounds.width >= qRect.width - 2.0
                    && bounds.height >= qRect.height - 2.0
                    && abs(bounds.minX - qRect.minX) <= 4.0
                    && abs(bounds.minY - qRect.minY) <= 4.0
                if coversFullDisplay {
                    return true
                }
            }
        }
        return false
    }

    /// Detects active video playback across browsers (Safari, Chrome, Arc, Brave, Firefox, Edge)
    /// and native players (VLC, IINA, QuickTime, Apple TV, mpv, Infuse) via IOKit display-sleep assertions,
    /// while ignoring generic awake utilities like caffeinate or powerd.
    static func isVideoPlaying() -> Bool {
        var unmanaged: Unmanaged<CFDictionary>?
        let kr = IOPMCopyAssertionsByProcess(&unmanaged)
        guard kr == kIOReturnSuccess,
              let dict = unmanaged?.takeRetainedValue() as? [NSNumber: [[String: Any]]] else {
            return false
        }

        for (_, list) in dict {
            for item in list {
                let type = item["AssertType"] as? String ?? ""
                guard type == "PreventUserIdleDisplaySleep" || type == "NoDisplaySleepAssertion" else {
                    continue
                }
                let proc = (item["Process Name"] as? String ?? "").lowercased()
                let name = (item["AssertName"] as? String ?? "").lowercased()

                if proc == "caffeinate" || proc == "powerd" || proc == "windowserver" {
                    continue
                }

                if videoPlayerProcesses.contains(proc) {
                    return true
                }
                if videoAssertionKeywords.contains(where: { name.contains($0) }) {
                    return true
                }
            }
        }
        return false
    }
}

// MARK: - Overlay Window Controller

final class OverlayController {
    private let window: NSWindow
    private let borderView: NotchBorderView
    private let glowPadding: CGFloat = 26.0

    init() {
        borderView = NotchBorderView(frame: .zero)
        window = NSWindow(
            contentRect: .zero,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.statusWindow)) + 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        window.contentView = borderView
    }

    func targetScreen() -> NSScreen? {
        if let notched = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) {
            return notched
        }
        return NSScreen.main ?? NSScreen.screens.first
    }

    func update(percent: Int, visible: Bool, prefs: BorderPrefs, animated: Bool) {
        // When hideInFullScreen is enabled, omit .fullScreenAuxiliary so macOS automatically
        // excludes this overlay from all native macOS Full Screen Spaces.
        var behavior: NSWindow.CollectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        if !prefs.hideInFullScreen {
            behavior.insert(.fullScreenAuxiliary)
        }
        if window.collectionBehavior != behavior {
            window.collectionBehavior = behavior
        }

        guard visible, let screen = targetScreen() else {
            window.orderOut(nil)
            return
        }

        let metrics = NotchMetrics.detect(for: screen, prefs: prefs)
        let effectiveShape: BorderShapeMode = (!metrics.hasPhysicalNotch && prefs.shape == .notch && UserDefaults.standard.string(forKey: "shape") == nil)
            ? .pill
            : prefs.shape

        let frame = screen.frame
        let winWidth = metrics.totalSpanWidth + prefs.lineWidth + glowPadding * 2.0
        let winHeight: CGFloat
        let winY: CGFloat
        let topMargin: CGFloat

        if effectiveShape == .notch {
            // Top of window aligns flush with the top edge of the display
            topMargin = 0.0
            winHeight = metrics.height + prefs.lineWidth + glowPadding
            winY = frame.maxY - winHeight
        } else {
            topMargin = glowPadding
            winHeight = metrics.height + prefs.lineWidth + glowPadding * 2.0
            winY = frame.maxY - winHeight - 4.0 + glowPadding
        }

        let winX = metrics.centerXInScreen - winWidth / 2.0
        let winFrame = CGRect(x: winX, y: winY, width: winWidth, height: winHeight)

        window.setFrame(winFrame, display: false)
        borderView.frame = CGRect(origin: .zero, size: winFrame.size)
        borderView.configure(
            metrics: metrics,
            shape: effectiveShape,
            visualStyle: prefs.visualStyle,
            lineWidth: prefs.lineWidth,
            direction: prefs.direction,
            glow: prefs.glowEnabled,
            flowAnimation: prefs.flowAnimationEnabled,
            percent: percent,
            topMargin: topMargin,
            animated: animated
        )
        if !window.isVisible {
            window.orderFrontRegardless()
        }
    }
}

// MARK: - App Delegate & Menu Bar Controller

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let prefs = BorderPrefs()
    private let overlay = OverlayController()
    private var statusItem: NSStatusItem!
    private var previewPercent: Int? = nil
    private var lastBattery = BatteryInfo.read()
    private var previousACPower: Bool? = nil
    private var briefConnectUntil: Date? = nil
    private var briefHideWorkItem: DispatchWorkItem? = nil
    private var hiddenReason: String? = nil
    private var lastStatusTitle: String? = nil
    private var powerRunLoopSource: CFRunLoopSource?
    private var refreshTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let btn = statusItem.button {
            btn.image = NSImage(systemSymbolName: "bolt.circle", accessibilityDescription: "NotchChargeBorder")
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )

        let wsNC = NSWorkspace.shared.notificationCenter
        wsNC.addObserver(self, selector: #selector(contextChanged), name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        wsNC.addObserver(self, selector: #selector(contextChanged), name: NSWorkspace.didActivateApplicationNotification, object: nil)

        setupPowerObserver()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.refreshState(animated: true, forceMenuRebuild: false)
        }

        refreshState(animated: false, forceMenuRebuild: true)
    }

    @objc private func contextChanged() {
        refreshState(animated: false, forceMenuRebuild: false)
    }

    private func setupPowerObserver() {
        let ctx = Unmanaged.passUnretained(self).toOpaque()
        let cb: IOPowerSourceCallbackType = { context in
            guard let context = context else { return }
            let delegate = Unmanaged<AppDelegate>.fromOpaque(context).takeUnretainedValue()
            DispatchQueue.main.async {
                delegate.refreshState(animated: true)
            }
        }
        if let src = IOPSNotificationCreateRunLoopSource(cb, ctx)?.takeRetainedValue() {
            powerRunLoopSource = src
            CFRunLoopAddSource(CFRunLoopGetMain(), src, .defaultMode)
        }
    }

    @objc private func screensChanged() {
        refreshState(animated: false)
    }

    private func currentStatusTitle() -> String {
        if let testPct = previewPercent {
            return "Preview: \(testPct)% (\(BatteryInfo.colorName(for: testPct)))"
        } else if let reason = hiddenReason {
            return "\(reason) (\(lastBattery.percent)%)"
        } else if lastBattery.shouldShow {
            return "\(L10n.charging): \(lastBattery.percent)% · \(BatteryInfo.colorName(for: lastBattery.percent))"
        } else if lastBattery.percent >= 100 || lastBattery.isCharged {
            return L10n.hiddenFull
        } else {
            return "\(L10n.hiddenNotCharging) (\(lastBattery.percent)%)"
        }
    }

    private func refreshState(animated: Bool, forceMenuRebuild: Bool = true) {
        lastBattery = BatteryInfo.read()
        hiddenReason = nil

        // Detect fresh plug-in while already at 100% / charged -> brief 3.5s green confirmation flash
        let justPluggedIn = (previousACPower == false && lastBattery.isACPower == true)
        if !lastBattery.isACPower {
            briefConnectUntil = nil
            briefHideWorkItem?.cancel()
        } else if justPluggedIn && !lastBattery.shouldShow {
            briefConnectUntil = Date().addingTimeInterval(3.5)
            briefHideWorkItem?.cancel()
            let work = DispatchWorkItem { [weak self] in
                self?.briefConnectUntil = nil
                self?.refreshState(animated: true, forceMenuRebuild: false)
            }
            briefHideWorkItem = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.6, execute: work)
        }
        previousACPower = lastBattery.isACPower

        let inBriefConnect = (briefConnectUntil != nil && Date() < briefConnectUntil! && lastBattery.isACPower)

        let effectivePercent: Int
        var visible: Bool
        if let testPct = previewPercent {
            effectivePercent = testPct
            visible = true
        } else {
            effectivePercent = lastBattery.percent
            visible = lastBattery.shouldShow || inBriefConnect

            if visible {
                if prefs.hideInFullScreen, let screen = overlay.targetScreen(), MediaContextDetector.isFullScreenActive(on: screen) {
                    visible = false
                    hiddenReason = L10n.hiddenFullScreen
                } else if prefs.hideDuringVideo && MediaContextDetector.isVideoPlaying() {
                    visible = false
                    hiddenReason = L10n.hiddenVideo
                }
            }
        }

        overlay.update(percent: effectivePercent, visible: visible, prefs: prefs, animated: animated)
        let title = currentStatusTitle()
        if forceMenuRebuild || title != lastStatusTitle {
            lastStatusTitle = title
            rebuildMenu(statusTitle: title)
        }
    }

    private func rebuildMenu(statusTitle: String) {
        let menu = NSMenu()

        let header = NSMenuItem(title: statusTitle, action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)
        menu.addItem(.separator())

        // Preview submenu
        let previewItem = NSMenuItem(title: L10n.previewMenu, action: nil, keyEquivalent: "")
        let previewSub = NSMenu()
        let liveItem = NSMenuItem(title: L10n.liveMode, action: #selector(selectLive), keyEquivalent: "")
        liveItem.state = (previewPercent == nil) ? .on : .off
        previewSub.addItem(liveItem)
        previewSub.addItem(.separator())

        for (pct, label) in [(8, "8% (\(BatteryInfo.colorName(for: 8)))"),
                             (45, "45% (\(BatteryInfo.colorName(for: 45)))"),
                             (82, "82% (\(BatteryInfo.colorName(for: 82)))")] {
            let item = NSMenuItem(title: label, action: #selector(selectPreview(_:)), keyEquivalent: "")
            item.tag = pct
            item.state = (previewPercent == pct) ? .on : .off
            previewSub.addItem(item)
        }
        previewItem.submenu = previewSub
        menu.addItem(previewItem)

        // Shape submenu
        let shapeItem = NSMenuItem(title: L10n.shapeMenu, action: nil, keyEquivalent: "")
        let shapeSub = NSMenu()
        let notchItem = NSMenuItem(title: L10n.shapeNotch, action: #selector(selectShapeNotch), keyEquivalent: "")
        notchItem.state = (prefs.shape == .notch) ? .on : .off
        let pillItem = NSMenuItem(title: L10n.shapePill, action: #selector(selectShapePill), keyEquivalent: "")
        pillItem.state = (prefs.shape == .pill) ? .on : .off
        shapeSub.addItem(notchItem)
        shapeSub.addItem(pillItem)
        shapeItem.submenu = shapeSub
        menu.addItem(shapeItem)

        // Fit / Fine-tune submenu
        let fitItem = NSMenuItem(title: L10n.adjustMenu, action: nil, keyEquivalent: "")
        let fitSub = NSMenu()
        for (extra, title) in [(0, L10n.widthAuto), (56, L10n.widthCompact), (100, L10n.widthSlim), (140, L10n.widthWide)] {
            let item = NSMenuItem(title: title, action: #selector(selectWidthPreset(_:)), keyEquivalent: "")
            item.tag = extra
            item.state = (Int(prefs.extraWidth) == extra) ? .on : .off
            fitSub.addItem(item)
        }
        fitSub.addItem(.separator())
        fitSub.addItem(NSMenuItem(title: L10n.wider2, action: #selector(increaseWidth2), keyEquivalent: ""))
        fitSub.addItem(NSMenuItem(title: L10n.narrower2, action: #selector(decreaseWidth2), keyEquivalent: ""))
        fitSub.addItem(NSMenuItem(title: L10n.wider10, action: #selector(increaseWidth10), keyEquivalent: ""))
        fitSub.addItem(NSMenuItem(title: L10n.narrower10, action: #selector(decreaseWidth10), keyEquivalent: ""))
        fitSub.addItem(.separator())
        fitSub.addItem(NSMenuItem(title: L10n.heightPlus, action: #selector(increaseHeight), keyEquivalent: ""))
        fitSub.addItem(NSMenuItem(title: L10n.heightMinus, action: #selector(decreaseHeight), keyEquivalent: ""))
        fitSub.addItem(NSMenuItem(title: L10n.radiusPlus, action: #selector(increaseRadius), keyEquivalent: ""))
        fitSub.addItem(NSMenuItem(title: L10n.radiusMinus, action: #selector(decreaseRadius), keyEquivalent: ""))
        fitSub.addItem(.separator())
        fitSub.addItem(NSMenuItem(title: L10n.resetAuto, action: #selector(resetFit), keyEquivalent: ""))
        fitItem.submenu = fitSub
        menu.addItem(fitItem)

        // Thickness submenu
        let thickItem = NSMenuItem(title: L10n.thicknessMenu, action: nil, keyEquivalent: "")
        let thickSub = NSMenu()
        for (tag, title) in [(20, L10n.thin), (30, L10n.medium), (45, L10n.bold)] {
            let item = NSMenuItem(title: title, action: #selector(selectThickness(_:)), keyEquivalent: "")
            item.tag = tag
            item.state = (Int((prefs.lineWidth * 10).rounded()) == tag) ? .on : .off
            thickSub.addItem(item)
        }
        thickItem.submenu = thickSub
        menu.addItem(thickItem)

        // Direction submenu
        let dirItem = NSMenuItem(title: L10n.directionMenu, action: nil, keyEquivalent: "")
        let dirSub = NSMenu()
        let ltr = NSMenuItem(title: L10n.dirLeftToRight, action: #selector(selectDirLTR), keyEquivalent: "")
        ltr.state = (prefs.direction == .leftToRight) ? .on : .off
        let sym = NSMenuItem(title: L10n.dirSymmetric, action: #selector(selectDirSym), keyEquivalent: "")
        sym.state = (prefs.direction == .symmetric) ? .on : .off
        dirSub.addItem(ltr)
        dirSub.addItem(sym)
        dirItem.submenu = dirSub
        menu.addItem(dirItem)

        // Visual style submenu
        let styleItem = NSMenuItem(title: L10n.styleMenu, action: nil, keyEquivalent: "")
        let styleSub = NSMenu()
        let glassItem = NSMenuItem(title: L10n.styleGlass, action: #selector(selectStyleGlass), keyEquivalent: "")
        glassItem.state = (prefs.visualStyle == .liquidGlass) ? .on : .off
        let neonItem = NSMenuItem(title: L10n.styleNeon, action: #selector(selectStyleNeon), keyEquivalent: "")
        neonItem.state = (prefs.visualStyle == .neon) ? .on : .off
        styleSub.addItem(glassItem)
        styleSub.addItem(neonItem)
        styleItem.submenu = styleSub
        menu.addItem(styleItem)

        // Continuous charging fill animation toggle
        let flowItem = NSMenuItem(title: L10n.flowToggle, action: #selector(toggleFlow), keyEquivalent: "")
        flowItem.state = prefs.flowAnimationEnabled ? .on : .off
        menu.addItem(flowItem)

        // Glow toggle
        let glowItem = NSMenuItem(title: L10n.glowToggle, action: #selector(toggleGlow), keyEquivalent: "")
        glowItem.state = prefs.glowEnabled ? .on : .off
        menu.addItem(glowItem)

        menu.addItem(.separator())

        // Auto-hide toggles
        let hideFSItem = NSMenuItem(title: L10n.hideFullScreenToggle, action: #selector(toggleHideFullScreen), keyEquivalent: "")
        hideFSItem.state = prefs.hideInFullScreen ? .on : .off
        menu.addItem(hideFSItem)

        let hideVidItem = NSMenuItem(title: L10n.hideVideoToggle, action: #selector(toggleHideVideo), keyEquivalent: "")
        hideVidItem.state = prefs.hideDuringVideo ? .on : .off
        menu.addItem(hideVidItem)

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: L10n.quit, action: #selector(quitApp), keyEquivalent: "q"))

        statusItem.menu = menu
    }

    @objc private func selectLive() { previewPercent = nil; refreshState(animated: true) }
    @objc private func selectPreview(_ sender: NSMenuItem) { previewPercent = sender.tag; refreshState(animated: true) }
    @objc private func selectShapeNotch() { prefs.shape = .notch; refreshState(animated: false) }
    @objc private func selectShapePill() { prefs.shape = .pill; refreshState(animated: false) }
    @objc private func selectWidthPreset(_ sender: NSMenuItem) { prefs.extraWidth = CGFloat(sender.tag); refreshState(animated: false) }
    @objc private func increaseWidth2() { prefs.extraWidth += 2; refreshState(animated: false) }
    @objc private func decreaseWidth2() { prefs.extraWidth = max(-60, prefs.extraWidth - 2); refreshState(animated: false) }
    @objc private func increaseWidth10() { prefs.extraWidth += 10; refreshState(animated: false) }
    @objc private func decreaseWidth10() { prefs.extraWidth = max(-60, prefs.extraWidth - 10); refreshState(animated: false) }
    @objc private func increaseHeight() { prefs.extraHeight += 1; refreshState(animated: false) }
    @objc private func decreaseHeight() { prefs.extraHeight = max(-10, prefs.extraHeight - 1); refreshState(animated: false) }
    @objc private func increaseRadius() { prefs.extraCornerRadius = min(10, prefs.extraCornerRadius + 1); refreshState(animated: false) }
    @objc private func decreaseRadius() { prefs.extraCornerRadius = max(-8, prefs.extraCornerRadius - 1); refreshState(animated: false) }
    @objc private func resetFit() { prefs.resetAutoFit(); refreshState(animated: false) }
    @objc private func selectThickness(_ sender: NSMenuItem) { prefs.lineWidth = CGFloat(sender.tag) / 10.0; refreshState(animated: false) }
    @objc private func selectDirLTR() { prefs.direction = .leftToRight; refreshState(animated: true) }
    @objc private func selectDirSym() { prefs.direction = .symmetric; refreshState(animated: true) }
    @objc private func selectStyleGlass() { prefs.visualStyle = .liquidGlass; refreshState(animated: false) }
    @objc private func selectStyleNeon() { prefs.visualStyle = .neon; refreshState(animated: false) }
    @objc private func toggleFlow() { prefs.flowAnimationEnabled.toggle(); refreshState(animated: false) }
    @objc private func toggleGlow() { prefs.glowEnabled.toggle(); refreshState(animated: false) }
    @objc private func toggleHideFullScreen() { prefs.hideInFullScreen.toggle(); refreshState(animated: false) }
    @objc private func toggleHideVideo() { prefs.hideDuringVideo.toggle(); refreshState(animated: false) }
    @objc private func quitApp() { NSApp.terminate(nil) }
}

// MARK: - Main

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
