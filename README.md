# CanteenGo

**Skip the Queue. Enjoy Your Break.**

A complete college canteen food pre-ordering mobile application built with Flutter (frontend) and Django REST Framework (backend) with PostgreSQL database.

## Application Features

### Customer Side
- **Splash Screen** - App branding with authentication check
- **Onboarding Screens** - Introduction to app features
- **Authentication** - Registration and login with JWT
- **Home Screen** - Dynamic greeting, search, categories, popular and recommended foods
- **Food Menu** - Browse canteen menu with filtering by category
- **Food Details** - View food details with quantity selector
- **Shopping Cart** - Add, remove, adjust quantities, view totals
- **Checkout** - Choose canteen pickup or delivery within the college; choose cash or eSewa (eSewa requires merchant credentials and gateway verification before live use)
- **Order Confirmation** - Success screen with order number
- **Order Tracking** - Visual status timeline for pickup (Received → Preparing → Ready for Pickup → Collected) or campus delivery (Received → Preparing → Ready for Delivery → Delivered)
- **Order History** - View past orders with reorder option
- **Profile** - View and edit profile information, logout

### Staff Side
- **Staff Dashboard** - View order statistics (pending, preparing, ready, completed)
- **Incoming Orders** - View and manage customer orders
- **Order Status Management** - Update order status (Received → Preparing → Ready → Collected)
- **Menu Management** - Add, edit, delete food items; manage availability and prices

### Admin Side
- Django admin site at `/admin/` for user management and role assignment
- Manage food categories and menu items
- View and monitor orders
- There is no separate Flutter admin dashboard in this project yet

## Technology Stack

### Frontend
- Flutter 3.47.5
- Dart 3.13.4
- Material Design 3
- Provider (state management)
- HTTP networking
- Flutter Secure Storage (token storage)
- Shared Preferences (session management)
- Cached Network Image (image loading)

### Backend
- Python 3.13
- Django 5.2 (Python 3.13 compatible)
- Django REST Framework
- Simple JWT (authentication)
- django-cors-headers
- PostgreSQL (or SQLite for development)

### Database
- SQLite (current local development database)
- PostgreSQL (optional production configuration)

The current checked-in project configuration defaults to SQLite. The eSewa choice is shown as unavailable until a merchant account, server-side signing secret, verified callback and return flow are configured. Never mark an eSewa payment as paid based only on a client-side response.

## Project Folder Structure

```
canteengomain/
├── lib/
│   ├── main.dart                    # App entry point with routing
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart   # App constants, colors, API endpoints
│   │   ├── theme/
│   │   │   └── app_theme.dart       # Material Design 3 theme
│   │   ├── config/
│   │   │   └── api_config.dart      # API configuration
│   │   └── utils/
│   │       ├── currency_formatter.dart
│   │       └── date_formatter.dart
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── category_model.dart
│   │   ├── food_model.dart
│   │   ├── order_model.dart
│   │   ├── cart_item_model.dart
│   │   └── auth_response.dart
│   ├── services/
│   │   ├── api_service.dart         # Central HTTP service
│   │   ├── auth_service.dart        # Authentication service
│   │   ├── food_service.dart        # Food/menu service
│   │   └── order_service.dart       # Order service
│   ├── providers/
│   │   ├── auth_provider.dart       # Auth state management
│   │   ├── cart_provider.dart       # Shopping cart state
│   │   ├── food_provider.dart       # Food/menu state
│   │   └── order_provider.dart      # Order state
│   ├── widgets/
│   │   ├── custom_button.dart
│   │   ├── custom_textfield.dart
│   │   ├── food_card.dart
│   │   ├── loading_widget.dart
│   │   └── empty_state.dart
│   ├── navigation/
│   │   └── app_routes.dart          # Route names
│   ├── screens/
│   │   ├── splash/
│   │   │   └── splash_screen.dart
│   │   ├── auth/
│   │   │   ├── onboarding_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   └── register_screen.dart
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   ├── menu/
│   │   │   └── menu_screen.dart
│   │   ├── food_details/
│   │   │   └── food_details_screen.dart
│   │   ├── cart/
│   │   │   └── cart_screen.dart
│   │   ├── checkout/
│   │   │   ├── checkout_screen.dart
│   │   │   └── order_confirmation_screen.dart
│   │   ├── orders/
│   │   │   ├── order_tracking_screen.dart
│   │   │   └── order_history_screen.dart
│   │   ├── profile/
│   │   │   └── profile_screen.dart
│   │   └── staff/
│   │       ├── staff_dashboard_screen.dart
│   │       ├── staff_order_details_screen.dart
│   │       ├── staff_menu_management_screen.dart
│   │       ├── staff_add_food_screen.dart
│   │       └── staff_edit_food_screen.dart
│   └── test/
│       └── widget_test.dart
│
├── backend/
│   ├── manage.py                    # Django management script
│   ├── requirements.txt             # Python dependencies
│   ├── .env                         # Environment variables (local)
│   ├── .env.example                 # Example environment variables
│   ├── config/
│   │   ├── __init__.py
│   │   ├── settings.py              # Django settings
│   │   ├── urls.py                  # URL routing
│   │   ├── wsgi.py
│   │   └── asgi.py
│   ├── accounts/
│   │   ├── __init__.py
│   │   ├── apps.py
│   │   ├── models.py                # Custom User model
│   │   ├── serializers.py
│   │   ├── views.py                 # Auth views (register, login, profile)
│   │   ├── urls.py                  # Auth URLs
│   │   ├── admin.py
│   │   └── tests.py
│   ├── menu/
│   │   ├── __init__.py
│   │   ├── apps.py
│   │   ├── models.py                # FoodCategory, FoodItem
│   │   ├── serializers.py
│   │   ├── views.py                 # Food views
│   │   ├── urls_categories.py
│   │   ├── urls_foods.py
│   │   ├── admin.py
│   │   └── tests.py
│   ├── orders/
│   │   ├── __init__.py
│   │   ├── apps.py
│   │   ├── models.py                # Order, OrderItem
│   │   ├── serializers.py
│   │   ├── views.py                 # Order views
│   │   ├── urls_orders.py
│   │   ├── urls_staff_orders.py
│   │   ├── urls_admin.py
│   │   ├── admin.py
│   │   ├── tests.py
│   │   └── management/
│   │       └── commands/
│   │           └── seed_data.py     # Database seeding command
│
├── android/                         # Android project files
├── pubspec.yaml                     # Flutter dependencies
├── analysis_options.yaml            # Flutter linting rules
└── README.md                        # This file
```

## API Endpoints

### Authentication
| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| POST | `/api/auth/register/` | Register new user | No |
| POST | `/api/auth/login/` | Login and get JWT tokens | No |
| POST | `/api/auth/token/refresh/` | Refresh access token | No |
| GET | `/api/auth/profile/` | Get current user profile | Yes |
| PATCH | `/api/auth/profile/update/` | Update user profile | Yes |
| POST | `/api/auth/change-password/` | Change current password | Yes |
| POST | `/api/auth/logout/` | Logout user | Yes |

### Categories
| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| GET | `/api/categories/` | List all food categories | No |

### Food Items
| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| GET | `/api/foods/` | List all food items | No |
| GET | `/api/foods/{id}/` | Get food item details | No |
| GET | `/api/foods/?category={id}` | Filter by category | No |
| GET | `/api/foods/?search={keyword}` | Search by name | No |
| POST | `/api/foods/create/` | Create food item | Staff/Admin |
| PATCH | `/api/foods/{id}/update/` | Update food item | Staff/Admin |
| DELETE | `/api/foods/{id}/delete/` | Delete food item | Staff/Admin |

### Orders
| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| POST | `/api/orders/` | Place new order | Yes |
| GET | `/api/orders/` | List customer's orders | Yes |
| GET | `/api/orders/{id}/` | Get order details | Yes |
| GET | `/api/staff/orders/` | List all orders | Staff/Admin |
| PATCH | `/api/staff/orders/{id}/status/` | Update order status | Staff/Admin |
| PATCH | `/api/staff/orders/{id}/payment/` | Confirm cash payment received | Staff/Admin |

## Setup Instructions

### Prerequisites
- Flutter 3.47.5 or higher
- Python 3.13 or higher
- PostgreSQL (for production) or SQLite (for development)
- Android Studio or VS Code

### Flutter Setup

1. Navigate to the project directory:
   ```bash
   cd canteengomain
   ```

2. Install Flutter dependencies:
   ```bash
   flutter pub get
   ```

3. Run the Flutter app on Android emulator:
   ```bash
   flutter run -d emulator-5554
   ```

   Or on a physical device:
   ```bash
   flutter run
   ```

   For web:
   ```bash
   flutter run -d chrome
   ```

### Backend Setup

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```

2. Create a virtual environment (recommended):
   ```bash
   python -m venv venv
   venv\Scripts\activate  # Windows
   source venv/bin/activate  # Mac/Linux
   ```

3. Install Python dependencies:
   ```bash
   pip install -r requirements.txt
   ```

4. Configure environment variables:
   - Copy `.env.example` to `.env`
   - Update database settings in `.env` for PostgreSQL (or use SQLite defaults)

5. Run database migrations:
   ```bash
   python manage.py makemigrations
   python manage.py migrate
   ```

6. Seed the database with sample data:
   ```bash
   python manage.py seed_data
   ```

7. Start the Django development server:
   ```bash
   python manage.py runserver 0.0.0.0:8000
   ```

   The API will be available at `http://localhost:8000/api/`

### API Base URL Configuration

The Flutter app is configured to connect to `http://10.0.2.2:8000` which works with the Android emulator.

For physical devices, update `lib/core/constants/app_constants.dart`:
```dart
return 'http://YOUR_COMPUTER_IP:8000';
```

## Database Configuration

### Development (SQLite - Default)
The backend uses SQLite by default for easy development. No additional setup required.

### Production (PostgreSQL)
To use PostgreSQL:

1. Install PostgreSQL and create a database:
   ```sql
   CREATE DATABASE canteengo;
   ```

2. Update `.env`:
   ```
   DB_ENGINE=django.db.backends.postgresql
   DB_NAME=canteengo
   DB_USER=postgres
   DB_PASSWORD=your-password
   DB_HOST=localhost
   DB_PORT=5432
   ```

3. Run migrations:
   ```bash
   python manage.py migrate
   ```

4. Seed data:
   ```bash
   python manage.py seed_data
   ```

## Testing

### Backend Tests
Run all Django tests:
```bash
cd backend
python manage.py test accounts menu orders
```

### Flutter Tests
Run all Flutter tests:
```bash
flutter test
```

### Flutter Analysis
Run Flutter static analysis:
```bash
flutter analyze
```

## Sample Data

The seed command populates the database with:

**Categories:** Momo, Snacks, Meals, Noodles, Fast Food, Drinks

**Sample Foods (prices in NPR):**
- Veg Momo: Rs. 100
- Chicken Momo: Rs. 150
- Buff Momo: Rs. 140
- Samosa: Rs. 30
- Chatpate: Rs. 50
- Chicken Chowmein: Rs. 120
- Dal Bhat: Rs. 120
- Milk Tea: Rs. 25
- And more...

## User Roles

| Role | Permissions |
|------|-------------|
| Student | Browse menu, place orders, view own orders, edit profile |
| Teacher | Same as student |
| Staff | View all orders, update order status, manage menu |
| Admin | All staff permissions + user management |

## Order Status Flow

For canteen pickup: `RECEIVED → PREPARING → READY_FOR_PICKUP → COLLECTED`

For delivery within the college: `RECEIVED → PREPARING → READY_FOR_DELIVERY → DELIVERED`

Staff can also cancel orders before they are ready. Status transitions are validated by the backend.

## Important Notes

- Customers can choose pickup at the canteen or delivery to a location inside the college. Home delivery is not supported.
- Backend calculates order totals using current database prices, not prices sent by the app.
- JWT access and refresh tokens are stored using Flutter Secure Storage.
- Public registration always creates a student account. Staff/admin roles must be assigned by an authorised administrator outside public registration.
- Cash payments can be marked received by staff. eSewa is intentionally blocked until the merchant gateway, server-side signature verification and verified callback flow are configured.
- The local SQLite database is retained in this project copy; run migrations before starting the updated backend.

## Configuration Required

1. Copy `backend/.env.example` to `backend/.env` and set a strong local `SECRET_KEY`.
2. Run `python manage.py migrate` from the `backend` directory after updating the project.
3. For physical-device testing, change the API host in `lib/core/constants/app_constants.dart` to your computer's LAN IP. The Android emulator uses `10.0.2.2`.
4. Use HTTPS and disable Android cleartext traffic for production. The current HTTP configuration is for local development only.
5. To enable eSewa, obtain merchant test/live credentials and implement server-side signed payment initiation, verified success/failure callbacks, and app return handling. Never trust a client-only success message.

## License

MIT License
