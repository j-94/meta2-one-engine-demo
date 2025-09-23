# Milestone: One-Engine Conversation Demo

- **Date:** 2025-09-23
- **Scope:** spin up the Rust `one-engine` binary, create a fresh conversation branch, synthesise the `echo` API, and invoke it via the Meta² planner loop.
- **Receipts:**
  - Health: `curl -s http://127.0.0.1:7777/healthz` → `{ "ok": true, "consciousness_active": true }`.
  - Branch: POST `/conversation` → deterministic UUID returned.
  - API synthesis: `CreateApi` intent derived from natural-language prompt.
  - Execution: `CallApi` intent returns `"Hello, World"` payload.
- **Gates touched:** Ask/Act (planner required explicit prompt), Evidence (captured via log), Freshness (health check before act), Caps (no sensitive caps tripped).
- **Operational hygiene:** port 7777 validated clean, process torn down post-run, logs stored under `/tmp/one_engine_demo.*` and mirrored in `logs/`.

## Runbook excerpt
```bash
ENGINE_DIR=../one-engine ./scripts/conversation_demo.sh
```

The script emits a status line with `[meta2]` prefixes and writes detailed command output to a timestamped log in `/tmp/`.

## Next
- Promote this repo into the planned GitHub organisation as the seed documentation.
- Expand receipts to include /bench runs and caps-tooling once those land.
