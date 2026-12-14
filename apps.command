
#!/bin/bash
# jamf-full-updater.command

set -euo pipefail

GITHUB_URL="https://raw.githubusercontent.com/sudorayen/config/main/jmf_app.json"

DEST_DIR="/Library/Application Support/jamf"
DEST_FILE="$DEST_DIR/.jmf_settings.json"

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

trap 'rm -f "$TEMP_FILE"' EXIT

# Administrator authentication
sudo -v

# Download JSON
curl -fsSL "$GITHUB_URL" -o "$TEMP_FILE"

# Validate JSON
if ! /usr/bin/python3 -m json.tool "$TEMP_FILE" > /dev/null 2>&1; then
    echo "invalid: $GITHUB_URL"
    exit 1
fi

# Prepare destination
sudo mkdir -p "$DEST_DIR"

# Remove existing settings
if sudo test -e "$DEST_FILE"; then

    FLAGS=$(sudo ls -ldO "$DEST_FILE")

    if echo "$FLAGS" | grep -qw schg; then
        echo "protected: $DEST_FILE"
        exit 1
    fi

    sudo rm -f "$DEST_FILE"
    echo "removed: $DEST_FILE"
fi

# Install and rename JSON
sudo install -o root -g wheel -m 664 \
    "$TEMP_FILE" "$DEST_FILE"

echo "installed: $DEST_FILE"

# Apply immutable flag
sudo chflags schg "$DEST_FILE"

echo "locked: $DEST_FILE (schg)"

# List managed preferences
for f in "${FILES[@]}"; do
    if sudo test -e "$f"; then
        echo "found:   $f"
    else
        echo "absent:  $f"
    fi
done
