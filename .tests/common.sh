# Common setup for runs/ scripts: dev defaults, the run's log file, helpers.

# --- defaults ------------------------------------------------------------
STAGE='dev'
DEFAULT_API=https://api.${STAGE}.raid.alliancecan.ca
DEFAULT_LANDING=https://static.${STAGE}.raid.alliancecan.ca/raids/
DEFAULT_DATACITE=https://api.test.datacite.org/dois
DEFAULT_ISSUER=https://iam.${STAGE}.raid.alliancecan.ca/realms/raid
# RAiD minted in the agency app; minted copies take its metadata (valid contributors)
# DEFAULT_FROM_ID=${1:?ID (format: <prefix>/<suffix>)}
DEFAULT_FROM_ID="10.85485/849c3b2e"

DEFAULT_NS=ccinternal-raid-${STAGE}
DEFAULT_CTX=kestrel-new

# --- The run's log file (set once, by the first script of the run) -----------
RUNS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/" && pwd)"
if [ -z "${RUN_LOG:-}" ]; then
  RUN_STAMP=$(date -u +%Y-%m-%dT%H%M%SZ)
  mkdir -p "$RUNS_DIR/logs"
  RUN_LOG="$RUNS_DIR/logs/$(basename "$0" .sh)_$RUN_STAMP.log"
  export RUN_LOG RUN_STAMP
fi

# logging
say() {
  printf '%s\n' "$*" >&2
  printf '%s\n' "$*" >> "$RUN_LOG"
}

record() {
  printf '\n=== %s ===\n' "$1" >> "$RUN_LOG"
  if printf '%s' "$2" | jq empty 2>/dev/null; then
    printf '%s' "$2" | jq . >> "$RUN_LOG"
  else
    printf '%s\n' "$2" >> "$RUN_LOG"
  fi
}

# get token
ask_token() {
  if [ -z "${RAID_API_TOKEN:-}" ]; then
    read -rsp "API token (agency app > Create API token > Copy API Token): " -n 65536 RAID_API_TOKEN
    echo >&2
    export RAID_API_TOKEN
  fi
}

# api METHOD PATH NAME [BODY]: call raid-api at $API with the token
api() {
  local out
  if [ -n "${4:-}" ]; then record "$3 request ($1 $2)" "$4"; fi
  out=$(curl -sS -w '\n%{http_code}' -X "$1" "$API$2" \
    -H "Authorization: Bearer $RAID_API_TOKEN" -H 'Content-Type: application/json' \
    ${4:+--data-binary "$4"})
  BODY=${out%$'\n'*}
  CODE=${out##*$'\n'}
  record "$3 response ($1 $2: $CODE)" "$BODY"
}

expect() {
  if [ "$CODE" != "$1" ]; then
    say "   FAILED: expected $1, got $CODE. Response (also in the log):"
    printf '%s\n' "$BODY" | jq . >&2 2>/dev/null || printf '%s\n' "$BODY" >&2
    exit 1
  fi
}