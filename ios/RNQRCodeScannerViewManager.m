#import <React/RCTBridgeModule.h>
#import <React/RCTViewManager.h>

// The Swift-generated header for this pod is named after the module.
// CocoaPods sets DEFINES_MODULE=YES and SWIFT_VERSION, so Clang generates
// <react_native_qrcode_scanner/react_native_qrcode_scanner-Swift.h>.
// We use the module import form which works regardless of the exact header name.
#import "react_native_qrcode_scanner-Swift.h"

@interface RNQRCodeScannerViewManager : RCTViewManager
@end

@implementation RNQRCodeScannerViewManager

RCT_EXPORT_MODULE(QRCodeScanner)

- (UIView *)view
{
    return [[RNQRCodeScannerHostingView alloc] init];
}

RCT_EXPORT_VIEW_PROPERTY(onScan, RCTDirectEventBlock)
RCT_EXPORT_VIEW_PROPERTY(onClose, RCTDirectEventBlock)
RCT_EXPORT_VIEW_PROPERTY(isScanning, NSNumber)
RCT_EXPORT_VIEW_PROPERTY(scannerHintText, NSString)
RCT_EXPORT_VIEW_PROPERTY(hintTextColor, NSString)
RCT_EXPORT_VIEW_PROPERTY(hintTextSize, NSNumber)
RCT_EXPORT_VIEW_PROPERTY(showHintText, NSNumber)
RCT_EXPORT_VIEW_PROPERTY(scanLineColor, NSString)
RCT_EXPORT_VIEW_PROPERTY(scanLineHeight, NSNumber)
RCT_EXPORT_VIEW_PROPERTY(showScanLine, NSNumber)
RCT_EXPORT_VIEW_PROPERTY(scanLineSpeed, NSNumber)
RCT_EXPORT_VIEW_PROPERTY(cameraBoxPadding, NSNumber)
RCT_EXPORT_VIEW_PROPERTY(cameraBorderColor, NSString)
RCT_EXPORT_VIEW_PROPERTY(showCameraBorder, NSNumber)
RCT_EXPORT_VIEW_PROPERTY(cameraBackground, NSString)

+ (BOOL)requiresMainQueueSetup
{
    return YES;
}

@end
