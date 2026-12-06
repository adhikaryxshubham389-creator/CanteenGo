# CanteenGo - Final Audit, Repair and Verification Report

Date: 2026-12-06
Project: `C:\Users\SHUBHAM ADKY\Downloads\CanteenGo_Audited_Updated\CanteenGo_Audited`

Backup taken before this audit (source + database + media):
`C:\Users\SHUBHAM ADKY\Downloads\CanteenGo_Audited_Updated\CanteenGo_Audited_backup_before_full_audit_2026-12-05`
(a second copy of the database is at `...\backend\db.sqlite3.bak` inside that folder).

The existing SQLite database was preserved. `PRAGMA integrity_check` = `ok`.
Counts after all work: 21 users, 10 categories, 33 food items, 2 orders, 3 order items, all 33 food images present.
The only database change was applying Django's `token_blacklist` migration (new JWT tables); no records were deleted or replaced.

---

## A. All problems discovered

### Navigation and reachability
1. The Cart screen was unreachable - no cart icon or link existed anywhere.
2. The Profile screen was unreachable - the home avatar was a dead button and nothing pushed the profile route.
3. Staff Menu Management was unreachable from the staff dashboard.
4. Home-screen food cards were not tappable, so food details only opened from the Menu tab.
5. The "All" category chip on the Home screen was a dead button (no `onTap`).
6. The app had no bottom navigation at all, even though a bottom-navigation theme existed.
7. Staff had no profile/logout path from the staff dashboard.

### Checkout, orders and tokens
8. Checkout failures were silent: when order placement failed the button simply stopped loading with no message.
9. The Place Order action could be double-submitted before the first rebuild.
10. eSewa was selectable in checkout and only rejected after pressing Place Order; it should be visibly unavailable.
11. Order tokens were generated as `MAX(id)+1`. A deleted order could have its number reused, and two concurrent requests could collide.
12. Order items had no maximum quantity and duplicate food lines were accepted as separate items.
13. Deleting a food that appeared on an order cascaded and destroyed historical order items (from the API and from Django admin).
14. The token-refresh endpoint discarded the rotated refresh token, so the next refresh would use a blacklisted token.
15. Reusing a blacklisted refresh token raised an unhandled `TokenError` (HTTP 500) instead of a clean 401.
16. Logout could not blacklist the refresh token because `token_blacklist` was not installed, and the Flutter app never called the logout endpoint.
17. A relative SQLite `DB_NAME` resolved against the current working directory, so running `manage.py` from another folder could open/create a different database.
18. Flutter never refreshed an expired access token automatically; every request simply failed with 401 after 60 minutes.
19. `AuthProvider.initialize` logged the user out on any network error, not only on a 401.

### Flutter robustness and UI
20. Order confirmation screen used `as OrderModel` on route arguments - crashed if opened without arguments.
21. Order tracking screen used the same unsafe cast.
22. Staff order details screen used the same unsafe cast.
23. Tracking timeline marked the current step as completed, had no CANCELLED handling, lacked delivery descriptions and could overflow.
24. Tracking had no refresh, so a student could not see a staff status change without leaving and reopening the screen.
25. Order confirmation screen overflowed by 25 px on short screens (caught by a widget test).
26. `EmptyState` overflowed by 18 px on short screens (caught by the new navigation test).
27. Cart item tile used a cramped trailing column that could overflow.
28. Empty-cart "Continue Shopping" pushed a second Home route instead of going back.
29. Food details "Update Quantity" actually added to the existing amount; it also had no upper limit and did not start from the quantity already in the cart.
30. Cart quantities had no upper bound.
31. Staff edit-food screen did not preselect the food's category, and it truncated decimal prices (`8.99` became `9` and was saved back as `9.00`).
32. Staff menu delete always showed "deleted successfully" even when the API rejected the delete.
33. Add/edit food screens could spin forever when categories failed to load.
34. Login failure showed no error message to the user.
35. Profile update failure showed no error message.
36. Avatar initials and role labels indexed strings directly and could throw on empty values.
37. `UserModel.fromJson` used a hard `as int` cast on `id`.
38. Home content could overflow on short screens.
39. Category selection did not clear the search box, so the visible search text and the filtered list disagreed.
40. Home, Menu and Order History showed "no data" when the real problem was a backend/network error.
41. Staff order details showed all four status buttons at once (including invalid ones) and hid backend errors.
42. Staff dashboard's completed count ignored DELIVERED, the variable was unused, and the screen had no error state.
43. `FoodProvider.deleteFood` swallowed exceptions.
44. Several `use_build_context_synchronously` lints in checkout, profile, splash and staff menu.
45. Deprecated `RadioListTile.groupValue/onChanged` API.
46. Menu and food-details app bars had no cart shortcut.

---

## B. Problems fixed

All items in section A were fixed except the deliberately incomplete features listed in section I.

Highlights of the fixes:
- Added a working bottom navigation shell (Home / Menu / Orders / Profile) and a cart icon with a live badge on Home, Menu and Food Details; the home avatar now opens Profile.
- Home food cards open food details; the "All" chip clears the filter.
- Order tokens now come from the unique database primary key (`CG-0001`, `CG-0002`, ...), with a collision-safe fallback. Two orders can never share a token.
- Checkout now validates delivery location, blocks unavailable payments, prevents double submission, shows the backend error on failure and never shows a fake confirmation.
- Order confirmation displays the real token, receiving method and payment state.
- Order tracking and staff order details handle missing arguments, refresh from the server, and show correct pickup/delivery/cancelled timelines.
- Backend tests now cover token uniqueness, duplicate item merging, quantity limits, food-deletion protection, delivery workflow, role escalation, token rotation and logout blacklisting.
- Flutter now auto-refreshes an expired access token once per request (shared lock, rotated refresh token stored) and only logs out on a real 401.
- Food deletion is refused when the food belongs to an existing order (API and Django admin), so order history cannot be destroyed.

---

## C. Every file changed

Backend:
- `backend/config/settings.py`
- `backend/accounts/views.py`
- `backend/accounts/tests.py`
- `backend/menu/views.py`
- `backend/menu/admin.py`
- `backend/menu/tests.py`
- `backend/orders/serializers.py`
- `backend/orders/tests.py`
- `backend/db.sqlite3` (only the `token_blacklist` migration was applied; all records preserved)

Flutter:
- `lib/main.dart`
- `lib/core/constants/app_constants.dart`
- `lib/models/user_model.dart`
- `lib/providers/auth_provider.dart`
- `lib/providers/cart_provider.dart`
- `lib/providers/food_provider.dart`
- `lib/providers/order_provider.dart`
- `lib/services/api_service.dart`
- `lib/services/auth_service.dart`
- `lib/screens/main_shell.dart` (new)
- `lib/screens/splash/splash_screen.dart`
- `lib/screens/auth/login_screen.dart`
- `lib/screens/auth/register_screen.dart`
- `lib/screens/home/home_screen.dart`
- `lib/screens/menu/menu_screen.dart`
- `lib/screens/food_details/food_details_screen.dart`
- `lib/screens/cart/cart_screen.dart`
- `lib/screens/checkout/checkout_screen.dart`
- `lib/screens/checkout/order_confirmation_screen.dart`
- `lib/screens/orders/order_tracking_screen.dart`
- `lib/screens/orders/order_history_screen.dart`
- `lib/screens/profile/profile_screen.dart`
- `lib/screens/staff/staff_dashboard_screen.dart`
- `lib/screens/staff/staff_order_details_screen.dart`
- `lib/screens/staff/staff_menu_management_screen.dart`
- `lib/screens/staff/staff_add_food_screen.dart`
- `lib/widgets/cart_icon_button.dart` (new)
- `lib/widgets/empty_state.dart`

Flutter tests:
- `test/cart_provider_test.dart` (new)
- `test/cart_screen_test.dart` (new)
- `test/main_shell_test.dart` (new)
- `test/models_parsing_test.dart` (new)
- `test/order_navigation_safety_test.dart` (new)

Documentation:
- `FINAL_AUDIT_REPORT.md` (this file)
- `C:\cg` (the no-space demo copy) had its `lib/`, `test/` and `pubspec.yaml` re-synced with the final code.

---

## D. Backend APIs tested

Automated Django tests (42 passing) plus a real-HTTP audit against a copy of the real database (69/69 checks passing):

- `POST /api/auth/register/` (role escalation ignored)
- `POST /api/auth/login/` (student and staff)
- `POST /api/auth/token/refresh/` (rotation, old token blacklisted)
- `GET /api/auth/profile/`
- `PATCH /api/auth/profile/update/` (including role-escalation attempt)
- `POST /api/auth/logout/` (refresh token blacklisted)
- `POST /api/auth/change-password/`
- `GET /api/categories/`
- `GET /api/foods/` (list, category filter `?category=`, search `?search=`)
- `GET /api/foods/{id}/`
- `POST /api/foods/create/` (staff only)
- `PATCH /api/foods/{id}/update/` (staff only)
- `DELETE /api/foods/{id}/delete/` (staff only, blocked when ordered)
- `POST /api/orders/` (pickup, campus delivery, invalid cases)
- `GET /api/orders/` and `GET /api/orders/{id}/` (ownership enforced)
- `GET /api/staff/orders/` (staff only)
- `PATCH /api/staff/orders/{id}/status/` (pickup and delivery workflows, invalid transitions)
- `PATCH /api/staff/orders/{id}/payment/` (cash received, staff only)
- Media serving: `/media/food_images/...` returned HTTP 200 `image/jpeg`.

---

## E. Flutter analysis results

Command (run through a no-space path because this PC's user folder contains a space):

```
flutter analyze
```

Result: **No issues found** - 0 errors, 0 warnings, 0 infos.

`flutter test`: **39 tests passed** (17 pre-existing + 22 new).

---

## F. Django system-check results

```
python manage.py check
python manage.py makemigrations --check --dry-run
python manage.py test accounts menu orders
```

- `check`: System check identified no issues (0 silenced).
- `makemigrations --check`: No changes detected.
- Tests: **42 passed**.
- `python -m compileall`: OK.
- SQLite `PRAGMA integrity_check`: ok.

---

## G. Features successfully tested

Automated / API level:
- Registration, login, profile read/update, role-escalation prevention.
- Access-token auto-refresh, refresh-token rotation, logout blacklisting.
- Categories, food list/detail, category filter, backend search, image URL host and image download.
- Order creation for pickup and campus delivery, correct server-side totals, delivery location required and saved, payment method saved as PENDING.
- Unique tokens generated, persisted in SQLite, and returned by order detail.
- Empty order, bad food, unavailable food, quantity > 100 and eSewa rejected with HTTP 400.
- Student ownership enforcement (another student's order returns 403).
- Staff-only endpoints return 403 for students; staff can update statuses and record cash payment.
- Delivery workflow RECEIVED -> PREPARING -> READY_FOR_DELIVERY -> DELIVERED; pickup workflow RECEIVED -> PREPARING -> READY_FOR_PICKUP -> COLLECTED.
- Food create/edit/delete, ordered-food delete protection.
- Cart provider: merge, totals, remove, clear, min/max quantity, safe lookups.
- Parsing of real DRF order/user payloads and null-safe navigation to order screens.

Android emulator (real APK, real Django server, database copy):
- App launched and persisted a login across an emulator restart.
- Student login/logout, home with real categories/foods/images, Menu tab, food details, quantity 3, Add to Cart, cart totals (Rs. 27), checkout with "Delivery within college" + location, real order placed, **token CG-0003 shown** on the confirmation screen.
- Track Order screen showed the token, delivery location, payment state and timeline.
- Staff login, staff dashboard stats, order list, order details with token, PREPARING -> READY_FOR_DELIVERY -> DELIVERED transitions, cash payment marked PAID, dashboard stats updated.
- Profile screen for both student and staff, staff shortcuts to dashboard/menu management, bottom navigation.

---

## H. Features that still need manual testing

These are code-verified and/or API-verified but should be re-checked by hand before the presentation:

1. Student re-opening Order History after a staff status change and seeing the new status visually (the API check passed and the tracking screen has a Refresh button; the emulator crashed during this last visual step).
2. Payment status wording on the student tracking screen for each status.
3. Visual check of every screen on the emulator at the final build (the emulator in this environment was unstable and crashed twice).
4. Adding/editing a food and seeing it immediately in the student menu (API and provider logic verified).
5. Changing the account password from the Profile dialog.
6. Login with a brand-new registration through the app.

---

## I. Features that remain incomplete and why

1. **eSewa / online payment is NOT live.** It is honestly disabled in checkout and rejected by the backend. A real integration needs merchant credentials, server-side signature generation, verified callbacks and a return flow. No fake payment success was created.
2. **Image upload from the staff food form** is not implemented in Flutter. Food images can be added through Django admin or by placing files in `backend/mediafiles/food_images/`; existing images display correctly in the app.
3. **Forgot-password email** is not configured (no SMTP in the project).
4. **Push notifications** are not configured (no FCM).
5. **Flutter admin dashboard** does not exist; user/role management is done in Django admin.
6. Some imported foods (burgers/pizza/salads/desserts) keep their original non-NPR prices (e.g. 8.99). This is existing data that was deliberately preserved; adjust in Django admin if desired.

---

## J. Exact commands

### Backend (Terminal 1)

```powershell
cd "C:\Users\SHUBHAM ADKY\Downloads\CanteenGo_Audited_Updated\CanteenGo_Audited\backend"
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

### Flutter on Android emulator (Terminal 2)

Because this PC's user path contains a space, Flutter's native-assets hook fails from the Downloads path. Use the synced no-space copy:

```powershell
$env:PUB_CACHE="C:\pubcache"
cd C:\cg
flutter pub get
flutter run -d emulator-5554
```

Or install the pre-built APK (rebuilt with the final code):

```powershell
adb install -r "C:\Users\SHUBHAM ADKY\Downloads\CanteenGo_Audited_Updated\CanteenGo_Audited\build\app\outputs\flutter-apk\app-debug.apk"
```

### Web

```powershell
$env:PUB_CACHE="C:\pubcache"
cd C:\cg
flutter run -d chrome
```

### Demo accounts (local demo only)

| Role | Email | Password |
|---|---|---|
| Admin | admin@canteen.com | Admin@123 |
| Staff | staff@canteen.com | Staff@123 |
| Student | customer@canteen.com | Student@123 |

---

## K. Remaining actions before the college demonstration

1. Start the backend from the canonical `backend` folder and leave it running on port 8000.
2. Start the Android emulator, then run the app from `C:\cg` (or install the APK above).
3. Log in as the student once and place a test order to confirm the token appears; log in as staff to advance it.
4. Do the one manual re-check from section H (student sees the staff status update).
5. State honestly that eSewa is not live and that cash payment is recorded by staff.
6. If you edit the canonical project again, re-sync `lib/` to `C:\cg` (or move the project to a path without spaces permanently).
7. Keep the backup folder until after the presentation.
