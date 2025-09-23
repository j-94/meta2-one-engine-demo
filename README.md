# Meta² One-Engine Milestone

This repository captures the September 2025 milestone where the Meta² runtime spins up `one-engine`, synthesises a toy API from natural language, and executes it end-to-end. It serves as the living receipt for the demo flow that now backs the broader Meta² AgentOps stack.

## What lives here
- `docs/` – narrative for the milestone and a checklist of the gates exercised.
- `scripts/` – a standalone helper that can drive the conversation demo against a local `one-engine` checkout.
- `logs/` – canonical output from a successful run, useful for regression review or onboarding.

## Quickstart
1. Install dependencies for `one-engine` (`cargo`, `rustup`, `jq`).
2. Clone this repo alongside (or point to) the `one-engine` project that exposes the `/conversation` API.
3. Run `./scripts/conversation_demo.sh` (it defaults to `../one-engine`; override with `ENGINE_DIR=/path/to/one-engine`).
4. Inspect `logs/demo_run.log` for the captured branch id, API creation payload, and call response.

## Why it matters
- Demonstrates the Meta² Ask/Act loop: natural-language prompt → intent parsing → ephemeral API synthesis → execution.
- Validates operational gates: health probing, port hygiene, deterministic receipts, and teardown.
- Provides a sharable artifact for stakeholders while we stand up the broader GitHub org structure.

Keep this repo small and focused—future milestones should fork or branch from here with explicit diffs to the receipts.
