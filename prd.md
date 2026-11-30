# PRD — TEENIGHT Mobile Application

## 1. Project Overview

**Project Name:** TEENIGHT  
**Platform:** Mobile Application  
**Framework:** Flutter  
**Backend:** Node.js, Express.js, TypeScript  
**Database:** PostgreSQL  
**Authentication:** JWT  
**Image Storage:** Cloudinary  
**Payment Gateway:** Midtrans Sandbox

TEENIGHT adalah aplikasi e-commerce yang berfokus pada penjualan pakaian lokal.

Aplikasi memiliki tiga jenis pengguna:
- Customer
- Admin
- Cashier

Aplikasi harus menggunakan satu codebase Flutter dengan tampilan, navigasi, dan hak akses berbeda berdasarkan role pengguna.

## 2. Main Objectives

1. Membuat aplikasi mobile e-commerce yang terhubung dengan backend TEENIGHT.
2. Mengimplementasikan authentication menggunakan JWT.
3. Menampilkan produk dari database backend, bukan dummy data.
4. Mendukung Ready Stock dan Pre-Order.
5. Mengimplementasikan transaksi pembelian.
6. Mengintegrasikan pembayaran Midtrans Sandbox.
7. Membuat dashboard khusus Admin dan Cashier.
8. Mengimplementasikan role-based access control pada sisi aplikasi.

## 3. Technical Requirements

Gunakan:
- Flutter dan Dart.
- HTTP client untuk komunikasi REST API.
- SharedPreferences untuk penyimpanan token.
- Material 3.
- JSON serialization atau parsing model yang konsisten.

Jangan mengganti backend, database, atau teknologi yang sudah digunakan.

Base API:
`http://10.0.2.2:3000/api/v1` untuk Android Emulator.

Gunakan konfigurasi terpisah agar base URL mudah diganti untuk perangkat fisik atau deployment.

PENTING:
Sebelum mengimplementasikan setiap fitur, periksa source code backend TEENIGHT untuk memastikan endpoint, request body, response JSON, middleware, dan role authorization benar-benar sesuai.

Jangan mengarang endpoint atau struktur response.

## 4. Folder Structure

Gunakan struktur sederhana tanpa folder `screens`.

```text
lib/
├── main.dart
├── config/
│   └── api_config.dart
├── models/
│   ├── user_model.dart
│   ├── product_model.dart
│   ├── product_variant_model.dart
│   ├── collection_model.dart
│   └── order_model.dart
├── services/
│   ├── api_service.dart
│   ├── auth_service.dart
│   ├── product_service.dart
│   ├── cart_service.dart
│   ├── order_service.dart
│   └── payment_service.dart
├── auth/
│   ├── auth_wrapper.dart
│   ├── login_screen.dart
│   └── register_screen.dart
├── customer/
│   ├── home.dart
│   ├── product_catalog.dart
│   ├── detail_product.dart
│   ├── cart.dart
│   ├── checkout.dart
│   ├── payment.dart
│   ├── orders.dart
│   └── profile.dart
├── admin/
│   ├── dashboard.dart
│   ├── manage_products.dart
│   └── manage_accounts.dart
└── cashier/
    ├── dashboard.dart
    ├── manage_orders.dart
    └── order_detail.dart
```

Jangan membuat folder tambahan tanpa alasan teknis yang jelas.

## 5. Design System

Design concept: Modern Minimalist Fashion Commerce.

Color palette:
- Background: #0A0A0A
- Card: #141414
- Primary Text: #FFFFFF
- Secondary Text: #A0A0A0
- Border: #292929
- Accent: White / Light Gray

Design requirements:
- Dark mode as the primary theme.
- Minimalist and clean layout.
- Modern typography.
- Product images must be visually prominent.
- Consistent spacing and padding.
- Rounded cards and buttons, without excessive decoration.
- Clear loading, empty, and error states.
- Responsive layouts for different mobile screen sizes.

All visible application text must use English.

Examples:
- Welcome back!
- Create Account
- Already have an account? Login
- Discover Your Style
- Search products...
- Add to Cart
- Proceed to Checkout
- Order History
- My Profile

Do not mix Indonesian and English in application UI.

## 6. Authentication Flow

### Login
Fields:
- Email
- Password

Requirements:
- Validate empty fields.
- Send login request to backend.
- Save JWT token securely within the available app storage approach.
- Save user information.
- Redirect based on role.

### Register
Fields:
- Full Name
- Email
- Password

Requirements:
- Validate user input.
- Submit registration to backend.
- Display registration feedback.
- Redirect to Login after successful registration.

### Role Routing

After successful login:

- customer → Customer Home
- admin → Admin Dashboard
- cashier → Cashier Dashboard

Users must not access screens outside their authorized role.

Logout must clear authentication data and return to Login.

## 7. Customer Features

### A. Home
- Display featured products.
- Display product collections.
- Search products.
- Display Ready Stock and Pre-Order categories.
- Navigate to product detail.
- Provide access to cart and profile.

### B. Product Catalog
- Retrieve products from backend.
- Display product image, name, and price.
- Filter by order type.
- Search products.
- Show loading, error, and empty states.

### C. Product Detail
- Display product image.
- Display product name and description.
- Display price.
- Display order type.
- Display available sizes.
- Display stock for each variant.
- Allow selecting a size.

### D. Cart
- Add products to cart.
- Update quantity.
- Remove products.
- Select product variants.
- Calculate subtotal and total.

Cart must not accept quantities exceeding available stock for Ready Stock products.

### E. Checkout
- Display selected items.
- Display shipping address.
- Calculate total price.
- Submit order to backend.
- Handle failed order creation.

### F. Payment
- Integrate Midtrans Sandbox.
- Display payment status.
- Allow customer to continue payment when supported.
- Refresh payment status from backend.

### G. Orders
- Display customer order history.
- Display order details.
- Display order status and payment status.
- Show tracking information when available.

### H. Profile
- Display customer information.
- Provide logout.
- Allow profile updates only if supported by backend.

## 8. Admin Features

### A. Dashboard
Display:
- Total Orders
- Pending Orders
- Paid Orders
- Shipped Orders
- Completed Orders
- Total Sales

Use actual dashboard API data.

### B. Product Management
- Display product list.
- Create product.
- Edit product.
- Delete product.
- Upload product image.
- Manage Ready Stock and Pre-Order products.

### C. Account Management
- Display registered accounts.
- Display account roles.
- Manage roles only if the backend endpoint supports it.

## 9. Cashier Features

### A. Dashboard
Display relevant order statistics using backend data.

### B. Order Management
- Display orders.
- View order details.
- Update order status according to backend authorization.
- Display payment status.
- Display shipping information.

Do not allow Cashier to perform unauthorized Admin operations.

## 10. Backend Integration Rules

The Flutter application must consume the existing TEENIGHT backend.

Known API groups include:

Authentication:
- POST /auth/login
- POST /auth/register

Products:
- GET /products
- Product CRUD endpoints must be verified from backend source.

Orders:
- POST /orders
- GET /orders/my-orders
- Admin/Cashier order endpoints must be verified.

Dashboard:
- GET /dashboard
- GET /dashboard/recent-orders
- GET /dashboard/product-summary

Payments:
- Payment endpoints under /payments must be verified from backend source.

Important:
- Use Bearer JWT for protected endpoints.
- Centralize HTTP requests.
- Handle HTTP status codes correctly.
- Parse JSON responses through models.
- Do not hardcode product data.
- Do not expose API secrets in Flutter.
- Do not assume every endpoint is accessible to every role.

If an endpoint or response format is unknown, inspect the backend first and document the finding before implementation.

## 11. Git Development Workflow

Use the following feature branches:

1. feature/mobile-auth
2. feature/mobile-customer
3. feature/mobile-orders
4. feature/mobile-admin
5. feature/mobile-cashier

Development rules:
- Develop features on their respective branches.
- Keep Develop as the integration branch.
- Keep main as the stable branch.
- Commit completed features with clear commit messages.
- Test before merging.
- Do not create unnecessary branches.
- Do not overwrite existing work.
- Check git status before modifying files.

## 12. Implementation Phases

### Phase 1 — Project Setup
- Inspect Flutter project.
- Inspect pubspec.yaml.
- Check installed dependencies.
- Prepare folder structure.
- Configure API base URL.
- Configure theme.

### Phase 2 — Authentication
- API service.
- User model.
- Auth service.
- Login.
- Register.
- JWT persistence.
- Auth wrapper.
- Role-based routing.

### Phase 3 — Customer Application
- Customer home.
- Product catalog.
- Product detail.
- Product variants.
- Cart.

### Phase 4 — Transaction
- Checkout.
- Order creation.
- Midtrans Sandbox payment.
- Payment status.
- Order history.
- Order detail.

### Phase 5 — Admin
- Dashboard.
- Product management.
- Account management.

### Phase 6 — Cashier
- Dashboard.
- Order list.
- Order detail.
- Order status management.

### Phase 7 — Testing
- Authentication testing.
- Role authorization testing.
- Product API testing.
- Cart testing.
- Order testing.
- Payment testing.
- Admin testing.
- Cashier testing.
- Android emulator testing.

## 13. Coding Agent Instructions

You are acting as a Flutter developer working on the existing TEENIGHT project.

Before writing code:

1. Inspect the current project structure.
2. Inspect pubspec.yaml.
3. Inspect the current Git branch and working tree.
4. Inspect backend source code or API documentation.
5. Identify existing files that can be reused.
6. Do not overwrite working code without a reason.

Implementation rules:

- Work phase by phase.
- Do not generate the entire application in one step.
- Keep code simple and beginner-friendly.
- Avoid unnecessary abstractions.
- Avoid duplicated API logic.
- Use reusable widgets only when they provide clear value.
- Keep UI, models, and services separated.
- Follow the agreed folder structure.
- All visible UI text must be in English.
- Use real backend data, not mock data.
- Never invent API response fields.
- Never silently skip errors.
- Implement loading, empty, and error states.

After each phase:

1. List files created or modified.
2. Explain what has been implemented.
3. Run Flutter analysis.
4. Run relevant tests.
5. Fix errors before proceeding.
6. Report the next phase.

Do not move to the next phase until the current phase is working.

## 14. Definition of Done

The application is considered complete when:

- Login and registration work with the backend.
- JWT authentication works.
- Role-based navigation works.
- Customer can browse real products.
- Customer can select product variants.
- Customer can manage cart items.
- Customer can create orders.
- Midtrans Sandbox payment flow works.
- Customer can view order history.
- Admin can manage products and view dashboard.
- Cashier can manage authorized orders.
- API errors are handled properly.
- Application runs successfully on Android emulator.
- No major Flutter analysis errors remain.

**Final priority: Build a functional application that integrates correctly with the existing backend. Visual quality is important, but do not sacrifice functionality or backend compatibility for UI appearance.**