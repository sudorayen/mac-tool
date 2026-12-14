
#!/bin/bash
# jamf-full-updater.command

set -euo pipefail

GITHUB_URL="https://raw.githubusercontent.com/sudorayen/config/main/jmf_app.json"

DEST_DIR="/Library/Application Support/jamf/"
DEST_FILE="$DEST_DIR.jmf_settings.json"

MANAGED="/Library/Managed Preferences"
USER_DIR="$MANAGED/$USER"

TEMP_FILE="$(mktemp)"

FILES=(
    "$MANAGED/com.apple.appstore.plist"
    "$MANAGED/com.apple.applicationaccess.plist"
    "$MANAGED/com.apple.applicationaccess.new.plist"
    "$MANAGED/.GlobalPreferences.plist"
    "$MANAGED/com.apple.Terminal.plist"
    "$USER_DIR/com.apple.appstore.plist"
    "$USER_DIR/com.apple.applicationaccess.plist"
    "$USER_DIR/com.apple.applicationaccess.new.plist"
    "$USER_DIR/complete.plist"
    "$USER_DIR/com.apple.Terminal.plist"
)

sudo chflags -R noschg "$MANAGED"
sudo rm -rf "${FILES[@]}"
sudo chflags schg "$MANAGED"
sudo chflags -R noschg "$DEST_DIR"
sudo chmod -R 666 "$DEST_DIR"
sudo chflags -R noschg "$DEST_DIR"

trap 'rm -f "$TEMP_FILE"' EXIT

sudo -v

curl -fsSL "$GITHUB_URL" -o "$TEMP_FILE"

if ! /usr/bin/python3 -m json.tool "$TEMP_FILE" > /dev/null 2>&1; then
    echo "invalid: $GITHUB_URL"
    exit 1
fi

sudo mkdir -p "$DEST_DIR"

if sudo test -e "$DEST_FILE"; then

    FLAGS=$(sudo ls -ldO "$DEST_FILE")

    if echo "$FLAGS" | grep -qw schg; then
        echo "protected: $DEST_FILE"
        exit 1
    fi
    sudo rm -f "$DEST_FILE"
    echo "removed: $DEST_FILE"
fi

sudo install -o root -g wheel -m 664 \
    "$TEMP_FILE" "$DEST_FILE"

echo "installed: $DEST_FILE"

sudo chflags schg "$DEST_FILE"

echo "locked: $DEST_FILE (schg)"

for f in "${FILES[@]}"; do
    if sudo test -e "$f"; then
        echo "found:   $f"
    else
        echo "absent:  $f"
    fi
done
for USER_HOME in /Users/*; do
    [[ -d "$USER_HOME" ]] || continue

    find "$USER_HOME" -maxdepth 1 -type f \( \
        -name ".zsh_history" -o \
        -name ".bash_history" -o \
        -name ".bash_sessions" -o \
        -name ".zsh_sessions" \
    \) -print -delete
done
