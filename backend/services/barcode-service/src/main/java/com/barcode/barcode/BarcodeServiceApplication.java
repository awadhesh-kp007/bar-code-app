package com.barcode.barcode;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.ComponentScan;

@SpringBootApplication
@ComponentScan(basePackages = {"com.barcode.barcode", "com.barcode.common"})
public class BarcodeServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(BarcodeServiceApplication.class, args);
    }
}
