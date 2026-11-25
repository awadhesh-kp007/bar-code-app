# Bar Code App - Architecture Documentation

## Overview

`bar-code-app` is an enterprise-grade barcode and QR code management platform built using a microservices architecture. It enables users to scan, generate, manage, and track barcodes and QR codes with full product and inventory management.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         CLIENT LAYER                                 │
│   React Native 0.88 (Expo SDK 58) - iOS & Android                  │
│   Admin Dashboard - React 19.3                                       │
└──────────────────────────┬──────────────────────────────────────────┘
                           │ HTTPS
┌──────────────────────────▼──────────────────────────────────────────┐
│                      API GATEWAY (:8080)                             │
│        Rate Limiting · Auth Routing · Load Balancing                 │
└──┬────────┬────────┬────────┬────────┬────────┬────────┬────────────┘
   │        │        │        │        │        │        │
   ▼        ▼        ▼        ▼        ▼        ▼        ▼
 Auth    Product  Barcode  Inventory  Scan   Notif.  Analytics
 :8081   :8082    :8083    :8084    History  :8086   :8087
                                    :8085
   │        │        │        │        │        │        │
   └────────┴────────┴────────┴────────┴────────┴────────┘
                           │
        ┌──────────────────┼──────────────────┐
        ▼                  ▼                   ▼
   PostgreSQL 17         Redis 8           Kafka 4.1.1
   (Per-service DB)   (Caching/Sessions)  (Events/Async)
```

## Microservices

| Service            | Port | Responsibility                                  |
|--------------------|------|-------------------------------------------------|
| auth-service       | 8081 | JWT auth, OAuth2, user management               |
| product-service    | 8082 | Product CRUD, search, categories                |
| barcode-service    | 8083 | Barcode/QR generation & scan processing         |
| inventory-service  | 8084 | Stock tracking, movements, low-stock alerts     |
| scan-history-service | 8085 | Scan log storage and retrieval               |
| notification-service | 8086 | Push notifications, stock alerts             |
| analytics-service  | 8087 | Scan stats, inventory reports, dashboard        |
| admin-service      | 8088 | Admin CRUD over all entities, system monitoring |

## Technology Stack

### Mobile
- **Framework**: React Native 0.88 + Expo SDK 58
- **Language**: TypeScript / JavaScript
- **State**: Redux Toolkit
- **Navigation**: React Navigation v7
- **Barcode**: expo-camera + expo-barcode-scanner (on-device processing)
- **HTTP**: Axios with interceptors

### Backend
- **Language**: Java 21 (virtual threads, records, sealed classes)
- **Framework**: Spring Boot 4.2.0
- **Security**: Spring Security 6 + JWT + OAuth2
- **ORM**: Spring Data JPA + Hibernate 6
- **API Docs**: SpringDoc OpenAPI 3

### Data
- **Primary DB**: PostgreSQL 17 (per-service isolated databases)
- **Cache**: Redis 8 (sessions, rate limiting, barcode cache)
- **Messaging**: Apache Kafka 4.1.1 KRaft mode (events, notifications)
- **Search**: Elasticsearch (Phase 2 - advanced product search)

### DevOps
- **Containers**: Docker + Docker Compose v2
- **Orchestration**: Kubernetes (EKS for production)
- **CI/CD**: Jenkins + GitHub Actions
- **Cloud**: AWS (ECS/EKS, RDS, S3, ECR)
- **Monitoring**: Prometheus + Grafana + ELK Stack

## Key Architecture Decisions

### 1. On-Device Barcode Recognition
Barcode scanning is processed **on the mobile device** using native camera APIs. Only the decoded barcode value is sent to the backend for product resolution. This:
- Eliminates camera streaming overhead
- Works offline for scanning
- Reduces server load significantly

### 2. Database Per Service
Each microservice owns its own PostgreSQL database schema, ensuring loose coupling and independent scalability.

### 3. Modular Monolith → Microservices
Phase 1 starts as a modular monolith sharing a Maven multi-module build. Services communicate via REST internally and are designed to be independently deployable from day one.

### 4. Event-Driven Notifications
Stock alerts and scan events are published to Kafka topics, consumed by notification-service for async push notification delivery.

## Common Modules

```
backend/common/
├── common-core        # Base entities, API response wrappers, constants
├── common-security    # JWT provider, auth filter, security utilities
├── common-events      # Kafka event models and producers
├── common-exception   # Global exception handlers, custom exceptions
└── common-utils       # Barcode utilities, date helpers, validators
```

## Development Phases

| Phase | Focus                                      | Status  |
|-------|--------------------------------------------|---------|
| 1     | Architecture, project setup, infrastructure | ✅ Done |
| 2     | Mobile app UI + Auth screens               | 🔜 Next |
| 3     | Barcode scanner + product resolution       | Planned |
| 4     | Inventory management                       | Planned |
| 5     | Analytics + Admin dashboard                | Planned |
| 6     | Production deployment (AWS/K8s)            | Planned |
