# Seed data

| File | Role |
|---|---|
| `stores.json` | Shipped catalog dataset — 972 stores with nested products. Read-only. |
| `users.json` | Demo accounts for each mobile role. Password for all: `password`. |
| `orders.json` | Seed orders so the owner dashboard and customer history render on first run. |
| `driver_jobs.json` | Seed delivery jobs + driver online state. |

Writable state is copied into `storage/app/local/*.json` on first write. Deleting that
folder resets the backend to these seeds.
