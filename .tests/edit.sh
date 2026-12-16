# Edit a RAiD through raid-api by adding a suffix to its first title.

set -euo pipefail
. "$(dirname "$0")/common.sh"
FROM_ID="${1:-$(read -erp 'Existing ID (enter to use the default: '${DEFAULT_FROM_ID}'):' v; echo "${v:-$DEFAULT_FROM_ID}")}"

SUFFIX=${2:- (edited)}
API=${3:-$DEFAULT_API}
ask_token

# 1: read the current record (with its version)
api GET "/raid/$FROM_ID" "current $FROM_ID"
say "   GET $FROM_ID $CODE"
expect 200

# 2: the whole record with the edited title
request=$(printf '%s' "$BODY" | jq --arg s "$SUFFIX" '.title[0].text += $s')

# 3: update (pass: 200)
api PUT "/raid/$FROM_ID" "edit $FROM_ID" "$request"
say "   PUT $FROM_ID $CODE"
expect 200

# 4: print the FROM_ID and the new version
printf '%s' "$BODY" | jq -r --arg h "$FROM_ID" '"\($h) version \(.identifier.version)"'