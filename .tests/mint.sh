# Mint a RAiD through raid-api as a copy of an existing RAiD, with a new title.

set -euo pipefail
. "$(dirname "$0")/common.sh"
TITLE=${1:-Test API mint ($RUN_STAMP)}
FROM_ID="${1:-$(read -erp 'Existing ID (enter to use the default: '${DEFAULT_FROM_ID}'):' v; echo "${v:-$DEFAULT_FROM_ID}")}"
API=${3:-$DEFAULT_API}
ask_token

# 1: read the source RAiD (401: token expired or mistyped; 403: not your Service Point)
api GET "/raid/$FROM_ID" "source $FROM_ID"
say "   GET $FROM_ID $CODE"
expect 200

# 2: copy without identifier and metadata (raid-api sets them), new title
request=$(printf '%s' "$BODY" | jq --arg t "$TITLE" 'del(.identifier, .metadata) | .title[0].text = $t')

# 3: mint (pass: 201; a 400 lists the invalid fields)
api POST /raid/ "mint \"$TITLE\"" "$request"
say "   POST $CODE"
expect 201

# 4: print the new handle (identifier.id ends with <prefix>/<suffix>)
printf '%s' "$BODY" | jq -r '.identifier.id' | sed -E 's#.*/([^/]+/[^/]+)$#\1#'