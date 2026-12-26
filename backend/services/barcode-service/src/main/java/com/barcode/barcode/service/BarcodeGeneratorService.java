package com.barcode.barcode.service;

import com.barcode.barcode.entity.BarcodeType;
import com.google.zxing.*;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.util.Base64;
import java.util.EnumMap;
import java.util.Map;

@Service
@Slf4j
public class BarcodeGeneratorService {

    private static final Map<EncodeHintType, Object> HINTS = new EnumMap<>(EncodeHintType.class);

    static {
        HINTS.put(EncodeHintType.CHARACTER_SET, "UTF-8");
        HINTS.put(EncodeHintType.MARGIN, 2);
    }

    public byte[] generateBarcode(BarcodeType type, String content, int width, int height) {
        try {
            BarcodeFormat format = toBarcodeFormat(type);
            MultiFormatWriter writer = new MultiFormatWriter();
            BitMatrix bitMatrix = writer.encode(content, format, width, height, HINTS);

            ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
            MatrixToImageWriter.writeToStream(bitMatrix, "PNG", outputStream);
            return outputStream.toByteArray();
        } catch (Exception e) {
            log.error("Error generating barcode for type {} content {}: {}", type, content, e.getMessage());
            throw new RuntimeException("Failed to generate barcode: " + e.getMessage(), e);
        }
    }

    public byte[] generateQRCode(String content, int size) {
        return generateBarcode(BarcodeType.QR_CODE, content, size, size);
    }

    public String encodeToBase64(byte[] imageBytes) {
        return Base64.getEncoder().encodeToString(imageBytes);
    }

    public String generateBarcodeBase64(BarcodeType type, String content, int width, int height) {
        byte[] imageBytes = generateBarcode(type, content, width, height);
        return "data:image/png;base64," + encodeToBase64(imageBytes);
    }

    private BarcodeFormat toBarcodeFormat(BarcodeType type) {
        return switch (type) {
            case EAN_13 -> BarcodeFormat.EAN_13;
            case EAN_8 -> BarcodeFormat.EAN_8;
            case UPC_A -> BarcodeFormat.UPC_A;
            case UPC_E -> BarcodeFormat.UPC_E;
            case CODE_128 -> BarcodeFormat.CODE_128;
            case CODE_39 -> BarcodeFormat.CODE_39;
            case ITF -> BarcodeFormat.ITF;
            case QR_CODE -> BarcodeFormat.QR_CODE;
            case DATA_MATRIX -> BarcodeFormat.DATA_MATRIX;
            case PDF_417 -> BarcodeFormat.PDF_417;
            case AZTEC -> BarcodeFormat.AZTEC;
            case CODABAR -> BarcodeFormat.CODABAR;
        };
    }
}
