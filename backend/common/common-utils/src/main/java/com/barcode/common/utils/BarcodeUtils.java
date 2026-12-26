package com.barcode.common.utils;

import lombok.experimental.UtilityClass;

import java.util.Random;

@UtilityClass
public class BarcodeUtils {

    /**
     * Validates an EAN-13 barcode by checking its check digit.
     */
    public static boolean isValidEAN13(String code) {
        if (code == null || !code.matches("\\d{13}")) return false;
        return calculateEAN13CheckDigit(code.substring(0, 12)) == Character.getNumericValue(code.charAt(12));
    }

    /**
     * Validates an EAN-8 barcode by checking its check digit.
     */
    public static boolean isValidEAN8(String code) {
        if (code == null || !code.matches("\\d{8}")) return false;
        int sum = 0;
        for (int i = 0; i < 7; i++) {
            int digit = Character.getNumericValue(code.charAt(i));
            sum += (i % 2 == 0) ? digit * 3 : digit;
        }
        int checkDigit = (10 - (sum % 10)) % 10;
        return checkDigit == Character.getNumericValue(code.charAt(7));
    }

    /**
     * Validates a UPC-A barcode (12 digits).
     */
    public static boolean isValidUPCA(String code) {
        if (code == null || !code.matches("\\d{12}")) return false;
        // UPC-A is EAN-13 with leading 0
        return isValidEAN13("0" + code);
    }

    /**
     * Calculates the EAN-13 check digit for the first 12 digits.
     */
    public static int calculateEAN13CheckDigit(String first12) {
        if (first12 == null || first12.length() != 12 || !first12.matches("\\d{12}")) {
            throw new IllegalArgumentException("Input must be exactly 12 digits");
        }
        int sum = 0;
        for (int i = 0; i < 12; i++) {
            int digit = Character.getNumericValue(first12.charAt(i));
            sum += (i % 2 == 0) ? digit : digit * 3;
        }
        return (10 - (sum % 10)) % 10;
    }

    /**
     * Formats a barcode value for display with its type label.
     */
    public static String formatBarcode(String type, String value) {
        if (type == null || value == null) return value;
        return String.format("[%s] %s", type.replace("_", "-"), value);
    }

    /**
     * Generates a random, valid EAN-13 barcode string.
     */
    public static String generateRandomEAN13() {
        Random random = new Random();
        StringBuilder digits = new StringBuilder();
        // Start with a valid country prefix (e.g., 200-299 for internal use)
        digits.append(2);
        for (int i = 0; i < 11; i++) {
            digits.append(random.nextInt(10));
        }
        int checkDigit = calculateEAN13CheckDigit(digits.toString());
        digits.append(checkDigit);
        return digits.toString();
    }

    /**
     * Returns true if the given string looks like a URL (for QR code validation).
     */
    public static boolean isUrl(String content) {
        return content != null && (content.startsWith("http://") || content.startsWith("https://"));
    }

    /**
     * Sanitizes barcode value: trims whitespace, uppercases if appropriate.
     */
    public static String sanitize(String value) {
        return value == null ? null : value.trim();
    }
}
