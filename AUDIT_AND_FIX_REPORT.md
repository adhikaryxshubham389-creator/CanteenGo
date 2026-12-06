# CanteenGo — Audit and First Repair Pass

## Project inspected

- Flutter/Dart mobile application in `lib/`
- Django REST Framework backend in `backend/`
- SQLite development database (`backend/db.sqlite3`)
- Android application configuration
- Existing API tests and Flutter widget tests

The uploaded archive contained 592 entries. The current SQLite database passed `PRAGMA integrity_check` and contains 10 food categories, 33 menu items and 12 user records. No orders were present in that database at the time of inspection.

## Confirmed problems found and repaired

1. Flutter order creation/status code expected a plain order object, but the Django API wraps it under the `order` key. The Flutter service now unwraps and validates the response.
2. Profile and profile-update APIs wrap the user under `user`; Flutter now reads that structure correctly.
3. Profile update used the read-profile URL. It now uses `/api/auth/profile/update/`.
4. Food create/update/delete URLs did not match Django routes. They now use `/create/`, `/<id>/update/` and `/<id>/delete/`.
5. Food create/update responses are wrapped under `food`; Flutter now unwraps them.
6. Django returns decimal values as strings by default. Food and order models now parse numeric strings safely.
7. Public registration previously accepted a caller-supplied role. The role is now read-only so public sign-up defaults to `student`.
8. Checkout previously only supported pickup. It now records either pickup or a college-campus delivery location.
9. Backend order records now include fulfilment type, delivery location, payment method and payment status. Migration `0002_order_fulfilment_payment.py` was added.
10. Staff order status transitions now distinguish pickup (`READY_FOR_PICKUP` → `COLLECTED`) from campus delivery (`READY_FOR_DELIVERY` → `DELIVERED`). The staff detail screen and customer tracking timeline reflect the chosen method.
11. Cash payment can be marked as received by authorised staff. A student cannot use the staff-only endpoint.
12. eSewa is deliberately blocked rather than pretending a payment has succeeded. It requires merchant credentials, server-side signing and verified callbacks before it can be enabled safely.
13. Password change is implemented with current-password verification and confirmation.
14. Order history reorder now fetches current food records and adds available items back to the cart.
15. Successful checkout clears the cart.
16. Android manifest now includes internet permission and local-development HTTP access. The app label is CanteenGo.
17. Backend launcher now applies migrations before starting Django. Seed script delegates to the Nepalese/NPR menu seed command rather than creating weak demo accounts.
18. Dashboard ready count includes delivery orders, and the “Total Today” metric is date-filtered.

## Security and configuration notes

- The uploaded `backend/.env` was not copied into this repair archive. Copy `backend/.env.example` to `backend/.env` and set a strong local `SECRET_KEY`.
- The uploaded `.env` may contain credentials. If any values in it were real and the file was shared outside your private environment, rotate those credentials.
- Android cleartext HTTP is enabled only to support local emulator development. Production must use HTTPS and disable cleartext traffic.
- Public registration creates student accounts only. An administrator must assign staff/admin roles through the Django admin site.

## Checks completed in this environment

- Python `compileall` for backend source: PASS
- SQLite database integrity check: PASS
- Android manifest XML parse: PASS
- `pubspec.yaml` YAML parse: PASS

## Checks not possible in this environment

This environment did not have the Flutter/Dart SDK or Django packages installed. Therefore the following were **not** run here:

- `flutter analyze`
- `flutter test`
- Android Gradle build / emulator run
- `python manage.py check`
- `python manage.py test accounts menu orders`
- Applying Django migration `0002` to the supplied database

These must be run on the Windows development computer after installing the listed dependencies. Do not treat this first repair pass as a verified production release.

## Important remaining work

- eSewa is not live. It must not be used for real transactions until merchant onboarding, test/live credentials, server-side signature verification, callback verification and app return handling are implemented and tested.
- Forgot-password email delivery and push notifications are not configured; the inert controls were removed/replaced with clear guidance.
- Image upload from the staff food form is not implemented; adding/editing text, price, category and availability uses the JSON API.
- The project has a Django admin site, but no separate Flutter admin dashboard.
- Full Android emulator end-to-end testing is still required.

## Next commands on Windows

From the `backend` folder:

```powershell
python -m pip install -r requirements.txt
copy .env.example .env
python manage.py migrate
python manage.py test accounts menu orders
python manage.py runserver 0.0.0.0:8000
```

From the project root in another terminal:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

For the Android emulator, the app is configured to use `http://10.0.2.2:8000`.
