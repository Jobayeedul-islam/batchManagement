<<<<<<< HEAD
# Batch Manager (Flutter + Firebase)

## Setup
1. Install Flutter. In this folder run: `flutter create . --platforms=android` (adds the android/ folder; keeps lib/ and pubspec.yaml).
2. Create a Firebase project. Enable **Authentication > Email/Password** and **Firestore Database**.
3. `dart pub global activate flutterfire_cli` then `flutterfire configure` -> generates `lib/firebase_options.dart`.
4. Paste `firestore.rules` into Firestore > Rules and publish.
5. Set the secret teacher code: Firestore > Start collection `config` > document ID `teacherSignup` > field `code` (string) = your secret code. Only people who know it can sign up as teachers.
6. `flutter pub get && flutter run`

## Usage
- Teacher logs in with email -> creates batches -> adds students (sets each student's password).
- Student logs in with their Student ID + that password and sees only their own details and paid months.
- Teacher taps month chips to mark fees paid/unpaid.
=======
# batchManagement
>>>>>>> 11e4d66f15c5a1b12654d327d369452a9946eae1
