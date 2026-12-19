# Personal Task Manager Starter Project

Beginner-friendly Flutter + Express + MongoDB project.

## Run backend
- Install Node.js and MongoDB.
- Copy `backend/.env.example` to `backend/.env`.
- Set a strong JWT_SECRET and your MongoDB URI.
- `cd backend`
- `npm install`
- `npm run dev`

## Run Flutter
- `cd flutter_app`
- `flutter pub get`
- Update API URL in `lib/api.dart` if using a physical phone.
- `flutter run`

## Features
- Register, login, logout
- User-specific task CRUD
- Complete/reopen tasks
- Priority and due date/time
- Search and status/priority filters
- Pending/completed/overdue/upcoming counts
- Profile update and password change

All task operations are protected by JWT and scoped to the authenticated user's ID on the backend.

This is a learning starter, not a production deployment. Add HTTPS, rate limiting, stronger validation, token refresh/revocation, automated tests and secure deployment configuration before production use.
