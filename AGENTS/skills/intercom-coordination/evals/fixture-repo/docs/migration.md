# Migration checklist

1. Deploy the schema with `currencyCode` nullable.
2. Backfill `currencyCode` from `currency` for every tenant.
3. Ship the client that reads both names.
4. Drop `currency` after the last old client stops sending it.
