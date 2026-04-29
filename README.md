# LaptopHarbor

Professional e-commerce Flutter app with Firebase auth, onboarding flow, profile management, order tracking, and admin dashboard.

## Features Implemented

- Splash + onboarding + login/signup with premium UI styling
- Firebase Email/Password authentication (duplicate email account blocked by Firebase)
- Password reset flow from login/profile
- User profile data in Firestore (`users` collection)
- Profile picture URL change from profile screen
- Order write + tracking in Firestore (`orders` collection)
- **Product catalog in Firestore** (`products` collection) — store loads live data; admin adds/edits/deletes with image upload
- **Admin app shell**: for admins, bottom bar is **Shop | Search | Admin | Profile** (Wishlist and Cart are hidden; use them from a test user account if needed)
- **Light blue / white / dark “shop” UI** (rounded cards, hero banner, dark bottom navigation)

## Firebase Setup

1. Ensure `firebase_options.dart` is generated for your project.
2. Enable **Authentication > Email/Password** in Firebase console.
3. Enable **Cloud Firestore**.
4. Deploy rules:
   - `firebase deploy --only firestore:rules`
   - (optional) `firebase deploy --only storage`
5. Promote an admin user manually in Firestore:
   - collection: `users`
   - document: `<uid>`
   - field: `isAdmin: true`

### Admin Auto Logic

- First signup user automatically admin ban jata hai.
- Ya agar email `admin@gmail.com` ho to admin role milta hai.
- Is email ko `lib/providers/auth_provider.dart` me `_superAdminEmail` se change kar sakte hain.

### Profile Picture Upload (Gallery)

- `firebase_storage` + `image_picker` integrated.
- User gallery se photo select karega, photo Storage me upload hogi aur `users` document me URL save ho jayega.
- Storage rules file: `storage.rules`.

### Advanced Admin Controls

- Orders: search, status filter, date filter, revenue sorting, CSV export
- Users: search, created date sorting, CSV export
- User controls: edit, disable/enable, delete user data (user document + orders)
- Order controls: status update, edit shipping fields, delete order
- Dashboard analytics: 7-day revenue bar chart
- **Admin → Business**: orders, users, exports (as before)
- **Admin → Catalog**: product list, search, add product (image, name, brand, category, price, description, specs, stock, featured), edit/delete, quick toggles for stock/featured

## Run

- `flutter pub get`
- `flutter run`
