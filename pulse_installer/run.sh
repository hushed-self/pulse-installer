#!/bin/sh
# Pulse installer app: fetch the private Pulse repository and run install/ha-install.py against /homeassistant (= /config).
# The GitHub token and the passphrase come from this app's options; the passphrase is removed from the options after use.
set -e
O=/data/options.json
REPO=$(jq -r .repository "$O" | sed -E 's#^https?://##; s#\.git$##'); BRANCH=$(jq -r .branch "$O")
TOKEN=$(jq -r .github_token "$O"); PASS=$(jq -r '.passphrase // ""' "$O")
DRY=$(jq -r .dry_run "$O"); OVER=$(jq -r .overwrite_secrets "$O")
[ -n "$REPO" ] || { echo "Set 'repository' (for example github.com/you/pulse) in the app's Configuration tab."; exit 1; }
echo "Fetching $REPO ($BRANCH)"
rm -rf /tmp/pulse
git clone --quiet --depth 1 --branch "$BRANCH" "https://x-access-token:${TOKEN}@${REPO}.git" /tmp/pulse 2>&1 | sed "s/${TOKEN:-NO_TOKEN}/***/g" || true
[ -f /tmp/pulse/install/ha-install.py ] || { echo "Could not fetch the repository. Check 'repository', 'branch' and 'github_token' (read access to Contents)."; exit 1; }
echo "Repository version $(cat /tmp/pulse/VERSION 2>/dev/null || echo '?'), commit $(git -C /tmp/pulse rev-parse --short HEAD)"
ARGS="--src /tmp/pulse --config /homeassistant"
[ "$DRY" = "true" ] && ARGS="$ARGS --dry-run"
[ "$OVER" = "true" ] && ARGS="$ARGS --overwrite-secrets"
RC=0
if [ -n "$PASS" ]; then
  printf '%s\n' "$PASS" | python3 /tmp/pulse/install/ha-install.py $ARGS --passphrase-stdin || RC=$?
  # forget the passphrase: write the options back without it
  OPTS=$(jq -c '.passphrase = ""' "$O")
  curl -s -o /dev/null -w '' -X POST -H "Authorization: Bearer $SUPERVISOR_TOKEN" -H "Content-Type: application/json" \
      --data "{\"options\": $OPTS}" http://supervisor/addons/self/options && echo "(the passphrase was removed from the app's options)"
else
  python3 /tmp/pulse/install/ha-install.py $ARGS || RC=$?
fi
rm -rf /tmp/pulse
[ "$DRY" = "true" ] && [ $RC -eq 0 ] && echo "This was a DRY RUN. Turn off 'dry_run' in Configuration and start the app again to install."
exit $RC
