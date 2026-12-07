# TumNenh Backend

Laravel 12 API for the three mobile roles: **customer (buyer)**, **restaurant owner**, and **deliverer**. Admin stays a separate web dashboard and is not part of this API.

Today the API runs entirely on the bundled JSON dataset plus `storage/app/local/*.json` writes. Supabase Postgres + Storage sit behind the same repository contracts and switch on with one env value.

## Stack

| Layer | Choice |
|---|---|
| Runtime | PHP 8.3 |
| Framework | Laravel 12 |
| Auth | Opaque bearer tokens (`TokenStore`) — swap to Sanctum when Supabase lands |
| Data now | `database/data/stores.json` + local JSON writes |
| Data later | Supabase Postgres via `App\Repositories\Supabase\*` |
| Files later | Supabase Storage (`supabase` disk, S3-compatible) |

## Run

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan serve --host=0.0.0.0 --port=8000
```

Base URL: `http://localhost:8000/api`

```bash
curl http://localhost:8000/api
curl "http://localhost:8000/api/v1/catalog/stores?q=soup&sort=rating&per_page=5"
```

## Demo accounts

Seed file: `database/data/users.json`. Password for every account: `password`.

| Role | Phone | Linked store |
|---|---|---|
| customer | `+855100000001` | — |
| customer | `+855100000011` | — |
| owner | `+855100000002` | `MS1772901734677389312` (S Cafe) |
| driver | `+855100000003` | — |

OTP demo: any phone, code `123456` (`TUMNEH_OTP_DEMO_CODE`).

```bash
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d "{\"phone\":\"+855100000002\",\"password\":\"password\"}"
```

Every protected call uses `Authorization: Bearer <token>`.

## Response envelope

Success:

```json
{ "ok": true, "data": { }, "meta": { } }
```

Failure:

```json
{ "ok": false, "error": { "code": "invalid_transition", "message": "...", "details": [] } }
```

Validation failures return Laravel's `422` through `ForceJsonResponse`, so clients always receive JSON.

## Directory map

```text
backend/
├── app/
│   ├── Http/
│   │   ├── Controllers/
│   │   │   ├── Controller.php
│   │   │   └── Api/
│   │   │       ├── AuthController.php              register · login · OTP · logout · me
│   │   │       ├── PublicCatalogController.php     stores · store · menu
│   │   │       ├── Customer/
│   │   │       │   ├── CustomerProfileController.php
│   │   │       │   ├── CustomerOrderController.php  index · quote · store · show · cancel
│   │   │       │   └── CustomerAddressController.php
│   │   │       ├── Owner/
│   │   │       │   ├── Concerns/ResolvesOwnerStore.php
│   │   │       │   ├── OwnerStoreController.php
│   │   │       │   ├── OwnerMenuController.php
│   │   │       │   ├── OwnerOrderController.php
│   │   │       │   ├── OwnerPromotionController.php
│   │   │       │   ├── OwnerReviewController.php
│   │   │       │   └── OwnerAnalyticsController.php
│   │   │       └── Driver/
│   │   │           ├── DriverJobController.php
│   │   │           ├── DriverEarningsController.php
│   │   │           ├── DriverProfileController.php
│   │   │           └── DriverDocumentController.php
│   │   └── Middleware/
│   │       ├── AuthenticateApiToken.php             bearer token → AuthUser
│   │       ├── EnsureUserRole.php                   role:customer|owner|driver
│   │       └── ForceJsonResponse.php
│   ├── Models/                                      Eloquent map for the Supabase tables
│   │   ├── User.php · Store.php · Product.php
│   │   ├── Order.php · OrderItem.php · Address.php
│   │   └── DriverJob.php · Promotion.php · Review.php
│   ├── Providers/
│   │   ├── AppServiceProvider.php
│   │   └── RepositoryServiceProvider.php            DATA_SOURCE swap point
│   ├── Repositories/
│   │   ├── Contracts/                               the only thing controllers see
│   │   │   ├── StoreRepositoryInterface.php
│   │   │   ├── UserRepositoryInterface.php
│   │   │   ├── OrderRepositoryInterface.php
│   │   │   └── DriverRepositoryInterface.php
│   │   ├── Json/                                    working implementation
│   │   │   ├── JsonStoreRepository.php
│   │   │   ├── JsonUserRepository.php
│   │   │   ├── JsonOrderRepository.php
│   │   │   └── JsonDriverRepository.php
│   │   └── Supabase/                                same interfaces, not wired yet
│   └── Support/
│       ├── ApiResponse.php                           envelope helpers
│       ├── AuthUser.php                              request principal
│       ├── Dataset.php                               reads stores.json once
│       ├── LocalStore.php                            locked JSON read/write
│       ├── TokenStore.php                            issue · resolve · revoke
│       ├── OrderStatus.php                           statuses + owner transitions
│       └── JobStatus.php                             deliverer transitions
├── bootstrap/
│   ├── app.php                                       routing + middleware aliases
│   ├── providers.php
│   └── cache/
├── config/
│   ├── app.php · auth.php · cache.php · cors.php
│   ├── database.php · filesystems.php · hashing.php
│   ├── logging.php · queue.php · services.php
│   ├── session.php · view.php
│   └── tumnenh.php                                   domain switches
├── database/
│   └── data/
│       ├── stores.json                               972-store catalog (read-only)
│       ├── users.json                                demo accounts per role
│       ├── orders.json                               seed orders
│       ├── driver_jobs.json                          seed jobs + online state
│       └── README.md
├── public/index.php
├── routes/
│   ├── api.php
│   └── console.php
├── storage/
│   ├── app/local/                                    writable JSON state
│   ├── framework/                                    cache · sessions · views
│   └── logs/
├── artisan
├── composer.json
└── .env.example
```

## Route map

All routes are under `/api/v1`.

### Public

| Method | Path |
|---|---|
| POST | `auth/register` |
| POST | `auth/login` |
| POST | `auth/otp/verify` |
| POST | `auth/forgot-password` |
| GET | `catalog/stores` |
| GET | `catalog/stores/{store_no}` |
| GET | `catalog/stores/{store_no}/menu` |

### Any role

| Method | Path |
|---|---|
| GET | `auth/me` |
| POST | `auth/logout` |

### Customer — `role:customer`

| Method | Path |
|---|---|
| GET · PATCH | `customer/profile` |
| GET · POST | `customer/orders` |
| GET | `customer/orders/{order}` |
| POST | `customer/orders/{order}/cancel` |
| POST | `customer/cart/quote` |
| GET · POST | `customer/addresses` |
| PATCH · DELETE | `customer/addresses/{address}` |

`customer/cart/quote` and `customer/orders` recalculate every price from the catalog. The client never sends money.

### Owner — `role:owner`

| Method | Path |
|---|---|
| GET · PATCH | `owner/store` |
| PATCH | `owner/store/status` |
| GET · POST | `owner/menu` |
| PATCH · DELETE | `owner/menu/{product}` |
| PATCH | `owner/menu/{product}/availability` |
| GET | `owner/orders` |
| GET | `owner/orders/{order}` |
| PATCH | `owner/orders/{order}/status` |
| GET · POST | `owner/promotions` |
| GET | `owner/reviews` |
| POST | `owner/reviews/{review}/reply` |
| GET | `owner/analytics/summary` |

Owner routes resolve the store from the signed-in account (`store_no` on the user). No store id is accepted from the client.

### Deliverer — `role:driver`

| Method | Path |
|---|---|
| GET | `driver/profile` |
| PATCH | `driver/status` |
| GET | `driver/jobs` |
| GET | `driver/jobs/{job}` |
| POST | `driver/jobs/{job}/accept` |
| POST | `driver/jobs/{job}/advance` |
| GET | `driver/earnings` |
| GET · POST | `driver/documents` |

Job status transitions are enforced in `JobStatus`; order status is synced in `DriverJobController`.

## Implemented vs bone

Working against JSON today:

- auth (register, login, OTP, logout, me)
- catalog search / store / menu
- customer profile, orders, server-side quote, cancel, address book
- owner store read, open/closed toggle, menu read, menu availability toggle, orders + status transitions, analytics summary
- deliverer jobs, accept, advance, earnings, online toggle, document list

Bone endpoints return `501 not_implemented` until Supabase is wired:

- store profile update
- menu create / update / delete
- promotion creation
- review reply
- document upload

They exist so the mobile client already targets the final URLs.

## Switch to Supabase

1. Fill the `SUPABASE_*` values in `.env`.
2. Implement the four classes in `app/Repositories/Supabase/`.
3. Set `DATA_SOURCE=supabase`.

Nothing in the controllers changes. `RepositoryServiceProvider` is the only file that chooses an implementation.

## Dataset note

The upstream catalog stores Khmer names as runs of `?` (for example `"S Cafe - ??? ??????"`). The JSON repository keeps English `name` and drops fields that are two or more `?` so the UI never renders mojibake. Fix the source export before the Supabase import.
