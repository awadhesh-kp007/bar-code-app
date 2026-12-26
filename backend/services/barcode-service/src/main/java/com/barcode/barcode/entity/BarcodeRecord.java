package com.barcode.barcode.entity;

import com.barcode.common.entity.BaseEntity;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "barcode_records", indexes = {
        @Index(name = "idx_barcode_records_user_id", columnList = "user_id"),
        @Index(name = "idx_barcode_records_value", columnList = "value"),
        @Index(name = "idx_barcode_records_scanned_at", columnList = "scanned_at")
})
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BarcodeRecord extends BaseEntity {

    @Column(name = "user_id", nullable = false)
    private UUID userId;

    @Enumerated(EnumType.STRING)
    @Column(name = "barcode_type", nullable = false)
    private BarcodeType barcodeType;

    @Column(name = "value", nullable = false, length = 500)
    private String value;

    @Column(name = "raw_data", length = 2000)
    private String rawData;

    @Column(name = "image_url", length = 1000)
    private String imageUrl;

    @Column(name = "product_id")
    private UUID productId;

    @Column(name = "scanned_at")
    private LocalDateTime scannedAt;

    @Column(name = "device_info", length = 500)
    private String deviceInfo;

    @Column(name = "latitude")
    private Double latitude;

    @Column(name = "longitude")
    private Double longitude;

    @Enumerated(EnumType.STRING)
    @Column(name = "scan_result")
    private ScanResult scanResult;
}
