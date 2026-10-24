# UVA Driving Course API Documentation

> **Base URL:** `https://api-prod.uvadrivingcourse.com`  
> **Swagger URL:** `https://api-prod.uvadrivingcourse.com/swagger/index.html`  
> **OpenAPI JSON Spec:** `https://api-prod.uvadrivingcourse.com/swagger/v1/swagger.json`  
> **Authentication:** `Bearer <JWT_TOKEN>` (`Authorization: Bearer <token>`)

---

## 1. Quick API Summary Table

| # | Endpoint | Method | Auth Required | Request Content-Type | Response Structure |
| :- | :--- | :---: | :---: | :--- | :--- |
| **1** | `/api/auth/login` | `POST` | No | `application/json` | `LoginResponse` Object |
| **2** | `/api/pricing` | `GET` | No | None | `PricingModel` Object |
| **3** | `/api/pricing/{id}` | `PUT` | Yes | `application/json` | `200 OK` |
| **4** | `/api/gallery` | `GET` | No | None | `List<GalleryItem>` (Active only) |
| **5** | `/api/gallery/admin` | `GET` | Yes | None | `List<GalleryItem>` (All) |
| **6** | `/api/gallery` | `POST` | Yes | `multipart/form-data` | `200 OK` |
| **7** | `/api/gallery/{id}` | `PUT` | Yes | `application/json` | `200 OK` |
| **8** | `/api/gallery/{id}` | `DELETE`| Yes | None | `200 OK` |
| **9** | `/api/students` | `GET` | No | None | `List<StudentItem>` (Active only) |
| **10**| `/api/students/admin` | `GET` | Yes | None | `List<StudentItem>` (All) |
| **11**| `/api/students` | `POST` | Yes | `multipart/form-data` | `200 OK` |
| **12**| `/api/students/{id}` | `PUT` | Yes | `multipart/form-data` | `200 OK` |
| **13**| `/api/students/{id}` | `DELETE`| Yes | None | `200 OK` |

---

## 2. API Endpoints & Data Contracts

### 2.1 Authentication Module

#### `POST /api/auth/login`
Authenticates an administrator and returns a JWT token.

- **Method:** `POST`
- **Authentication:** Public
- **Headers:** `Content-Type: application/json`
- **Request Body:**
```json
{
  "userName": "admin",
  "password": "your_password"
}
```
- **Response `200 OK`:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "userId": 1,
  "userName": "admin",
  "fullName": "Admin User"
}
```
- **Error Response `401 Unauthorized`:**
```json
{
  "message": "Invalid username or password."
}
```

---

### 2.2 Pricing Module

#### `GET /api/pricing`
Fetches current course pricing details for public display.

- **Method:** `GET`
- **Authentication:** Public
- **Parameters:** None
- **Request Body:** None
- **Response `200 OK` (Live Data Example):**
```json
{
  "pricingId": 2,
  "courseName": "Driving Lesson",
  "pricePerHour": 50.0,
  "currencySymbol": "$",
  "isActive": true,
  "updatedAt": "2026-09-24T02:31:41.6809971"
}
```

---

#### `PUT /api/pricing/{id}`
Updates existing pricing information.

- **Method:** `PUT`
- **Authentication:** Required (`Bearer <token>`)
- **Headers:** `Content-Type: application/json`, `Authorization: Bearer <token>`
- **Path Parameter:**
  - `id` (`int`, required): Pricing ID (e.g., `2`)
- **Request Body:**
```json
{
  "pricePerHour": 50.0,
  "courseName": "Driving Lesson",
  "currencySymbol": "$"
}
```
- **Response `200 OK`:** Empty body / status `200`

---

### 2.3 Gallery Module

#### `GET /api/gallery` & `GET /api/gallery/admin`
Fetches gallery images. `/api/gallery` returns active images only; `/api/gallery/admin` returns all images.

- **Method:** `GET`
- **Authentication:**
  - `/api/gallery`: Public
  - `/api/gallery/admin`: Required (`Bearer <token>`)
- **Parameters:** None
- **Request Body:** None
- **Response `200 OK` (List of Objects - Live Data Example):**
```json
[
  {
    "galleryId": 1,
    "title": "Student",
    "description": "Testing",
    "imageFileName": "e2d3efb9b11e4d5ba721d6859bde4e1f.jpeg",
    "imageUrl": "/uploads/gallery/e2d3efb9b11e4d5ba721d6859bde4e1f.jpeg",
    "displayOrder": 0,
    "isActive": true,
    "createdAt": "2026-09-22T04:27:33.2424799"
  }
]
```

---

#### `POST /api/gallery`
Uploads a new gallery image.

- **Method:** `POST`
- **Authentication:** Required (`Bearer <token>`)
- **Headers:** `Content-Type: multipart/form-data`, `Authorization: Bearer <token>`
- **Request Body (`multipart/form-data`):**
  > **Note on casing:** ASP.NET expects PascalCase keys in Multipart requests.

| Field Name | Type | Form-Data Type | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `String` | Text | Title of the image |
| `Description` | `String` | Text | Description |
| `DisplayOrder`| `int` | Text | Sort order index (e.g., `0`) |
| `Image` | `File` | Binary | File attachment |

- **Response `200 OK`:** Empty body / status `200`

---

#### `PUT /api/gallery/{id}`
Updates gallery metadata (non-image fields).

- **Method:** `PUT`
- **Authentication:** Required (`Bearer <token>`)
- **Headers:** `Content-Type: application/json`, `Authorization: Bearer <token>`
- **Path Parameter:**
  - `id` (`int`, required): Gallery ID (e.g., `1`)
- **Request Body:**
```json
{
  "title": "Student",
  "description": "Testing",
  "isActive": true,
  "displayOrder": 0
}
```
- **Response `200 OK`:** Empty body / status `200`

---

#### `DELETE /api/gallery/{id}`
Deletes a gallery entry.

- **Method:** `DELETE`
- **Authentication:** Required (`Bearer <token>`)
- **Path Parameter:**
  - `id` (`int`, required): Gallery ID to remove
- **Response `200 OK`:** Empty body / status `200`

---

### 2.4 Students Module

#### `GET /api/students` & `GET /api/students/admin`
Fetches student reviews/photos. `/api/students` returns active items only; `/api/students/admin` returns all.

- **Method:** `GET`
- **Authentication:**
  - `/api/students`: Public
  - `/api/students/admin`: Required (`Bearer <token>`)
- **Parameters:** None
- **Request Body:** None
- **Response `200 OK` (List of Objects - Live Data Example):**
```json
[
  {
    "studentId": 2,
    "studentName": "Nilesh Patel",
    "description": "testing",
    "photoFileName": "1e8819f4a68f4e7b89c16926b5a57aed.jpg",
    "photoUrl": "/uploads/students/1e8819f4a68f4e7b89c16926b5a57aed.jpg",
    "isActive": true,
    "displayOrder": 1,
    "createdAt": "2026-09-22T04:24:12.9995006",
    "updatedAt": null
  },
  {
    "studentId": 3,
    "studentName": "Patel Nia",
    "description": "Hello",
    "photoFileName": "0f060a661dc24778820ac1dc3260e5a8.jpg",
    "photoUrl": "/uploads/students/0f060a661dc24778820ac1dc3260e5a8.jpg",
    "isActive": true,
    "displayOrder": 2,
    "createdAt": "2026-09-22T04:24:49.3237772",
    "updatedAt": null
  }
]
```

---

#### `POST /api/students`
Creates a new student profile with photo.

- **Method:** `POST`
- **Authentication:** Required (`Bearer <token>`)
- **Headers:** `Content-Type: multipart/form-data`, `Authorization: Bearer <token>`
- **Request Body (`multipart/form-data`):**

| Field Name | Type | Form-Data Type | Description |
| :--- | :--- | :--- | :--- |
| `StudentName` | `String` | Text | Full student name |
| `Description` | `String` | Text | Review/details |
| `DisplayOrder`| `int` | Text | Sequence index |
| `Photo` | `File` | Binary | Student photo file |

- **Response `200 OK`:** Empty body / status `200`

---

#### `PUT /api/students/{id}`
Updates a student profile and optionally updates their photo.

- **Method:** `PUT`
- **Authentication:** Required (`Bearer <token>`)
- **Headers:** `Content-Type: multipart/form-data`, `Authorization: Bearer <token>`
- **Path Parameter:**
  - `id` (`int`, required): Student ID (e.g., `2`)
- **Request Body (`multipart/form-data`):**

| Field Name | Type | Form-Data Type | Required | Description |
| :--- | :--- | :--- | :---: | :--- |
| `StudentName` | `String` | Text | Yes | Student name |
| `Description` | `String` | Text | No | Review text |
| `IsActive` | `bool` | Text | Yes | `"true"` or `"false"` |
| `DisplayOrder`| `int` | Text | Yes | Sort order index |
| `Photo` | `File` | Binary | No | New photo file (optional) |

- **Response `200 OK`:** Empty body / status `200`

---

#### `DELETE /api/students/{id}`
Deletes a student record.

- **Method:** `DELETE`
- **Authentication:** Required (`Bearer <token>`)
- **Path Parameter:**
  - `id` (`int`, required): Student ID to remove
- **Response `200 OK`:** Empty body / status `200`

---

## 3. Flutter Freezed Models Reference

Copy and paste these models into your Flutter project:

### `auth_models.dart`
```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_models.freezed.dart';
part 'auth_models.g.dart';

@freezed
class LoginRequest with _$LoginRequest {
  const factory LoginRequest({
    required String userName,
    required String password,
  }) = _LoginRequest;

  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);
}

@freezed
class LoginResponse with _$LoginResponse {
  const factory LoginResponse({
    String? token,
    int? userId,
    String? userName,
    String? fullName,
  }) = _LoginResponse;

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
}
```

### `pricing_models.dart`
```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'pricing_models.freezed.dart';
part 'pricing_models.g.dart';

@freezed
class PricingModel with _$PricingModel {
  const factory PricingModel({
    required int pricingId,
    required String courseName,
    required double pricePerHour,
    required String currencySymbol,
    required bool isActive,
    String? updatedAt,
  }) = _PricingModel;

  factory PricingModel.fromJson(Map<String, dynamic> json) =>
      _$PricingModelFromJson(json);
}

@freezed
class PricingUpdateRequest with _$PricingUpdateRequest {
  const factory PricingUpdateRequest({
    required double pricePerHour,
    String? courseName,
    String? currencySymbol,
  }) = _PricingUpdateRequest;

  factory PricingUpdateRequest.fromJson(Map<String, dynamic> json) =>
      _$PricingUpdateRequestFromJson(json);
}
```

### `gallery_models.dart`
```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'gallery_models.freezed.dart';
part 'gallery_models.g.dart';

@freezed
class GalleryItem with _$GalleryItem {
  const factory GalleryItem({
    required int galleryId,
    String? title,
    String? description,
    String? imageFileName,
    required String imageUrl,
    required int displayOrder,
    required bool isActive,
    required String createdAt,
  }) = _GalleryItem;

  factory GalleryItem.fromJson(Map<String, dynamic> json) =>
      _$GalleryItemFromJson(json);
}

@freezed
class GalleryUpdateRequest with _$GalleryUpdateRequest {
  const factory GalleryUpdateRequest({
    String? title,
    String? description,
    required bool isActive,
    required int displayOrder,
  }) = _GalleryUpdateRequest;

  factory GalleryUpdateRequest.fromJson(Map<String, dynamic> json) =>
      _$GalleryUpdateRequestFromJson(json);
}
```

### `student_models.dart`
```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'student_models.freezed.dart';
part 'student_models.g.dart';

@freezed
class StudentItem with _$StudentItem {
  const factory StudentItem({
    required int studentId,
    required String studentName,
    String? description,
    String? photoFileName,
    required String photoUrl,
    required bool isActive,
    required int displayOrder,
    required String createdAt,
    String? updatedAt,
  }) = _StudentItem;

  factory StudentItem.fromJson(Map<String, dynamic> json) =>
      _$StudentItemFromJson(json);
}
```

### `api_error_response.dart`
```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_error_response.freezed.dart';
part 'api_error_response.g.dart';

@freezed
class ApiErrorResponse with _$ApiErrorResponse {
  const factory ApiErrorResponse({
    String? message,
  }) = _ApiErrorResponse;

  factory ApiErrorResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorResponseFromJson(json);
}
```
