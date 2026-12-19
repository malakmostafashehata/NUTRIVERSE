# NutriVerse - setup after the fixes

## 1. Gemini key (Diet Coach)
1. Create a NEW key in Google AI Studio (the old one was shared in a chat - revoke it).
2. Copy `env.json.example` to `env.json` and paste the key.
3. Run from VS Code with the launch profile **NutriVerse (with Gemini key)**, or:
   `flutter run --dart-define-from-file=env.json`
   (Pressing the plain Run/Play button does NOT pass the key - that was the bug.)

## 2. Firestore rules (needed for products + orders)
`firebase deploy --only firestore:rules`
or paste `firestore.rules` into Firebase Console > Firestore > Rules > Publish.

## 3. New packages
`flutter pub get`  (adds flutter_localizations for Arabic)

## 4. Notes for this version
- Visa: the new "Add new card" page only VALIDATES the card (number check, date, CVV). No payment
  gateway is connected, so nothing is charged. The order keeps only brand + last 4 digits.
- Order: name and phone come from the profile (no Contact box any more).
- Favourites are saved in the account (users/{uid}/favorites/current).
