# Team map — backend ownership

Derived from the responsibility sheet (`photo_2026-12-07_09-44-38.jpg`). Admin is web-only and is not part of this repository's mobile API.

| Person | Owns in `backend/` | Notes |
|---|---|---|
| **Imboravath** | `database/data/stores.json`, `app/Support/Dataset.php`, `config/tumnenh.php`, `docs/`, repository rules | Owns the JSON dataset and its Supabase import. Keep the dataset shape stable; the API contract depends on it. |
| **Voeun Rithy** | `app/Http/Middleware/`, `app/Http/Controllers/Api/AuthController.php`, `app/Support/TokenStore.php`, `app/Support/AuthUser.php`, `bootstrap/app.php`, `routes/api.php` | Server flow, auth, validation, middleware. Admin auth/dashboard live in the web project, not here. |
| **Heng Mey Mey · Bonnaroth · Chakriya** | `app/Repositories/Contracts/`, `app/Repositories/Json/`, `app/Repositories/Supabase/`, `app/Http/Controllers/Api/Customer/`, `app/Http/Controllers/Api/Owner/` | Buyer + restaurant owner backend logic, query presets, API integration. Implement each contract twice: JSON now, Supabase later. |
| **Kimpheng · Vireak** | `app/Http/Controllers/Api/Driver/`, `app/Support/JobStatus.php`, `app/Support/OrderStatus.php`, deployment + env, opening-shop policy form | Deliverer server logic, dev ops, Google Form policy flow, reusable helpers. Buyer/owner server logic shared with the previous pod. |

## Shared rules

1. Controllers never touch `Dataset`, `LocalStore`, or Eloquent directly. They depend on a contract.
2. Every new endpoint needs: route in `routes/api.php`, controller method, contract method, JSON implementation, Supabase implementation.
3. Status changes go through `OrderStatus` / `JobStatus`. No ad-hoc strings.
4. Prices are recalculated server-side. The client sends product ids and quantities only.
5. Admin endpoints are out of scope for this API.

## Not started here

- Supabase migrations and RLS policies
- Google Form submission callback
- push notifications (FCM/APNs)
- payment gateway webhooks
