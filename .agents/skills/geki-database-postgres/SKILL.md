---
name: geki-database-postgres
description: Pragmatic Supabase/PostgreSQL checklist for Mentor Booking. Use for durable product data and migrations; avoid speculative database hardening and Geki workflows.
---

## Mentor Booking delivery policy — takes priority

- Add a migration only for a durable, user-facing business rule or a real data-integrity defect. Do not add schema/RPC layers solely to satisfy a hypothetical gate.
- Batch related schema changes and test them with one reset of the explicitly identified disposable local database.
- The local Supabase database is the real PostgreSQL schema with disposable test data; migrations are production assets, fixtures are not.
- Prefer existing RPCs and direct SQL migrations. Do not add repositories, wrappers, audit tables, queues, or abstractions unless the active product flow requires them.
- Stop after the agreed vertical slice works. Defer provider integrations, scale work, and security hardening that do not block the current demo to their assigned Epic.
- Never expose server credentials to the browser.

The safety notes below remain useful only where they do not conflict with this policy.

# Geki Database PostgreSQL

Use the ORM/client and migration mechanism approved in Architecture. Existing repositories keep their current tool. Greenfield NestJS normally uses Prisma/PostgreSQL; .NET commonly uses EF Core with the approved PostgreSQL driver, normally Npgsql. Supabase is PostgreSQL hosting plus platform capabilities—not an ORM driver and not a reason to replace sound database boundaries.

## Safety and correctness

- Test schema, constraints, transactions, concurrency-sensitive behavior, and migrations against real PostgreSQL: Docker locally or the explicitly configured Supabase test project.
- Give every test run a unique run ID and scope fixtures/queries to it. Preserve test data by default. Never perform global cleanup on a shared or non-disposable target, even from a broad instruction. A reset/drop is allowed only for a disposable database/schema owned by the run after showing the exact resolved target and receiving explicit confirmation.
- Use native transactions and migrations. Do not add Repository or Unit of Work wrappers merely to conceal the selected ORM.
- When Supabase Auth or Row Level Security is selected, test both allowed and denied paths with representative roles against a configured local Supabase stack or test project; a generic PostgreSQL container cannot prove Supabase-specific behavior. Never use a service-role key in browser code.
- Check indexes and query plans for hot or unbounded paths, define ownership/cascade behavior deliberately, and verify rollback or forward-fix strategy for material migrations.
- Keep credentials in environment variables and redact connection strings from evidence.

Missing test credentials are an interactive clarification, not permission to invent values. Record migration, integration, and API evidence before passing the Story.
