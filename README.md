# Quiz Management App

A Flutter app for schools: admins manage the school, teachers create quizzes, and students take them.

## Features

**Admin**
- Dashboard
- Manage classes, subjects, students and teachers
- Assign teachers to subjects

**Teacher**
- Create quizzes and add questions
- See student results

**Student**
- See the quizzes for their class
- Take quizzes and submit answers

## Tech Stack

- Flutter (Dart)
- PHP and MySQL API: [quiz-backend-](https://github.com/mohamedbashirnux/quiz-backend-)

## How to Run

1. Set up the API and database from [quiz-backend-](https://github.com/mohamedbashirnux/quiz-backend-).
2. Open `lib/api/api.dart` and change `baseUrl` to the address of your API:

   ```dart
   static const String baseUrl = 'http://YOUR-IP/Quiz';
   ```

3. Run the app:

   ```bash
   flutter pub get
   flutter run
   ```
