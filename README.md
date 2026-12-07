# TumNenh

Food delivery platform for Phnom Penh.

## Repository layout

```text
TumNenh/
├── backend/     Laravel 12 API — customer, restaurant owner, deliverer
├── mobile/      Flutter app (default template for now; built from Figma later)
├── datasets/    Source JSON catalog (972 stores)
└── README.md
```

## Roles

| Role | Surface |
|---|---|
| Customer (buyer) | Flutter mobile app |
| Restaurant owner | Flutter mobile app |
| Deliverer | Flutter mobile app |
| Admin | Separate web dashboard — not in this repo |

## Backend

The API is the current focus. It runs on the bundled JSON dataset and switches to Supabase behind the same repository contracts.

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan serve
```

Full route map, demo accounts, response envelope, and directory structure: [`backend/README.md`](backend/README.md).

Quick check:

```bash
curl http://localhost:8000/api
curl http://localhost:8000/api/v1/catalog/stores?per_page=5
```

## Data

`datasets/stores.json` is copied to `backend/database/data/stores.json` and is the read-only catalog. Writable state (users, tokens, orders, jobs, addresses) lands in `backend/storage/app/local/` as JSON until Supabase is connected.

The catalog is UTF-8 and the Khmer names, tags, and promotions are intact — `name_display` is Khmer when the store has one. Responses send `charset=utf-8`; a client that ignores it will show `?????` and that is a client bug, not a data bug.

## Verify

```bash
cd backend
php artisan serve --port=8123
php tests/smoke.php http://127.0.0.1:8123
```

Walks all three roles plus the access-control boundaries.

## Branches

| Branch | Purpose |
|---|---|
| `main` | Stable |
| `feature/backend-skeleton` | This backend skeleton |

Work in `backend/` first. The mobile app will be split per role against the Figma design once the API contract is settled.

## Pulling updates

Read [`docs/GIT-WORKFLOW.md`](docs/GIT-WORKFLOW.md) before your first pull. The short version:

```powershell
git status
git pull --rebase --autostash
```

That command protects uncommitted work. There is a list in that file of the five commands that do not.

## Team ownership

See [`backend/docs/TEAM-MAP.md`](backend/docs/TEAM-MAP.md).
