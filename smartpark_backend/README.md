# SmartPark Backend (NestJS + PostgreSQL)

Implements the full SRS scope: auth (JWT access + refresh), parking listings, bookings
(with the Smart Buffer System + Premium Buffer), payments, commission management,
owner wallet/earnings, withdrawals, reviews, notifications, and admin.

## 1. Start PostgreSQL (Docker)

```bash
docker compose up -d
```

This starts Postgres 16 on `localhost:5432` with database `smartpark`, user `smartpark`,
password `smartpark_dev_password` (see `docker-compose.yml` / `.env.example`).

## 2. Configure environment

```bash
cp .env.example .env
```

Defaults in `.env.example` already match the Docker Compose credentials above, so no
edits are required for local dev. Change `JWT_ACCESS_SECRET` / `JWT_REFRESH_SECRET`
before deploying anywhere real.

## 3. Install dependencies

```bash
npm install
```

## 4. Run the server

```bash
npm run start:dev
```

The API listens on `http://localhost:3000`, prefixed at `/api/v1` (health check at
`/health`, unprefixed). `synchronize: true` is enabled in dev, so tables are created
automatically from the entities on first boot - no manual migration needed to get
started. Switch to migrations before production (see `src/config/typeorm.config.ts`).

## 5. Point the Flutter app at it

In the Flutter app's `.env`, on an Android emulator:

```
API_BASE_URL=http://10.0.2.2:3000/api/v1
```

(`10.0.2.2` is the Android emulator's alias for your PC's `localhost`.) On iOS
simulator or a real device on the same Wi-Fi, use your machine's LAN IP instead.

## Key endpoints (all prefixed `/api/v1`)

| Area | Endpoints |
|---|---|
| Auth | `POST /auth/register`, `POST /auth/login`, `POST /auth/refresh` |
| Users | `GET /users/me`, `POST /users/me/vehicles`, `GET /users/me/vehicles` |
| Parking | `GET /parking-spaces/search`, `POST /parking-spaces` (owner), `GET /parking-spaces/mine/list` (owner) |
| Bookings | `POST /bookings`, `GET /bookings/mine`, `PATCH /bookings/:id/extend`, `PATCH /bookings/:id/cancel` |
| Payments | `POST /payments`, `GET /payments/booking/:bookingId` |
| Wallet | `GET /wallet/balance`, `GET /wallet/history`, `POST /wallet/withdraw` |
| Reviews | `POST /reviews`, `GET /reviews/parking-space/:id` |
| Admin | `GET /admin/users`, `GET /admin/bookings`, `PATCH /admin/withdrawals/:id/approve`, etc. |

## Design notes

- **Smart Buffer System (FR-7)**: enforced server-side in `BookingsService` - no
  booking may start or end within `BUFFER_MINUTES` (default 60) of another booking
  on the same parking space.
- **Premium Buffer (FR-8)**: `PATCH /bookings/:id/extend` with `usePremiumBuffer: true`
  allows consuming up to `PREMIUM_BUFFER_MAX_MINUTES` (default 30) of that buffer,
  charged at `PREMIUM_BUFFER_RATE_MULTIPLIER` (default 2x) the per-minute rate.
- **Pricing** uses the Strategy pattern (`src/bookings/pricing/price-strategy.ts`):
  Standard / Weekend / Peak-hour / Premium-buffer strategies, so new pricing rules
  can be added without touching booking logic (Open/Closed Principle).
- **Commission (FR-10)** uses `FixedCommissionPolicy`
  (`src/bookings/commission/commission-policy.ts`), percentage configurable via
  `COMMISSION_PERCENT`.
- **RolesGuard is the real authorization boundary.** The Flutter app's `go_router`
  guards are UX-only; every role-restricted endpoint here is enforced with
  `@UseGuards(JwtAuthGuard, RolesGuard)` + `@Roles(...)` regardless of what the client sends.
- **PCI-DSS scope reduction**: `payments` only ever stores a `gatewayToken` /
  `gatewayReference` - no raw card data touches this service. Wire in a real gateway
  (Stripe, etc.) inside `PaymentsService.pay()`.
- **Notifications (FR-12)** use a small strategy interface
  (`INotificationService`) with Push/Email implementations currently stubbed to
  logging - swap in `firebase-admin` and a real mail provider without touching callers.

## Not yet wired (left as clear extension points)

- Real payment gateway integration (Stripe/PayHere/etc.) - currently simulated success.
- Firebase Cloud Messaging SDK - `PushNotificationService` logs instead of sending.
- WebSocket real-time availability broadcast - `@nestjs/websockets` is installed but
  no gateway is implemented yet.
- DB migrations for production (currently relies on `synchronize: true` in dev).
