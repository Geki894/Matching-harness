---
name: geki-dashboard
description: Legacy-disabled Geki dashboard for Mentor Booking. Do not launch or rely on the Geki dashboard.
---

## Project override — legacy disabled

Use Git log, Git status, and the application itself for progress. Do not launch the local Geki dashboard. The instructions below are historical and must not be followed.

# Geki Dashboard

Run:

```powershell
node .geki/runtime/dashboard.mjs --port 4178
```

The server binds only to `127.0.0.1`, exposes GET endpoints, reads local state and read-only `gh` results, and never retries, merges, edits state, or controls an agent. If GitHub authentication is unavailable, show local progress and label GitHub state unavailable.
