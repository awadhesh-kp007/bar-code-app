import React, { useState } from 'react';
import {
  StyleSheet,
  Text,
  View,
  TouchableOpacity,
  Alert,
  Dimensions,
} from 'react-native';
import { Camera, CameraView } from 'expo-camera';
import { colors, typography, spacing, borderRadius } from '../../../config/theme';

const { width } = Dimensions.get('window');
const SCAN_FRAME_SIZE = width * 0.7;

interface ScannerScreenProps {
  navigation: {
    navigate: (screen: string, params?: object) => void;
  };
}

export default function ScannerScreen({ navigation }: ScannerScreenProps) {
  const [permission, requestPermission] = Camera.useCameraPermissions();
  const [scanned, setScanned] = useState(false);
  const [torchEnabled, setTorchEnabled] = useState(false);
  const [lastScanned, setLastScanned] = useState<string | null>(null);

  if (!permission) {
    return <View style={styles.container} />;
  }

  if (!permission.granted) {
    return (
      <View style={styles.permissionContainer}>
        <Text style={styles.permissionIcon}>📷</Text>
        <Text style={styles.permissionTitle}>Camera Permission Required</Text>
        <Text style={styles.permissionText}>
          We need your camera to scan barcodes and QR codes.
        </Text>
        <TouchableOpacity style={styles.permissionButton} onPress={requestPermission}>
          <Text style={styles.permissionButtonText}>Grant Permission</Text>
        </TouchableOpacity>
      </View>
    );
  }

  const handleBarCodeScanned = ({ type, data }: { type: string; data: string }) => {
    if (scanned) return;
    setScanned(true);
    setLastScanned(data);

    Alert.alert(
      '✅ Barcode Scanned!',
      `Type: ${type}\nValue: ${data}`,
      [
        {
          text: 'View Product',
          onPress: () => {
            navigation.navigate('ProductDetail', { barcode: data });
            setScanned(false);
          },
        },
        {
          text: 'Scan Again',
          onPress: () => setScanned(false),
          style: 'cancel',
        },
      ],
    );
  };

  return (
    <View style={styles.container}>
      <CameraView
        style={StyleSheet.absoluteFillObject}
        facing="back"
        enableTorch={torchEnabled}
        barcodeScannerSettings={{
          barcodeTypes: [
            'ean13', 'ean8', 'upc_a', 'upc_e',
            'code128', 'code39', 'itf14', 'qr',
            'datamatrix', 'pdf417', 'aztec',
          ],
        }}
        onBarcodeScanned={scanned ? undefined : handleBarCodeScanned}
      />

      {/* Overlay */}
      <View style={styles.overlay}>
        {/* Top */}
        <View style={styles.overlaySection} />

        {/* Middle Row */}
        <View style={styles.middleRow}>
          <View style={styles.overlaySection} />
          {/* Scan Frame */}
          <View style={styles.scanFrame}>
            <View style={[styles.corner, styles.topLeft]} />
            <View style={[styles.corner, styles.topRight]} />
            <View style={[styles.corner, styles.bottomLeft]} />
            <View style={[styles.corner, styles.bottomRight]} />
            {/* Scanning line animation placeholder */}
            <View style={styles.scanLine} />
          </View>
          <View style={styles.overlaySection} />
        </View>

        {/* Bottom */}
        <View style={styles.overlaySection}>
          <Text style={styles.instructionText}>
            {scanned ? '✅ Scanned!' : 'Point camera at a barcode or QR code'}
          </Text>
          {lastScanned && (
            <Text style={styles.lastScannedText} numberOfLines={1}>
              Last: {lastScanned}
            </Text>
          )}
        </View>
      </View>

      {/* Controls */}
      <View style={styles.controls}>
        {/* Torch Toggle */}
        <TouchableOpacity
          style={[styles.controlButton, torchEnabled && styles.controlButtonActive]}
          onPress={() => setTorchEnabled((v) => !v)}
        >
          <Text style={styles.controlIcon}>{torchEnabled ? '🔦' : '💡'}</Text>
        </TouchableOpacity>

        {/* Scan Again */}
        {scanned && (
          <TouchableOpacity
            style={styles.controlButton}
            onPress={() => setScanned(false)}
          >
            <Text style={styles.controlIcon}>🔄</Text>
          </TouchableOpacity>
        )}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: colors.black,
  },
  permissionContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    padding: spacing['2xl'],
    backgroundColor: colors.gray[50],
  },
  permissionIcon: {
    fontSize: 64,
    marginBottom: spacing.xl,
  },
  permissionTitle: {
    fontSize: typography.fontSizes.xl,
    fontWeight: typography.fontWeights.bold,
    color: colors.gray[900],
    marginBottom: spacing.base,
    textAlign: 'center',
  },
  permissionText: {
    fontSize: typography.fontSizes.base,
    color: colors.gray[600],
    textAlign: 'center',
    marginBottom: spacing['2xl'],
  },
  permissionButton: {
    backgroundColor: colors.primary[600],
    borderRadius: borderRadius.lg,
    paddingHorizontal: spacing['2xl'],
    paddingVertical: spacing.base,
  },
  permissionButtonText: {
    color: colors.white,
    fontWeight: typography.fontWeights.semibold,
    fontSize: typography.fontSizes.base,
  },
  overlay: {
    ...StyleSheet.absoluteFillObject,
    flexDirection: 'column',
  },
  overlaySection: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.6)',
    alignItems: 'center',
    justifyContent: 'flex-start',
    paddingTop: spacing.xl,
  },
  middleRow: {
    flexDirection: 'row',
    height: SCAN_FRAME_SIZE,
  },
  scanFrame: {
    width: SCAN_FRAME_SIZE,
    height: SCAN_FRAME_SIZE,
    backgroundColor: 'transparent',
    position: 'relative',
  },
  corner: {
    position: 'absolute',
    width: 30,
    height: 30,
    borderColor: colors.primary[400],
    borderWidth: 3,
  },
  topLeft: {
    top: 0,
    left: 0,
    borderRightWidth: 0,
    borderBottomWidth: 0,
  },
  topRight: {
    top: 0,
    right: 0,
    borderLeftWidth: 0,
    borderBottomWidth: 0,
  },
  bottomLeft: {
    bottom: 0,
    left: 0,
    borderRightWidth: 0,
    borderTopWidth: 0,
  },
  bottomRight: {
    bottom: 0,
    right: 0,
    borderLeftWidth: 0,
    borderTopWidth: 0,
  },
  scanLine: {
    position: 'absolute',
    left: 10,
    right: 10,
    top: '50%',
    height: 2,
    backgroundColor: colors.primary[400],
    opacity: 0.8,
  },
  instructionText: {
    color: colors.white,
    fontSize: typography.fontSizes.base,
    textAlign: 'center',
    marginTop: spacing.xl,
    paddingHorizontal: spacing.xl,
  },
  lastScannedText: {
    color: colors.gray[300],
    fontSize: typography.fontSizes.sm,
    textAlign: 'center',
    marginTop: spacing.sm,
    paddingHorizontal: spacing.xl,
  },
  controls: {
    position: 'absolute',
    bottom: 60,
    left: 0,
    right: 0,
    flexDirection: 'row',
    justifyContent: 'center',
    gap: spacing.xl,
  },
  controlButton: {
    width: 56,
    height: 56,
    borderRadius: borderRadius.full,
    backgroundColor: 'rgba(255,255,255,0.2)',
    justifyContent: 'center',
    alignItems: 'center',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.3)',
  },
  controlButtonActive: {
    backgroundColor: colors.primary[600],
  },
  controlIcon: {
    fontSize: 24,
  },
});
