# Backend setup

1. Install Node.js and MongoDB Community Server, or create a MongoDB Atlas database.
2. Copy `.env.example` to `.env` and update `MONGO_URI` and `JWT_SECRET`.
3. Run `npm install`.
4. Run `npm run dev` (or `npm start`).
5. Open `http://localhost:5000`.

All task routes require `Authorization: Bearer <token>`. Every task query uses both `_id` and the authenticated `userId` for single-task changes, and `userId` for list/create operations.
