import React from 'react';
import {
  requireNativeComponent,
  ViewStyle,
  StyleSheet,
  Platform,
  NativeSyntheticEvent,
} from 'react-native';

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

export interface QRCodeScannerEventData {
  /** The raw string value decoded from the QR code. */
  code: string;
}

export interface QRCodeScannerProps {
  /**
   * Controls whether the scanner is visible.
   * Set to `true` to open the scanner (e.g. from a button press),
   * set to `false` (or let the scanner dismiss itself) to close it.
   */
  isScanning: boolean;
  /**
   * Called when the scanner is dismissed — either by tapping the backdrop
   * or after a successful scan. Use this to set your `isScanning` state back
   * to `false`.
   */
  onClose?: () => void;
  /**
   * Fires every time a QR code is successfully scanned.
   * The decoded value is available at `event.nativeEvent.code`.
   */
  onScan?: (event: NativeSyntheticEvent<QRCodeScannerEventData>) => void;
  /**
   * Label displayed below the camera viewport.
   * @default "Scan your QR code"
   */
  scannerHintText?: string;
  /**
   * Hex color string for the hint text (e.g. `"#FFFFFF"` or `"#FFFFFFAA"`).
   * @default "#FFFFFF99" (white at ~60% opacity)
   */
  hintTextColor?: string;
  /**
   * Font size of the hint text in points.
   * @default 11
   */
  hintTextSize?: number;
  /**
   * Whether to show the hint text label below the camera viewport.
   * @default true
   */
  showHintText?: boolean;
  /**
   * Hex color string for the animated scan line (e.g. `"#00FF00"` or `"#00FF00FF"`).
   * @default "#FFFFFF"
   */
  scanLineColor?: string;
  /**
   * Height of the animated scan line in points.
   * @default 2.5
   */
  scanLineHeight?: number;
  /**
   * Whether to show the animated scan line.
   * @default true
   */
  showScanLine?: boolean;
  /**
   * Duration in seconds for one full sweep of the scan line.
   * Lower = faster, higher = slower.
   * @default 0.85
   */
  scanLineSpeed?: number;
  /**
   * Padding (in points) around the camera viewport inside the expanded pill.
   * Larger values make the camera box smaller.
   * @default 80
   */
  cameraBoxPadding?: number;
  /**
   * Hex color string for the border drawn around the camera viewport (e.g. `"#FF0000"`).
   * @default "#FFFFFF"
   */
  cameraBorderColor?: string;
  /**
   * Whether to show the border around the camera viewport.
   * @default true
   */
  showCameraBorder?: boolean;
  /**
   * Hex color string for the scanner pill background (the area around the camera feed).
   * Accepts `"#RRGGBB"` or `"#RRGGBBAA"` format.
   * @default "#000000"
   */
  cameraBackground?: string;
}

// ---------------------------------------------------------------------------
// Native component (internal types include the extra native-only props)
// ---------------------------------------------------------------------------

interface NativeProps extends Omit<QRCodeScannerProps, 'onClose'> {
  style?: ViewStyle;
  onClose?: (event: NativeSyntheticEvent<{}>) => void;
}

const NativeQRCodeScanner =
  Platform.OS === 'ios'
    ? requireNativeComponent<NativeProps>('QRCodeScanner')
    : null;

// ---------------------------------------------------------------------------
// Public component
// ---------------------------------------------------------------------------

/**
 * QRCodeScanner
 *
 * An invisible native trigger. Place it anywhere in your tree and control
 * visibility with the `isScanning` prop. Open the scanner from any React
 * Native pressable element by toggling that state.
 *
 * Add `NSCameraUsageDescription` to your `Info.plist` before use.
 *
 * @example
 * ```tsx
 * import { useState } from 'react';
 * import { Button, View } from 'react-native';
 * import { QRCodeScanner } from '@ismnoiet/react-native-qrcode-scanner';
 *
 * export default function App() {
 *   const [scanning, setScanning] = useState(false);
 *
 *   return (
 *     <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center' }}>
 *       <Button title="Scan QR Code" onPress={() => setScanning(true)} />
 *
 *       <QRCodeScanner
 *         isScanning={scanning}
 *         onClose={() => setScanning(false)}
 *         onScan={(e) => {
 *           console.log('Scanned:', e.nativeEvent.code);
 *           setScanning(false);
 *         }}
 *         scannerHintText="Point at a QR code"
 *         scanLineColor="#00FF00"
 *       />
 *     </View>
 *   );
 * }
 * ```
 */
export const QRCodeScanner: React.FC<QRCodeScannerProps> = ({
  isScanning,
  onClose,
  onScan,
  scannerHintText,
  hintTextColor,
  hintTextSize,
  showHintText,
  scanLineColor,
  scanLineHeight,
  showScanLine,
  scanLineSpeed,
  cameraBoxPadding,
  cameraBorderColor,
  showCameraBorder,
  cameraBackground,
}) => {
  if (Platform.OS !== 'ios') {
    console.warn('QRCodeScanner is only available on iOS');
    return null;
  }

  if (!NativeQRCodeScanner) {
    console.warn('QRCodeScanner native module not found');
    return null;
  }

  return (
    <NativeQRCodeScanner
      style={styles.hidden}
      isScanning={isScanning}
      onClose={onClose ? () => onClose() : undefined}
      onScan={onScan}
      scannerHintText={scannerHintText}
      hintTextColor={hintTextColor}
      hintTextSize={hintTextSize}
      showHintText={showHintText}
      scanLineColor={scanLineColor}
      scanLineHeight={scanLineHeight}
      showScanLine={showScanLine}
      scanLineSpeed={scanLineSpeed}
      cameraBoxPadding={cameraBoxPadding}
      cameraBorderColor={cameraBorderColor}
      showCameraBorder={showCameraBorder}
      cameraBackground={cameraBackground}
    />
  );
};

const styles = StyleSheet.create({
  // The native view is invisible — the scanner presents as a fullscreen cover.
  hidden: {
    width: 0,
    height: 0,
    position: 'absolute',
  },
});
