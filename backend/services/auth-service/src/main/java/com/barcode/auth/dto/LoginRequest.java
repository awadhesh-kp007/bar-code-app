package com.barcode.auth.dto;

public record LoginRequest(
        String email,
        String password
) {}
