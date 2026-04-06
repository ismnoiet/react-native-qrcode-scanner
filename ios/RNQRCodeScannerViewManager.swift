import Foundation
import SwiftUI
import React

// MARK: - Hosting View

@objcMembers
public class RNQRCodeScannerHostingView: UIView {
    private var hostingController: UIHostingController<RNQRCodeScannerWrapper>?
    /// Internal SwiftUI-side scanning state.
    private var isScanningState: Bool = false

    /// Called by React Native when a QR code is scanned.
    public var onScan: RCTDirectEventBlock?

    /// Called by React Native when the scanner is dismissed (tap backdrop or scan).
    public var onClose: RCTDirectEventBlock?

    /// Controlled from React Native — set true to open, false to close.
    public var isScanning: NSNumber? {
        didSet {
            let next = isScanning?.boolValue ?? false
            guard next != isScanningState else { return }
            isScanningState = next
            updateWrapper()
        }
    }

    // MARK: Configurable props

    public var scannerHintText: NSString? {
        didSet { updateWrapper() }
    }

    /// Hex color string for the hint text. Defaults to white at 60% opacity.
    public var hintTextColor: NSString? {
        didSet { updateWrapper() }
    }

    /// Font size of the hint text in points. Defaults to 11.
    public var hintTextSize: NSNumber? {
        didSet { updateWrapper() }
    }

    /// Whether to show the hint text label. Defaults to true.
    public var showHintText: NSNumber? {
        didSet { updateWrapper() }
    }

    public var scanLineColor: NSString? {
        didSet { updateWrapper() }
    }

    /// Height of the animated scan line in points.
    public var scanLineHeight: NSNumber? {
        didSet { updateWrapper() }
    }

    /// Whether to show the animated scan line. Defaults to true.
    public var showScanLine: NSNumber? {
        didSet { updateWrapper() }
    }

    /// Duration in seconds for one sweep of the scan line. Defaults to 0.85.
    public var scanLineSpeed: NSNumber? {
        didSet { updateWrapper() }
    }

    /// Padding around the camera viewport inside the expanded pill (points).
    public var cameraBoxPadding: NSNumber? {
        didSet { updateWrapper() }
    }

    /// Hex color string for the border drawn around the camera viewport.
    public var cameraBorderColor: NSString? {
        didSet { updateWrapper() }
    }

    /// Whether to show the border around the camera viewport. Defaults to true.
    public var showCameraBorder: NSNumber? {
        didSet { updateWrapper() }
    }

    /// Hex color string for the scanner pill background. Defaults to black (#000000).
    public var cameraBackground: NSString? {
        didSet { updateWrapper() }
    }

    // MARK: Helpers

    private var resolvedConfig: RNQRCodeScannerConfig {
        var cfg = RNQRCodeScannerConfig()
        if let text = scannerHintText as String?, !text.isEmpty {
            cfg.hintText = text
        }
        if let hex = hintTextColor as String? {
            cfg.hintTextColor = Color(hex: hex) ?? .white.opacity(0.6)
        }
        if let size = hintTextSize?.doubleValue {
            cfg.hintTextSize = CGFloat(size)
        }
        if let show = showHintText?.boolValue {
            cfg.showHintText = show
        }
        if let hex = scanLineColor as String? {
            cfg.scanLineColor = Color(hex: hex) ?? .white
        }
        if let h = scanLineHeight?.doubleValue {
            cfg.scanLineHeight = CGFloat(h)
        }
        if let show = showScanLine?.boolValue {
            cfg.showScanLine = show
        }
        if let spd = scanLineSpeed?.doubleValue {
            cfg.scanLineSpeed = spd
        }
        if let pad = cameraBoxPadding?.doubleValue {
            cfg.cameraBoxPadding = CGFloat(pad)
        }
        if let hex = cameraBorderColor as String? {
            cfg.cameraBorderColor = Color(hex: hex) ?? .white
        }
        if let show = showCameraBorder?.boolValue {
            cfg.showCameraBorder = show
        }
        if let hex = cameraBackground as String? {
            cfg.cameraBackground = Color(hex: hex) ?? .black
        }
        return cfg
    }

    // MARK: Init

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    // MARK: View setup

    private func setupView() {
        backgroundColor = .clear
        rebuildHostingController()
    }

    private func updateWrapper() {
        hostingController?.rootView = makeWrapper()
    }

    private func makeWrapper() -> RNQRCodeScannerWrapper {
        RNQRCodeScannerWrapper(
            config: resolvedConfig,
            isScanning: Binding(
                get: { [weak self] in self?.isScanningState ?? false },
                set: { [weak self] newVal in
                    self?.isScanningState = newVal
                    if !newVal { self?.onClose?([:]) }
                }
            ),
            onScanCode: { [weak self] code in
                self?.onScan?(["code": code])
            },
            onClose: { [weak self] in
                self?.onClose?([:])
            }
        )
    }

    private func rebuildHostingController() {
        hostingController?.view.removeFromSuperview()

        let hc = UIHostingController(rootView: makeWrapper())
        hc.view.translatesAutoresizingMaskIntoConstraints = false
        hc.view.backgroundColor = .clear

        addSubview(hc.view)
        NSLayoutConstraint.activate([
            hc.view.topAnchor.constraint(equalTo: topAnchor),
            hc.view.leadingAnchor.constraint(equalTo: leadingAnchor),
            hc.view.trailingAnchor.constraint(equalTo: trailingAnchor),
            hc.view.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])

        /// Attach to the nearest view controller so SwiftUI lifecycle works properly.
        if let rootVC = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?
            .rootViewController {
            rootVC.addChild(hc)
            hc.didMove(toParent: rootVC)
        }

        self.hostingController = hc
    }
}

// MARK: - Color hex helper

private extension Color {
    /// Parses `"#RRGGBB"` or `"#RRGGBBAA"` hex strings.
    init?(hex: String) {
        var str = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if str.hasPrefix("#") { str.removeFirst() }
        guard str.count == 6 || str.count == 8 else { return nil }
        var value: UInt64 = 0
        guard Scanner(string: str).scanHexInt64(&value) else { return nil }
        let r, g, b, a: Double
        if str.count == 8 {
            r = Double((value >> 24) & 0xFF) / 255
            g = Double((value >> 16) & 0xFF) / 255
            b = Double((value >>  8) & 0xFF) / 255
            a = Double( value        & 0xFF) / 255
        } else {
            r = Double((value >> 16) & 0xFF) / 255
            g = Double((value >>  8) & 0xFF) / 255
            b = Double( value        & 0xFF) / 255
            a = 1
        }
        self.init(red: r, green: g, blue: b, opacity: a)
    }
}

// MARK: - SwiftUI Wrapper

/// Invisible SwiftUI wrapper — renders nothing visible.
/// It drives the `.qrScanner` full-screen cover via `isScanning`
/// and forwards the scanned code and dismiss events back to React Native.
struct RNQRCodeScannerWrapper: View {
    var config: RNQRCodeScannerConfig
    @Binding var isScanning: Bool
    var onScanCode: (String) -> Void
    var onClose: (() -> Void)?

    var body: some View {
        Color.clear
            .qrScanner(isScanning: $isScanning, config: config) { code in
                onScanCode(code)
            }
            .onChange(of: isScanning) { _, newValue in
                if !newValue { onClose?() }
            }
    }
}

