# Padel Equipment Rental & Management System

Flutter + Firebase app for renting padel equipment. Players browse, search and rent equipment; the facility owner manages stock and tracks rentals and returns.

## Run it

```bash
flutter pub get
flutter run -d chrome
flutter test
```

Firebase is currently configured for **web only** (`lib/firebase_options.dart`). To run on Android/iOS, run `flutterfire configure` and pick those platforms. Camera, microphone and speech permissions are already added to `AndroidManifest.xml` and `Info.plist`.

In Chrome, allow **camera** (barcode search) and **microphone** (voice search) when asked. Voice search needs Chrome or Edge.

## Features by member

| Member | Area | Main files |
|--------|------|-----------|
| 1 | Sign-up with birthdate calendar, login, role routing | `signup_screen.dart`, `login_screen.dart`, `auth_service.dart` |
| 2 | Remember me, forgot password, logout, splash | `splash_screen.dart`, `remember_service.dart`, `forgot_password_screen.dart`, `logout_button.dart` |
| 3 | Categories, add/edit/delete equipment, price & stock, live list, seed data | `categories_screen.dart`, `owner_equipment_screen.dart`, `equipment_form_screen.dart`, `seed_data.dart` |
| 4 | Category grid, product list & details, text/voice/barcode search | `player_home.dart`, `category_products_screen.dart`, `product_details_screen.dart`, `search_screen.dart`, `barcode_scanner_screen.dart` |
| 5 | Cart (Provider), quantity limits, live total, checkout transaction, confirmation | `cart_provider.dart`, `cart_screen.dart`, `rental_service.dart`, `rental_confirmation_screen.dart` |
| 6 | Daily transaction report, totals, mark returned, player history, tests | `transaction_report_screen.dart`, `rental_card.dart`, `player_history_screen.dart`, `test/`, `TESTING.md` |

Shared code: `models.dart` (data models) and `shared_widgets.dart` (image, empty state, stepper, formatting, dialogs).

## Firestore data model

| Collection | Fields |
|-----------|--------|
| `users` | uid (doc id), name, email, birthdate, role (`player` / `owner`) |
| `categories` | id, name |
| `equipment` | id, name, categoryId, barcode, rentalPrice, availableQuantity, imageUrl |
| `rentals` | id, userId, items[{equipmentId, name, qty, price}], totalCost, createdAt, returnedAt, status (`rented` / `returned`) |

- Checkout runs in a Firestore **transaction**: it re-reads every item, blocks the rental if stock is too low, decrements `availableQuantity` and creates the `rentals` document in one step.
- Mark as returned is also a transaction: it sets `status` and `returnedAt` and adds the stock back.
- All queries use single fields only, so **no composite indexes** are needed.
- Equipment images are stored as an image URL (`imageUrl`), so Firebase Storage is not required.

## Demo script (about 5 minutes)

1. **Splash & login** – open the app; the splash screen sends you to login. Show validation errors and "Forgot password?".
2. **Owner sign-up** – create an owner account (show the birthdate calendar and role dropdown). You land on Owner Home.
3. **Categories** – open Categories and tap **Load sample data** (5 categories, 10 items). Add one more category, e.g. "Grips".
4. **Equipment** – open Equipment. Add an item with a barcode, price, quantity and image URL. Edit its price, then delete it after the confirmation dialog. Point out that the list updates live.
5. **Logout**, then **sign up as a player** with "Remember me" checked.
6. **Browse** – tap Rackets in the category grid, open a racket's details.
7. **Search** – type "ball" to filter; tap the mic and say "shoes"; tap the scanner and scan (or type) `6221000000011` to open the Bullpadel racket.
8. **Cart** – add 2 rackets and 1 pack of balls. In the cart, use + / − (+ stops at stock), remove an item, and watch the total update.
9. **Submit** – confirm the dialog; show the confirmation screen and the empty cart. Open **My Rentals** (history icon).
10. **Refresh the app** – "Remember me" takes you straight to Player Home.
11. **Owner report** – log in as the owner, open **Transaction Report** for today. Show player name, items, totals and the rentals / returns / revenue summary.
12. **Return** – tap **Mark as returned**; the status changes and the stock goes back up in Equipment.
