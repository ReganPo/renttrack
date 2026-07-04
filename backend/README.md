# RentTrack Backend

Node.js + Express API backed by PostgreSQL. It matches the Flutter app paths in `lib/data/api_client.dart`.

## Setup

1. Create PostgreSQL database:

```sql
create database renttrack;
```

2. Copy env file:

```powershell
copy .env.example .env
```

3. Edit `.env` if your PostgreSQL user/password is different.

4. Install dependencies and prepare data:

```powershell
npm.cmd install
npm.cmd run db:reset
npm.cmd start
```

API runs at:

```text
http://localhost:3000/api
```

For Android emulator, Flutter already points to `http://10.0.2.2:3000/api`.
For a physical Android phone, run Flutter with your computer LAN IP:

```powershell
flutter run --dart-define=API_BASE_URL=http://YOUR_COMPUTER_IP:3000/api
```

## Routes

- `GET /api/health`
- `GET /api/me`
- `GET /api/properties`
- `POST /api/properties`
- `DELETE /api/properties/:id`
- `GET /api/units`
- `POST /api/units`
- `PATCH /api/units/:id`
- `DELETE /api/units/:id`
- `GET /api/tenants`
- `POST /api/tenants`
- `DELETE /api/tenants/:id`
- `GET /api/payments`
- `POST /api/payments`
- `GET /api/summary`
