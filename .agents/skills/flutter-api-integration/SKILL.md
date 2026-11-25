---
name: flutter-api-integration
description: Guidelines for Flutter API integration using Dio and Repositories. Use when implementing HTTP clients, interceptors, error parsers, multipart uploads, and Swagger synchronization.
---

# Flutter API Integration Standard (Dio + Repository)

## 1. Client Configuration
- **Base Client**: Maintain a centralized `ApiClient` configured with timeouts (connect, receive), default headers (`Accept: application/json`), and interceptor chains.
- **Security Interception**: Restrict request and response payload logging to `kDebugMode` to prevent leaking authentication bearer tokens in production logcat.
- **401 Token Expiration**: Catch HTTP 401 in interceptors to automatically clear expired credentials and notify auth state providers.

## 2. Endpoint Parity
- **Exact Path & Casing**: Verify client URL routes against backend Swagger schemas with exact casing (e.g. `/api/Pricing`, `/api/Students`).
- **HTTP Verbs**: Adhere strictly to backend supported verbs (e.g. `POST` endpoints for updates/deletes if RESTful `PUT`/`DELETE` are not exposed).
- **Multipart Uploads**: Use `FormData` with `MultipartFile.fromFile` only when the endpoint accepts `multipart/form-data`.
