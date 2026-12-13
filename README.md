# Timi – AI Money Assistant

**Timi** là ứng dụng quản lý tài chính cá nhân tích hợp AI. Người dùng có thể ghi chép thu chi bằng tay, **bằng giọng nói** hoặc **chụp hóa đơn**; AI sẽ tự phân tích, gợi ý danh mục, cảnh báo ngân sách và trò chuyện như một trợ lý tài chính.

Dự án gồm hai phần:

| Thành phần | Công nghệ | Thư mục |
|---|---|---|
| Ứng dụng di động | Flutter (Android / iOS) | [`mobile_app/ai_money_assistant_app`](mobile_app/ai_money_assistant_app) |
| Backend REST API | Node.js · Express 5 · MySQL (Knex) | [`backend/ai-money-assistant-backend`](backend/ai-money-assistant-backend) |

---

## Tính năng chính

- **Xác thực**: đăng ký / đăng nhập bằng email & mật khẩu (JWT) hoặc **Google Sign-In**.
- **Giao dịch thu – chi**: thêm, sửa, xóa, lọc theo thời gian / loại / danh mục.
- **Danh mục**: danh mục mặc định + tự tạo danh mục với icon và màu tùy chọn.
- **Ngân sách**: đặt hạn mức theo danh mục, theo dõi tiến độ, cảnh báo khi sắp vượt / đã vượt.
- **Nhập bằng giọng nói**: nói câu chi tiêu tự nhiên → AI trích xuất số tiền, danh mục, ghi chú.
- **Quét hóa đơn**: chụp ảnh hóa đơn → AI đọc nội dung, hỗ trợ **tách hóa đơn thành nhiều giao dịch**.
- **Chatbot tài chính**: hỏi đáp về tình hình chi tiêu của chính bạn.
- **Gợi ý AI**: phân tích giao dịch, so sánh chi tiêu tháng này với tháng trước, đưa ra lời khuyên.
- **Dashboard & Báo cáo**: tổng quan, theo ngày / tuần / tháng, theo danh mục, dòng tiền; **xuất PDF / Excel**.
- **Thông báo đẩy** (Firebase Cloud Messaging): nhắc ghi chép hằng ngày, cảnh báo ngân sách, tóm tắt AI hằng ngày và cuối tháng.
- **Đa ngôn ngữ** (Tiếng Việt / English) và **giao diện Sáng / Tối**.

---

## Kiến trúc

```
┌──────────────────────┐     HTTPS / JSON      ┌───────────────────────────┐
│  Flutter App         │ ────────────────────▶ │  Express API (/api)       │
│  Riverpod · GoRouter │                       │  routes → controllers     │
│  Dio · FCM           │ ◀──────────────────── │  → services → models      │
└──────────────────────┘     Push (FCM)        └─────────────┬─────────────┘
                                                             │
          ┌──────────────┬──────────────────┬────────────────┼───────────────┐
          ▼              ▼                  ▼                ▼               ▼
       MySQL        LLM API (OpenAI-     Cloudinary     Firebase Admin    node-cron
      (Knex)        compatible, vd.      (ảnh hóa đơn,  (FCM, xác thực)   (job định kỳ)
                    OpenRouter)          avatar)
```

### Backend

```
backend/ai-money-assistant-backend/
├── knexfile.js                 # Cấu hình DB cho development / production
├── scripts/run-migrations.js   # Chạy migration cho môi trường production
└── src/
    ├── server.js               # Khởi động server + cron job
    ├── app.js                  # Express app, middleware, health check
    ├── config/                 # db, env, firebase
    ├── routes/                 # Định nghĩa endpoint
    ├── controllers/            # Xử lý request/response
    ├── services/               # Nghiệp vụ, gọi AI, Cloudinary, FCM
    ├── models/                 # Truy vấn DB (Knex)
    ├── middlewares/            # auth (JWT), upload (multer), validate, error
    ├── validators/             # express-validator
    ├── jobs/                   # daily-ai.job, notification.job
    ├── database/migrations     # Lược đồ CSDL
    ├── database/seeds          # Danh mục mặc định
    └── utils/
```

### Mobile app

Tổ chức theo **feature-first + clean architecture** (`data` / `presentation`):

```
lib/
├── app/          # App, router (go_router), điều hướng chính
├── core/         # network (Dio, interceptor), storage, theme, utils, FCM
├── features/     # auth, dashboard, transactions, categories, budgets,
│                 # receipts, voice, chatbot, assistant, reports,
│                 # notifications, profile, settings, money_tools
├── shared/       # widget & dialog dùng chung
└── l10n/         # vi / en
```

Thư viện chính: `flutter_riverpod`, `go_router`, `dio`, `fl_chart`, `speech_to_text`, `image_picker`, `firebase_messaging`, `flutter_local_notifications`, `google_sign_in`, `pdf`, `excel`, `flutter_secure_storage`.

---

## Cài đặt & chạy

### Yêu cầu

- Node.js 18+ và npm
- MySQL 8 (hoặc MariaDB tương thích)
- Flutter SDK (Dart `^3.11`)
- Tài khoản: Firebase project, Cloudinary, một nhà cung cấp LLM tương thích OpenAI (vd. OpenRouter), Google OAuth Client ID

### 1. Backend

```bash
cd backend/ai-money-assistant-backend
npm install
cp .env.example .env        # rồi điền giá trị
```

Các biến môi trường quan trọng (`.env`):

| Biến | Ý nghĩa |
|---|---|
| `PORT`, `HOST_NAME` | Cổng và host của server |
| `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` | Kết nối MySQL |
| `DB_SSL` | `true` nếu DB yêu cầu SSL (production) |
| `JWT_SECRET`, `JWT_EXPIRES_IN` | Ký và thời hạn token |
| `API_KEY`, `BASE_URL`, `MODEL` | Nhà cung cấp LLM (endpoint tương thích OpenAI) |
| `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` | Lưu ảnh hóa đơn / avatar |
| `FIREBASE_PROJECT_ID`, `GOOGLE_APPLICATION_CREDENTIALS`, `FCM_ENABLE` | Firebase Admin & push notification |
| `GOOGLE_CLIENT_ID` | Xác thực đăng nhập Google |
| `ENABLE_DAILY_JOB` | Bật/tắt các cron job |

> Không commit file `.env` hay `firebase-service-account.json`. Trên môi trường deploy (vd. Render), hãy khai báo biến trực tiếp trong dashboard.

Tạo bảng và dữ liệu mẫu:

```bash
npx knex migrate:latest
npx knex seed:run
```

Chạy server:

```bash
npm run dev     # phát triển (nodemon)
npm start       # production
```

Kiểm tra: `GET http://localhost:3001/` trả về trạng thái app và kết nối DB.

Production: `NODE_ENV=production npm run migrate:prod` để chạy migration.

### 2. Mobile app

```bash
cd mobile_app/ai_money_assistant_app
flutter pub get
flutter run
```

- Đổi địa chỉ API trong [`lib/core/constants/api_constants.dart`](mobile_app/ai_money_assistant_app/lib/core/constants/api_constants.dart) (`baseUrl`). Khi chạy backend local trên Android emulator, dùng `http://10.0.2.2:3001/api`.
- Cấu hình Firebase: `android/app/google-services.json` và `lib/firebase_options.dart` (có thể tạo lại bằng `flutterfire configure`).
- Build APK: `flutter build apk --release`.

---

## API

Tất cả endpoint có tiền tố `/api`; trừ `auth/register`, `auth/login`, `auth/google`, các endpoint đều yêu cầu header `Authorization: Bearer <token>`.

| Nhóm | Endpoint |
|---|---|
| Auth | `POST /auth/register` · `POST /auth/login` · `POST /auth/google` · `GET /auth/me` |
| Người dùng | `GET/PUT /users/profile` · `PUT /users/avatar` · `PUT /users/change-password` |
| Danh mục | `GET/POST /categories` · `GET/PUT/DELETE /categories/:id` |
| Giao dịch | `GET/POST /transactions` · `GET/PUT/DELETE /transactions/:id` · `PATCH /transactions/:id/category` |
| Ngân sách | `GET/POST /budgets` · `GET /budgets/warnings` · `GET /budgets/overview` · `GET/PUT/DELETE /budgets/:id` · `GET /budgets/:id/progress` |
| Dashboard | `GET /dashboard` |
| Báo cáo | `GET /reports/overview` · `/daily` · `/weekly` · `/monthly` · `/by-category` · `/cash-flow` |
| Hóa đơn | `POST /receipts/scan` · `POST /receipts/scan-split` · `POST /receipts/create-transaction` · `POST /receipts/split-transactions` · `GET /receipts` · `GET /receipts/:id` |
| Giọng nói | `POST /voice/parse` · `POST /voice/create-transaction` · `GET /voice` · `GET /voice/:id` |
| AI | `POST /ai/analyze-transaction` · `GET /ai/suggestions` · `GET /ai/suggestions/:id` · `POST /ai/suggestions/generate` |
| Chatbot | `GET/POST/DELETE /chatbot/messages` |
| Thông báo | `GET /notifications` · `GET /notifications/:id` · `PATCH /notifications/:id/read` · `POST /notifications/reminder` · `/budget-warning` · `/budget-exceeded` |
| Device token | `POST /device-tokens` · `PUT/DELETE /device-tokens/:id` · `POST /device-tokens/logout` |

### Cron job (giờ server)

| Lịch | Công việc |
|---|---|
| 08:00 hằng ngày | Sinh gợi ý AI |
| 09:00 & 19:00 hằng ngày, 19:30 Chủ nhật | Kiểm tra & cảnh báo ngân sách |
| 20:00 hằng ngày | Nhắc ghi chép chi tiêu |
| 20:30 hằng ngày | Tóm tắt chi tiêu bằng AI |
| 21:00 ngày 28–31 | Tổng kết cuối tháng |

---

## Cơ sở dữ liệu

Các bảng chính: `users`, `categories`, `transactions`, `budgets`, `receipt_scans`, `voice_inputs`, `ai_suggestions`, `device_tokens`, `notifications`, `notification_logs`, `chatbot_messages`. Xem chi tiết tại [`src/database/migrations`](backend/ai-money-assistant-backend/src/database/migrations).

---

## Tác giả

**Thanh Lap**
