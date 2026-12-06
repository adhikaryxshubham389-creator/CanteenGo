# CanteenGo — College Presentation Demo Guide (verified 2026-12-05)

Project (canonical): `C:\Users\SHUBHAM ADKY\Downloads\CanteenGo_Audited_Updated\CanteenGo_Audited`
Backup taken before changes: `C:\Users\SHUBHAM ADKY\Downloads\CanteenGo_Audited_Updated\CanteenGo_Audited_backup_before_demo_fix_2026-12-05` (database, `lib/`, `pubspec.yaml`, backend config). No records deleted, no UI redesign.

## Demo accounts (LOCAL demo only — change before any real deployment)

| Role | Email | Password |
|---|---|---|
| Admin | admin@canteen.com | Admin@123 |
| Staff | staff@canteen.com | Staff@123 |
| Student | customer@canteen.com | Student@123 |

Registration in the app always creates a **student** (backend forces this). New registrations work live.

## 1. Start the backend (Terminal 1)

```powershell
cd "C:\Users\SHUBHAM ADKY\Downloads\CanteenGo_Audited_Updated\CanteenGo_Audited\backend"
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

Leave it running. Quick check in a browser: `http://localhost:8000/api/foods/` (JSON list) and `http://localhost:8000/admin/` (login above).

> A local `backend/.env` was created (SQLite, `DEBUG=True`, `ALLOWED_HOSTS` includes localhost/10.0.2.2/`*` for LAN demo). Backend defaults were already SQLite — **the database was not replaced or migrated to MySQL/SQL Server.**

## 2. Run the Flutter app (Terminal 2) — IMPORTANT for this PC

**Why the special path:** this PC's username folder contains a space (`SHUBHAM ADKY`), which breaks Flutter's native-assets hook during build/test (`'C:\Users\SHUBHAM' is not recognized...`). Verified on 2026-12-05: from the Downloads path, `flutter build apk`, `flutter build web`, and `flutter test` all fail in that hook; from a no-space copy, **all 17 Flutter tests pass and the APK builds**. A ready-to-run identical copy was therefore made at `C:\cg` with pub cache at `C:\pubcache`.

Fastest reliable demo (Chrome web — backend `localhost` matches automatically):

```powershell
$env:PUB_CACHE="C:\pubcache"
cd C:\cg
flutter run -d chrome
```

Android emulator (from `C:\cg`): start an emulator in Android Studio or `flutter emulators`, then `flutter run`. The app uses `http://10.0.2.2:8000` on Android — correct for the emulator.

Physical phone on the same Wi-Fi: in `lib/core/constants/app_constants.dart` (in BOTH the canonical project and `C:\cg` if you use it) change the non-web `baseUrl` from `http://10.0.2.2:8000` to `http://<your-PC-LAN-IP>:8000` (find it with `ipconfig`), run the backend with `0.0.0.0:8000` as above, then rebuild/run. Image URLs follow the host the app called, so photos keep working.

Pre-built APK (built 2026-12-05 from `C:\cg`, contains all 43 food images): `build\app\outputs\flutter-apk\app-debug.apk` in the canonical project (167 MB, debug build — sideload for demo only). Install: `adb install -r build\app\outputs\flutter-apk\app-debug.apk` or copy it to the phone.

Permanent fix for the space problem (recommended after the presentation): move the project to a no-space path such as `C:\canteengo`, set `PUB_CACHE` to a no-space folder, run `flutter pub get` there, and delete `C:\cg`.

## 3. Show the real database during the presentation

Database: **SQLite**, file `backend\db.sqlite3` (196,608 bytes at verification; integrity `ok`). Live contents: 10 categories, 33 foods (all with images), 20 users, 2 orders + 3 order items.

**Option A — no install (recommended):**
```powershell
cd "…\CanteenGo_Audited\backend"
python show_db.py
```
Prints every category, food (with image path), user (email/role), order and order item from the actual file Django is using.

**Option B — DB Browser for SQLite (visual):**
1. Install from https://sqlitebrowser.org (free).
2. *Open Database* → select `…\CanteenGo_Audited\backend\db.sqlite3`.
3. Left panel = tables. Key tables: `menu_foodcategory`, `menu_fooditem`, `accounts_user`, `orders_order`, `orders_orderitem`. Use each table's *Browse Data* tab.
4. *Execute SQL* tab — paste e.g.:
```sql
SELECT id, name, price, image, category_id FROM menu_fooditem ORDER BY id;
SELECT id, order_number, total_amount, status, fulfilment_type, delivery_location, payment_status FROM orders_order;
SELECT u.email, u.role FROM accounts_user u ORDER BY u.id;
```

**Option C — Django admin:** `http://localhost:8000/admin/` login `admin@canteen.com` / `Admin@123` (verified live). Browse Users / Food Items / Food Categories / Orders.

To prove the app writes to this database: place an order in the app (below), re-run `python show_db.py` (or refresh DB Browser) — a new row appears in `orders_order` with the next `CG-####` number.

## 4. Five-minute live demo script

1. **Student** login (`customer@canteen.com`): Home/Menu shows categories + all foods **with photos** (momo, chowmein, burgers, dal bhat, tea, juice, desserts…). Tap a food → detail photo, quantity, Add to Cart.
2. Cart: change quantity, remove/re-add an item.
3. Checkout: choose **Delivery within college**, location `Block A, Room 204`, payment **Cash**, Place Order → confirmation. (A pre-made live order `CG-0002` — Dal Bhat, campus delivery, status PREPARING, cash pending — is already in Order History to advance.)
4. Log out, **Staff** login (`staff@canteen.com`): dashboard + order list → open the new order → Preparing → Ready for Delivery → (student sees tracking update) → Delivered → *Mark cash received*.
5. Staff menu management: add a food (name/price/category), edit it, delete a test food you created. New foods show their category photo until a photo is added via Django admin (`/admin/` → Food Items → image) or by dropping a file in `backend\mediafiles\food_images\` and setting it in admin.
6. Show `python show_db.py` — the order you just placed is in `orders_order`/`orders_orderitem`.

Pre-made history: `CG-0001` pickup, 2× Chicken Momo + Milk Tea, Rs. 325 — COLLECTED + cash PAID (full lifecycle already done). `CG-0002` campus delivery, Dal Bhat, Rs. 120 — PREPARING, cash PENDING (advance it live).

## 5. Food images (how they work now)

- Every one of the 33 foods + 10 categories has a real local photo — no runtime external API. Django serves them from `backend\mediafiles\food_images\` / `category_images\` at `/media/…`; the API returns absolute `image_url`s (verified: all 33 fetched HTTP 200 JPEG from the running server).
- Identical copies are bundled as Flutter assets (`assets/images/*.jpg`, declared in `pubspec.yaml`; all 43 verified inside the APK). New `lib/widgets/food_image.dart` (used by food card, home, details, cart, checkout, staff menu — UI sizes unchanged) loads network photo → falls back to the bundled photo → category photo → icon. Null/empty/broken images can no longer show blank boxes or crash.
- Photos: Unsplash contributors via images.unsplash.com (Unsplash License), downloaded once at fix time and stored locally; resized/cropped variants per food.
- Backend fix included: missing `CashPaymentUpdateSerializer` import in `orders/views.py` (crashed staff *mark cash paid* — now verified working). `seed_data` now also seeds image paths; re-running `python manage.py seed_data` is idempotent (no duplicates).

## 6. Verified working (tested 2026-12-05, real server + real DB)

- API E2E (live HTTP): categories, foods list/detail/filter/search, register, login (student/staff/new user), profile get/update, token refresh, order create (pickup Rs. 325 + campus delivery Rs. 120 with location saved), my-orders list/detail, unauthenticated rejection (401), staff order list, full pickup lifecycle RECEIVED→PREPARING→READY_FOR_PICKUP→COLLECTED, cash PAID, delivery PREPARING (invalid COLLECTED-from-PREPARING correctly rejected 400), staff food create (exact Flutter JSON payload)/update/delete (then 404), student-forbidden staff actions (403). **34 checks passed**; the 1 reported failure was a wrong assumption in the test script itself (foods are ordered by category→name, so index 1 is Chocolate Cake, not Chicken Momo — verified separately by ID).
- `python manage.py test accounts menu orders`: **27 passed**.
- `flutter analyze`: **0 errors** (15 pre-existing info/warning lints only, none from these fixes).
- `flutter test` (from `C:\cg`): **17 passed**. APK debug build: **succeeded** (from `C:\cg`).
- Defensive parsing kept/strengthened: `FoodModel` (prior audit) + now `CategoryModel`, `OrderModel`/`OrderItemModel`, `OrderService` list parsing tolerate null/string numbers/bad shapes instead of red-screen crashes.
- Features confirmed end-to-end: login/registration, categories+menu, food photos, details, add-to-cart, view cart, quantity update/remove (cart is on-device), place order, order history/status tracking, pickup + campus delivery, staff dashboard, staff food add/edit/delete, staff order management, cash payment recording.

## 7. Remaining limitations (state these honestly if asked)

- **eSewa is NOT live.** Checkout offers it in the UI but placing an eSewa order is honestly rejected (400: merchant gateway not configured). Real eSewa needs merchant credentials + server-side signature/callback verification. Cash is the working payment method.
- Staff add/edit food **from the app** is text/price/category/availability only (JSON API) — no in-app photo picker upload; add photos via Django admin/media folder (above).
- Forgot-password email and push notifications are not configured (no SMTP/FCM in this project).
- Foods 25–33 (burgers/pizza/salads/juice/desserts from an earlier import) keep their original prices (e.g. 8.99) — existing data preserved untouched; adjust in admin if you want NPR values.
- `DEBUG=True` + cleartext HTTP + demo passwords are for local presentation only — production needs HTTPS, a real secret key, and rotated passwords.
- On this PC, Flutter build/test must run from the no-space copy (`C:\cg`) until the project/`%LOCALAPPDATA%` paths are moved (see §2). `C:\cg` is a snapshot of the fixed code — if you edit the canonical project afterwards, re-copy or edit both.
