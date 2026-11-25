package com.barcode.common.constants;

public final class AppConstants {

    private AppConstants() {
        // Utility class — no instantiation
    }

    // JWT / Auth
    public static final String TOKEN_PREFIX        = "Bearer ";
    public static final String HEADER_STRING       = "Authorization";
    public static final String SIGN_UP_URL         = "/api/v1/auth/register";
    public static final String LOGIN_URL           = "/api/v1/auth/login";
    public static final String REFRESH_TOKEN_URL   = "/api/v1/auth/refresh";

    // Pagination defaults
    public static final int    DEFAULT_PAGE_NUMBER = 0;
    public static final int    DEFAULT_PAGE_SIZE   = 20;
    public static final int    MAX_PAGE_SIZE       = 100;
    public static final String DEFAULT_SORT_BY     = "createdAt";
    public static final String DEFAULT_SORT_DIR    = "desc";

    // Barcode types
    public static final String BARCODE_TYPE_EAN13  = "EAN-13";
    public static final String BARCODE_TYPE_EAN8   = "EAN-8";
    public static final String BARCODE_TYPE_UPCA   = "UPC-A";
    public static final String BARCODE_TYPE_QR     = "QR";
    public static final String BARCODE_TYPE_CODE128 = "CODE-128";

    // API base paths
    public static final String API_BASE_PATH       = "/api/v1";
    public static final String BARCODE_API_PATH    = API_BASE_PATH + "/barcodes";
    public static final String PRODUCT_API_PATH    = API_BASE_PATH + "/products";
    public static final String USER_API_PATH       = API_BASE_PATH + "/users";

    // Public endpoints (no auth required)
    public static final String[] PUBLIC_URLS = {
        SIGN_UP_URL,
        LOGIN_URL,
        REFRESH_TOKEN_URL,
        "/api/v1/barcodes/lookup",
        "/swagger-ui/**",
        "/v3/api-docs/**",
        "/actuator/health"
    };

    // Role names
    public static final String ROLE_USER  = "ROLE_USER";
    public static final String ROLE_ADMIN = "ROLE_ADMIN";

    // Date / time formats
    public static final String DATE_FORMAT      = "yyyy-MM-dd";
    public static final String DATETIME_FORMAT  = "yyyy-MM-dd'T'HH:mm:ss";
}
