import { useState } from 'react';
import {
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Switch,
  Text,
  View,
} from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { QRCodeScanner } from '@ismnoiet/react-native-qrcode-scanner';

const COLORS = [
  '#ffffff', '#000000', '#e64a11', '#4CAF50',
  '#2196F3', '#FF9800', '#9C27B0', '#e0c22f',
];

const T = {
  bg:          '#f6f8fa',
  surface:     '#ffffff',
  border:      '#d0d7de',
  text:        '#24292f',
  muted:       '#57606a',
  subtle:      '#8c959f',
  accent:      '#0969da',
  accentMuted: '#ddf4ff',
  success:     '#1a7f37',
  mono:        'Menlo, Courier New, monospace' as const,
};

function ToggleRow({
  label,
  description,
  value,
  onChange,
}: {
  label: string;
  description?: string;
  value: boolean;
  onChange: (v: boolean) => void;
}) {
  return (
    <View style={s.row}>
      <View style={{ flex: 1, marginRight: 12 }}>
        <Text style={s.rowLabel}>{label}</Text>
        {description ? <Text style={s.rowDesc}>{description}</Text> : null}
      </View>
      <Switch
        value={value}
        onValueChange={onChange}
        trackColor={{ false: T.border, true: T.success }}
        thumbColor={Platform.OS === 'android' ? T.surface : undefined}
        ios_backgroundColor={T.border}
      />
    </View>
  );
}

function SliderRow({
  label,
  value,
  min,
  max,
  step,
  format,
  onChange,
}: {
  label: string;
  value: number;
  min: number;
  max: number;
  step: number;
  format?: (v: number) => string;
  onChange: (v: number) => void;
}) {
  const steps = Math.round((max - min) / step);
  const pct   = (value - min) / (max - min);
  const fmt   = format ?? ((v: number) => String(Math.round(v * 100) / 100));

  return (
    <View style={s.sliderRow}>
      <View style={s.sliderHead}>
        <Text style={s.rowLabel}>{label}</Text>
        <Text style={s.badge}>{fmt(value)}</Text>
      </View>
      <View style={s.track}>
        <View style={s.trackBg} />
        <View style={[s.trackFill, { flex: pct }]} />
        <View style={{ flex: 1 - pct }} />
        <View style={StyleSheet.absoluteFillObject} pointerEvents="box-none">
          <View style={s.ticks}>
            {Array.from({ length: steps + 1 }).map((_, i) => {
              const v = Math.round((min + i * step) * 100) / 100;
              return (
                <Pressable
                  key={i}
                  hitSlop={10}
                  onPress={() => onChange(v)}
                  style={[s.tick, v <= value && s.tickOn]}
                />
              );
            })}
          </View>
        </View>
      </View>
      <View style={s.trackEdges}>
        <Text style={s.trackEdge}>{fmt(min)}</Text>
        <Text style={s.trackEdge}>{fmt(max)}</Text>
      </View>
    </View>
  );
}

function ColorRow({
  label,
  value,
  onChange,
}: {
  label: string;
  value: string;
  onChange: (c: string) => void;
}) {
  return (
    <View style={s.colorRow}>
      <Text style={s.rowLabel}>{label}</Text>
      <View style={s.swatches}>
        {COLORS.map((c) => (
          <Pressable
            key={c}
            onPress={() => onChange(c)}
            style={[s.swatch, { backgroundColor: c }, value.toLowerCase() === c.toLowerCase() && s.swatchOn]}
          />
        ))}
      </View>
    </View>
  );
}

function GroupHeader({ title }: { title: string }) {
  return (
    <View style={s.groupHeader}>
      <Text style={s.groupTitle}>{title}</Text>
    </View>
  );
}

function Sep()      { return <View style={s.sep} />; }
function GroupSep() { return <View style={s.groupSep} />; }

export function QRCodeScannerDemo() {
  const insets = useSafeAreaInsets();
  const [scanning, setScanning] = useState(false);
  const [lastCode, setLastCode] = useState<string | null>(null);

  const [showScanLine,   setShowScanLine]   = useState(true);
  const [scanLineColor,  setScanLineColor]  = useState('#ffffff');
  const [scanLineHeight, setScanLineHeight] = useState(2.5);
  const [scanLineSpeed,  setScanLineSpeed]  = useState(0.85);

  const [showBorder,  setShowBorder]  = useState(true);
  const [borderColor, setBorderColor] = useState('#ffffff');

  const [boxPadding, setBoxPadding] = useState(60);
  const [bgColor,    setBgColor]    = useState('#000000');

  const [showHint,  setShowHint]  = useState(true);
  const [hintColor, setHintColor] = useState('#ffffff');
  const [hintSize,  setHintSize]  = useState(11);

  return (
    <View style={[s.root, { paddingTop: insets.top }]}>

      <View style={s.header}>
        <Text style={s.headerTitle}>QR Code Scanner</Text>
        <Text style={s.headerSub}>react-native-qrcode-scanner</Text>
      </View>

      <ScrollView
        style={s.scroll}
        contentContainerStyle={{ paddingHorizontal: 16, paddingTop: 14, paddingBottom: insets.bottom + 24 }}
        showsVerticalScrollIndicator={false}
      >
        <Pressable
          style={({ pressed }) => [s.scanBtn, pressed && s.scanBtnPressed]}
          onPress={() => setScanning(true)}
        >
          <Text style={s.scanBtnLabel}>Scan QR Code</Text>
        </Pressable>

        <View style={s.resultCard}>
          <Text style={s.resultKey}>Last scanned</Text>
          <Text style={[s.resultValue, !lastCode && s.resultEmpty]} numberOfLines={2}>
            {lastCode ?? 'No code scanned yet'}
          </Text>
        </View>

        <Text style={s.sectionLabel}>CONFIGURATION</Text>
        <View style={s.settingsCard}>

          <GroupHeader title="Scan Line" />
          <ToggleRow label="Show scan line" description="Animated sweep across the camera viewport" value={showScanLine} onChange={setShowScanLine} />
          <Sep />
          <ColorRow label="Line color" value={scanLineColor} onChange={setScanLineColor} />
          <Sep />
          <SliderRow label="Line height" value={scanLineHeight} min={1} max={8} step={0.5} format={(v) => `${v}pt`} onChange={setScanLineHeight} />
          <Sep />
          <SliderRow label="Speed" value={scanLineSpeed} min={0.3} max={2.5} step={0.1} format={(v) => `${v.toFixed(1)}s`} onChange={setScanLineSpeed} />

          <GroupSep />

          <GroupHeader title="Camera Border" />
          <ToggleRow label="Show border" description="Rounded outline around the camera viewport" value={showBorder} onChange={setShowBorder} />
          <Sep />
          <ColorRow label="Border color" value={borderColor} onChange={setBorderColor} />

          <GroupSep />

          <GroupHeader title="Camera Box" />
          <SliderRow label="Padding" value={boxPadding} min={20} max={120} step={10} format={(v) => `${v}pt`} onChange={setBoxPadding} />
          <Sep />
          <ColorRow label="Background" value={bgColor} onChange={setBgColor} />

          <GroupSep />

          <GroupHeader title="Hint Text" />
          <ToggleRow label="Show hint text" description="Label displayed below the camera viewport" value={showHint} onChange={setShowHint} />
          <Sep />
          <ColorRow label="Text color" value={hintColor} onChange={setHintColor} />
          <Sep />
          <SliderRow label="Font size" value={hintSize} min={9} max={20} step={1} format={(v) => `${v}pt`} onChange={setHintSize} />

        </View>
      </ScrollView>

      <QRCodeScanner
        isScanning={scanning}
        onClose={() => setScanning(false)}
        onScan={(e) => { setLastCode(e.nativeEvent.code); setScanning(false); }}
        scannerHintText="Point at a QR code"
        showScanLine={showScanLine}
        scanLineColor={scanLineColor}
        scanLineHeight={scanLineHeight}
        scanLineSpeed={scanLineSpeed}
        showCameraBorder={showBorder}
        cameraBorderColor={borderColor}
        cameraBoxPadding={boxPadding}
        cameraBackground={bgColor}
        showHintText={showHint}
        hintTextColor={hintColor}
        hintTextSize={hintSize}
      />
    </View>
  );
}

const s = StyleSheet.create({
  root:   { flex: 1, backgroundColor: T.bg },
  scroll: { flex: 1 },

  header: {
    paddingHorizontal: 16,
    paddingVertical: 12,
    backgroundColor: T.surface,
    borderBottomWidth: 1,
    borderBottomColor: T.border,
  },
  headerTitle: { fontSize: 15, fontWeight: '600', color: T.text },
  headerSub:   { fontSize: 11, color: T.muted, marginTop: 1 },

  scanBtn: {
    backgroundColor: T.text,
    borderRadius: 999,
    paddingVertical: 13,
    alignItems: 'center',
    marginBottom: 10,
  },
  scanBtnPressed: { opacity: 0.72 },
  scanBtnLabel: { color: '#fff', fontSize: 14, fontWeight: '600', letterSpacing: 0.2 },

  resultCard: {
    backgroundColor: T.surface,
    borderWidth: 1,
    borderColor: T.border,
    borderRadius: 6,
    paddingHorizontal: 16,
    paddingVertical: 14,
    marginBottom: 14,
    alignItems: 'center',
  },
  resultKey:   { fontSize: 10, fontWeight: '600', color: T.subtle, letterSpacing: 0.5, textTransform: 'uppercase', marginBottom: 6 },
  resultValue: { fontSize: 16, fontWeight: '700', color: T.text, textAlign: 'center' },
  resultEmpty: { fontSize: 13, fontWeight: '400', color: T.subtle },

  sectionLabel: {
    fontSize: 10,
    fontWeight: '600',
    color: T.subtle,
    letterSpacing: 0.6,
    marginBottom: 6,
  },

  settingsCard: {
    backgroundColor: T.surface,
    borderWidth: 1,
    borderColor: T.border,
    borderRadius: 6,
    overflow: 'hidden',
  },

  groupHeader: { paddingHorizontal: 14, paddingTop: 10, paddingBottom: 5 },
  groupTitle: {
    fontSize: 11,
    fontWeight: '600',
    color: T.muted,
    letterSpacing: 0.3,
    textTransform: 'uppercase',
  },

  sep:      { height: StyleSheet.hairlineWidth, backgroundColor: T.border, marginLeft: 14 },
  groupSep: { height: 6, backgroundColor: T.bg, borderTopWidth: 1, borderBottomWidth: 1, borderColor: T.border },

  row: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 14,
    paddingVertical: 9,
    minHeight: 42,
  },
  rowLabel: { fontSize: 13, color: T.text, fontWeight: '500' },
  rowDesc:  { fontSize: 11, color: T.muted, marginTop: 1 },

  sliderRow:  { paddingHorizontal: 14, paddingTop: 9, paddingBottom: 8 },
  sliderHead: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 },
  badge: {
    fontSize: 11,
    fontFamily: T.mono,
    color: T.accent,
    backgroundColor: T.accentMuted,
    paddingHorizontal: 6,
    paddingVertical: 1,
    borderRadius: 4,
    overflow: 'hidden',
  },
  track: { flexDirection: 'row', alignItems: 'center', height: 18, position: 'relative' },
  trackBg: {
    ...StyleSheet.absoluteFillObject,
    height: 3, top: 7.5, borderRadius: 2,
    backgroundColor: T.border,
  },
  trackFill: {
    height: 3, borderRadius: 2,
    backgroundColor: T.text,
    marginTop: 7.5, alignSelf: 'flex-start',
  },
  ticks: { flex: 1, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  tick: {
    width: 10, height: 10, borderRadius: 5,
    backgroundColor: T.border,
    borderWidth: 1.5, borderColor: T.surface,
  },
  tickOn:     { backgroundColor: T.text },
  trackEdges: { flexDirection: 'row', justifyContent: 'space-between', marginTop: 3 },
  trackEdge:  { fontSize: 10, color: T.subtle, fontFamily: T.mono },

  colorRow: { paddingHorizontal: 14, paddingVertical: 9 },
  swatches: { flexDirection: 'row', gap: 6, marginTop: 7 },
  swatch: {
    width: 20, height: 20, borderRadius: 4,
    borderWidth: 1, borderColor: T.border,
  },
  swatchOn: { borderWidth: 2, borderColor: T.accent, transform: [{ scale: 1.2 }] },
});
