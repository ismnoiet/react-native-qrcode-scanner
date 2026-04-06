//
//  RNQRCodeScannerView.swift
//  RNQRCodeScanner
//

import SwiftUI
import AVFoundation

fileprivate struct CameraProperties {
    var session: AVCaptureSession = .init()
    var output: AVCaptureMetadataOutput = .init()
    var scannedCode: String?
    var permissionState: Permission?
    
    enum Permission: String {
        case idle = "Not Determined"
        case approved = "Access Granted"
        case denied = "Access Denied"
    }
    
    static func checkAndAskCameraPermission() async -> Permission? {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return Permission.approved
        case .notDetermined:
            /// Requesting Camera Access
            if await AVCaptureDevice.requestAccess(for: .video) {
                /// Permission Granted
                return Permission.approved
            } else {
                /// Permission Denied
                return Permission.denied
            }
        case .denied, .restricted: return Permission.denied
        default: return nil
        }
    }
}

extension View {
    @ViewBuilder
    func qrScanner(isScanning: Binding<Bool>, config: RNQRCodeScannerConfig = .init(), onScan: @escaping (String) -> Void) -> some View {
        self
            .modifier(QRScannerViewModifier(isScanning: isScanning, config: config, onScan: onScan))
    }
}

fileprivate struct QRScannerViewModifier: ViewModifier {
    @Binding var isScanning: Bool
    var config: RNQRCodeScannerConfig
    var onScan: (String) -> Void
    /// Modifier Properties
    @State private var showFullScreenCover: Bool = false
    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $showFullScreenCover) {
                RNQRCodeScannerView(config: config) {
                    isScanning = false
                  
                    Task { @MainActor in
                        showFullScreenCoverWithoutAnimation(false)
                    }
                } onScan: { code in
                    onScan(code)
                }
                .presentationBackground(.clear)
            }
            .onChange(of: isScanning) { oldValue, newValue in
                if newValue {
                    showFullScreenCoverWithoutAnimation(true)
                }
            }
    }
    
    private func showFullScreenCoverWithoutAnimation(_ status: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            showFullScreenCover = status
        }
    }
}

// MARK: - Scanner Config

struct RNQRCodeScannerConfig {
    /// Label shown below the camera box. Defaults to "Scan your QR code".
    var hintText: String = "Scan your QR code"
    /// Color of the hint text. Defaults to white.secondary.
    var hintTextColor: Color = .white.opacity(0.6)
    /// Font size of the hint text in points. Defaults to 11 (caption2).
    var hintTextSize: CGFloat = 11
    /// Whether to show the hint text label. Defaults to true.
    var showHintText: Bool = true
    /// Color of the animated scan line. Defaults to white.
    var scanLineColor: Color = .white
    /// Height of the animated scan line in points. Defaults to 2.5.
    var scanLineHeight: CGFloat = 2.5
    /// Whether to show the animated scan line. Defaults to true.
    var showScanLine: Bool = true
    /// Duration in seconds for one sweep of the scan line. Defaults to 0.85.
    var scanLineSpeed: Double = 0.85
    /// Padding around the camera box inside the expanded pill. Defaults to 80.
    var cameraBoxPadding: CGFloat = 80
    /// Color of the rounded border drawn around the camera viewport. Defaults to white.
    var cameraBorderColor: Color = .white
    /// Whether to draw the border around the camera viewport. Defaults to true.
    var showCameraBorder: Bool = true
    /// Background color of the scanner pill (the area behind the camera). Defaults to black.
    var cameraBackground: Color = .black
}

fileprivate struct RNQRCodeScannerView: View {
    var config: RNQRCodeScannerConfig = .init()
    var onClose: () -> ()
    var onScan: (String) -> Void
    /// View Properties
    @State private var isInitialized: Bool = false
    @State private var showContent: Bool = false
    @State private var isExpanding: Bool = false
    @State private var camera: CameraProperties = .init()
    @Environment(\.openURL) private var openURL
    var body: some View {
        GeometryReader {
            let size = $0.size
            let safeArea = $0.safeAreaInsets
            
            /// Dynamic Island
            let haveDynamicIsland: Bool = safeArea.top >= 59
            let dynamicIslandWidth: CGFloat = 120
            let dynamicIslandHeight: CGFloat = 36
            let topOffset: CGFloat = haveDynamicIsland ? (11 + max((safeArea.top - 59), 0)) : (isExpanding ? (nonDynamicIslandHaveSpacing ? safeArea.top : -20) : -50)
            
            let expandedWidth: CGFloat = size.width - 30
            /// For making it square
            let expandedHeight: CGFloat = expandedWidth
            
            ZStack(alignment: .top) {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .contentShape(.rect)
                    .opacity(isExpanding ? 1 : 0)
                    .onTapGesture {
                        toggle(false)
                    }
                
                /// Scanner Animated View
                if showContent {
                    ScannerContainerView(
                        isExpanding: isExpanding,
                        expandedWidth: expandedWidth,
                        expandedHeight: expandedHeight,
                        dynamicIslandWidth: dynamicIslandWidth,
                        dynamicIslandHeight: dynamicIslandHeight,
                        topOffset: topOffset,
                        nonDynamicIslandHaveSpacing: nonDynamicIslandHaveSpacing,
                        haveDynamicIsland: haveDynamicIsland,
                        hintText: config.hintText,
                        hintTextColor: config.hintTextColor,
                        hintTextSize: config.hintTextSize,
                        showHintText: config.showHintText,
                        cameraBoxPadding: config.cameraBoxPadding,
                        cameraBackground: config.cameraBackground,
                        cameraContent: { cameraSize in ScannerView(cameraSize) },
                        permissionDeniedContent: { PermissionDeniedView() },
                        onShowContentFalse: { showContent = false },
                        onClose: onClose
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
            .task {
                guard !isInitialized else { return }
                isInitialized = true
                showContent = true
                try? await Task.sleep(for: .seconds(0.05))
                toggle(true)
                camera.permissionState = await CameraProperties.checkAndAskCameraPermission()
            }
            .onChange(of: camera.scannedCode) { oldValue, newValue in
                if let newValue {
                    onScan(newValue)
                    toggle(false)
                }
            }
        }
        .statusBarHidden()
    }
    
    /// Scanner View
    @ViewBuilder
    private func ScannerView(_ size: CGSize) -> some View {
        let shape = RoundedRectangle(cornerRadius: 30, style: .continuous)
        
        ZStack {
            /// Camera AVSessionLayer View!
            if let permissionState = camera.permissionState {
                if permissionState == .approved {
                    CameraLayerView(size: size, camera: $camera)
                        .overlay(alignment: .top) {
                            ScannerAnimation(
                                size.height,
                                color: config.scanLineColor,
                                lineHeight: config.scanLineHeight,
                                visible: config.showScanLine,
                                speed: config.scanLineSpeed
                            )
                        }
                }
            }
            
            shape
                .stroke(config.cameraBorderColor, lineWidth: config.showCameraBorder ? 2 : 0)
        }
        .frame(width: size.width, height: size.height)
        .clipShape(shape)
    }
    
    /// Permission Denied View
    @ViewBuilder
    private func PermissionDeniedView() -> some View {
        /// Showing Info with Setting url to change the camera settings!
        VStack(spacing: 4) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 45))
                .foregroundStyle(.white)

            Text("Permission denied")
                .font(.caption)
                .foregroundStyle(.red)
            
            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                Button("Go to Settings") {
                    openURL(settingsURL)
                }
                .font(.caption)
                .foregroundStyle(.white)
                .underline()
            }
        }
        .fixedSize()
        .compositingGroup()
        .opacity(camera.permissionState == .denied ? 1 : 0)
        .blur(radius: isExpanding ? 0 : 15)
        .opacity(isExpanding ? 1 : 0)
    }
    
    /// Scanner Animation
    @ViewBuilder
    private func ScannerAnimation(_ height: CGFloat, color: Color = .white, lineHeight: CGFloat = 2.5, visible: Bool = true, speed: Double = 0.85) -> some View {
        if visible {
            Rectangle()
                .fill(color)
                .frame(height: lineHeight)
                .phaseAnimator([false, true], content: { content, isScanning in
                  content
                        .shadow(color: .black.opacity(0.8), radius: 8, x: 0, y: isScanning ? 15 : -15)
                        .offset(y: isScanning ? height : 0)
                }, animation: { _ in
                        .easeInOut(duration: speed).delay(0.1)
                })
        }
    }
    
    private func toggle(_ status: Bool) {
        withAnimation(.interpolatingSpring(duration: 0.35, bounce: 0, initialVelocity: 0)) {
            isExpanding = status
        }
        
        if !status {
            /// Stopping Session (Saftey Way)
            DispatchQueue.global(qos: .background).async {
                camera.session.stopRunning()
            }
        }
    }
    
    var nonDynamicIslandHaveSpacing: Bool {
        return true
    }
}

// MARK: - ScannerContainerView

/// Wraps the scanner pill shape:
/// - iOS 26+: uses ConcentricRectangle for liquid-glass style concentric corners
/// - Earlier iOS: falls back to a RoundedRectangle with a continuous corner style
fileprivate struct ScannerContainerView<CameraContent: View, PermissionContent: View>: View {
    var isExpanding: Bool
    var expandedWidth: CGFloat
    var expandedHeight: CGFloat
    var dynamicIslandWidth: CGFloat
    var dynamicIslandHeight: CGFloat
    var topOffset: CGFloat
    var nonDynamicIslandHaveSpacing: Bool
    var haveDynamicIsland: Bool
    var hintText: String
    var hintTextColor: Color = .white.opacity(0.6)
    var hintTextSize: CGFloat = 11
    var showHintText: Bool = true
    var cameraBoxPadding: CGFloat
    var cameraBackground: Color = .black
    @ViewBuilder var cameraContent: (CGSize) -> CameraContent
    @ViewBuilder var permissionDeniedContent: () -> PermissionContent
    var onShowContentFalse: () -> Void
    var onClose: () -> Void

    var body: some View {
        if #available(iOS 26, *) {
            ConcentricRectangle(corners: .concentric(minimum: .fixed(30)), isUniform: true)
                .fill(cameraBackground)
                .scannerOverlays(
                    isExpanding: isExpanding,
                    nonDynamicIslandHaveSpacing: nonDynamicIslandHaveSpacing,
                    haveDynamicIsland: haveDynamicIsland,
                    hintText: hintText,
                    hintTextColor: hintTextColor,
                    hintTextSize: hintTextSize,
                    showHintText: showHintText,
                    cameraBoxPadding: cameraBoxPadding,
                    cameraContent: cameraContent,
                    permissionDeniedContent: permissionDeniedContent
                )
                .scannerFrame(
                    isExpanding: isExpanding,
                    expandedWidth: expandedWidth,
                    expandedHeight: expandedHeight,
                    dynamicIslandWidth: dynamicIslandWidth,
                    dynamicIslandHeight: dynamicIslandHeight,
                    topOffset: topOffset,
                    onShowContentFalse: onShowContentFalse,
                    onClose: onClose
                )
        } else {
            RoundedRectangle(cornerRadius: isExpanding ? 30 : 18, style: .continuous)
                .fill(cameraBackground)
                .scannerOverlays(
                    isExpanding: isExpanding,
                    nonDynamicIslandHaveSpacing: nonDynamicIslandHaveSpacing,
                    haveDynamicIsland: haveDynamicIsland,
                    hintText: hintText,
                    hintTextColor: hintTextColor,
                    hintTextSize: hintTextSize,
                    showHintText: showHintText,
                    cameraBoxPadding: cameraBoxPadding,
                    cameraContent: cameraContent,
                    permissionDeniedContent: permissionDeniedContent
                )
                .scannerFrame(
                    isExpanding: isExpanding,
                    expandedWidth: expandedWidth,
                    expandedHeight: expandedHeight,
                    dynamicIslandWidth: dynamicIslandWidth,
                    dynamicIslandHeight: dynamicIslandHeight,
                    topOffset: topOffset,
                    onShowContentFalse: onShowContentFalse,
                    onClose: onClose
                )
        }
    }
}

// MARK: - Shape Overlay / Frame Modifiers

fileprivate extension View {
    @ViewBuilder
    func scannerOverlays<CameraContent: View, PermissionContent: View>(
        isExpanding: Bool,
        nonDynamicIslandHaveSpacing: Bool,
        haveDynamicIsland: Bool,
        hintText: String,
        hintTextColor: Color = .white.opacity(0.6),
        hintTextSize: CGFloat = 11,
        showHintText: Bool = true,
        cameraBoxPadding: CGFloat,
        @ViewBuilder cameraContent: @escaping (CGSize) -> CameraContent,
        @ViewBuilder permissionDeniedContent: @escaping () -> PermissionContent
    ) -> some View {
        self
            .overlay {
                GeometryReader { proxy in
                    let cameraSize = proxy.size
                    cameraContent(cameraSize)
                }
                .overlay(alignment: .bottom) {
                    if showHintText {
                        Text(hintText)
                            .font(.system(size: hintTextSize))
                            .foregroundStyle(hintTextColor)
                            .lineLimit(1)
                            .fixedSize()
                            .offset(y: 25)
                    }
                }
                .padding(cameraBoxPadding)
                .compositingGroup()
                .blur(radius: isExpanding ? 0 : 15)
                .opacity(isExpanding ? 1 : 0)
                .geometryGroup()
                .offset(y: nonDynamicIslandHaveSpacing || haveDynamicIsland ? 0 : 10)
            }
            .overlay {
                permissionDeniedContent()
            }
    }

    @ViewBuilder
    func scannerFrame(
        isExpanding: Bool,
        expandedWidth: CGFloat,
        expandedHeight: CGFloat,
        dynamicIslandWidth: CGFloat,
        dynamicIslandHeight: CGFloat,
        topOffset: CGFloat,
        onShowContentFalse: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) -> some View {
        self
            .frame(
                width: isExpanding ? expandedWidth : dynamicIslandWidth,
                height: isExpanding ? expandedHeight : dynamicIslandHeight
            )
            .offset(y: topOffset)
            .background {
                if isExpanding {
                    Rectangle()
                        .fill(.clear)
                        .onDisappear {
                            onShowContentFalse()
                        }
                }
            }
            .transition(.identity)
            .onDisappear {
                onClose()
            }
    }
}

// MARK: -

fileprivate struct CameraLayerView: UIViewRepresentable {
    var size: CGSize
    @Binding var camera: CameraProperties
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .init(origin: .zero, size: size))
        view.backgroundColor = .clear
        
        /// Setting up camera layer
        let layer = AVCaptureVideoPreviewLayer(session: camera.session)
        layer.frame = .init(origin: .zero, size: size)
        layer.videoGravity = .resizeAspectFill
        layer.masksToBounds = true
        view.layer.addSublayer(layer)
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        var parent: CameraLayerView
        init(parent: CameraLayerView) {
            self.parent = parent
            super.init()
            Task {
                setupCamera()
            }
        }
        
        func setupCamera() {
            do {
                let session = parent.camera.session
                let output = parent.camera.output
                
                guard !session.isRunning else { return }
                /// Finding Back Camera
                guard let device = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInWideAngleCamera], mediaType: .video, position: .back).devices.first else {
                    return
                }
                
                /// Camera Input
                let input = try AVCaptureDeviceInput(device: device)
                /// For Extra Saftey
                /// Checking Whether input & output can be added to the session
                guard session.canAddInput(input), session.canAddOutput(output) else {
                    return
                }
                
                /// Adding Input & ouptut to Camera Session
                session.beginConfiguration()
                session.addInput(input)
                session.addOutput(output)
                /// Setting Ouput config to read QR Codes
                output.metadataObjectTypes = [.qr]
                /// Adding Delegate to Retreive the Fetched QR Code From Camera
                output.setMetadataObjectsDelegate(self, queue: .main)
                session.commitConfiguration()
                /// Starting Session
                /// NOTE: Session must be started in background thread
                DispatchQueue.global(qos: .background).async {
                    session.startRunning()
                }
            } catch {
                print(error.localizedDescription)
            }
        }
        
        func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
            /// FETCH QR CODE
            if let object = metadataObjects.first as? AVMetadataMachineReadableCodeObject, let code = object.stringValue {
                /// One Time Update
                guard parent.camera.scannedCode == nil else { return }
                parent.camera.scannedCode = code
                AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            }
        }
    }
}
