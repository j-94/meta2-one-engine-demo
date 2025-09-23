#!/usr/bin/env bash
set -euo pipefail

ENGINE_DIR=${ENGINE_DIR:-"../one-engine"}
HOST=${HOST:-"127.0.0.1"}
PORT=${PORT:-"7777"}
ADDR="${HOST}:${PORT}"
BASE_URL="http://${ADDR}"
LOG_FILE=${LOG_FILE:-$(mktemp /tmp/one_engine_demo.XXXXXX.log)}

cleanup() {
  if [[ -n "${SERVER_PID:-}" ]]; then
    kill "${SERVER_PID}" >/dev/null 2>&1 || true
    wait "${SERVER_PID}" 2>/dev/null || true
  fi
}
trap cleanup EXIT

if [[ ! -d "$ENGINE_DIR" ]]; then
  echo "[error] ENGINE_DIR '$ENGINE_DIR' not found" >&2
  exit 1
fi

echo "[meta2] using ENGINE_DIR=$ENGINE_DIR" >&2
pushd "$ENGINE_DIR" >/dev/null

if ! command -v jq >/dev/null 2>&1; then
  echo "[error] jq is required (install via brew, apt, etc.)" >&2
  exit 1
fi

if lsof -ti :"$PORT" >/dev/null 2>&1; then
  echo "[error] something is already listening on $ADDR" >&2
  exit 1
fi

echo "[meta2] starting engine (logs: $LOG_FILE)"
cargo run >"$LOG_FILE" 2>&1 &
SERVER_PID=$!

for _ in {1..30}; do
  if curl -s "$BASE_URL/healthz" >/dev/null 2>&1; then
    break
  fi
  sleep 0.2
done

if ! curl -s "$BASE_URL/healthz" >/dev/null 2>&1; then
  echo "[error] engine failed to start; inspect $LOG_FILE" >&2
  exit 1
fi

echo "[meta2] engine is live"

BRANCH_JSON=$(curl -s -X POST "$BASE_URL/conversation" \
  -H 'content-type: application/json' \
  -d '{"label":"demo"}')
BRANCH_ID=$(jq -r '.branch_id' <<<"$BRANCH_JSON")

echo "[meta2] branch id: $BRANCH_ID"

DEFINE_PROMPT='Define a simple API named "echo" that accepts a single parameter "text" and returns it unmodified.'
DEFINE_PAYLOAD=$(jq -n --arg prompt "$DEFINE_PROMPT" '{prompt:$prompt}')
DEFINE_JSON=$(curl -s -X POST "$BASE_URL/conversation/$BRANCH_ID/prompt" \
  -H 'content-type: application/json' \
  -d "$DEFINE_PAYLOAD")

echo "[meta2] definition response:"
echo "$DEFINE_JSON" | jq

CALL_PROMPT="Call the API 'echo' with text='Hello, World'"
CALL_PAYLOAD=$(jq -n --arg prompt "$CALL_PROMPT" '{prompt:$prompt}')
CALL_JSON=$(curl -s -X POST "$BASE_URL/conversation/$BRANCH_ID/prompt" \
  -H 'content-type: application/json' \
  -d "$CALL_PAYLOAD")

echo "[meta2] call response:"
echo "$CALL_JSON" | jq

echo "[meta2] demo completed"

popd >/dev/null
