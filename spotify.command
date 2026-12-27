#!/bin/bash

APP="$HOME/Applications/Spotify.app"
DOWNLOAD="$HOME/Downloads/Spotify.dmg"

clear && clear
echo "Spicetify downloader"
echo "This also redownloads spotify"
sleep 1
echo "3"
sleep 1
clear && clear
echo "Spicetify downloader"
echo "This also redownloads spotify"
sleep 1
echo "2"
sleep 1
clear && clear
echo "Spicetify downloader"
echo "This also redownloads spotify"
sleep 1
echo "1"
sleep 1
clear && clear
echo "Starting..."
rm -rf $APP
curl -L "https://download.scdn.co/Spotify.dmg" -o ~/Downloads/Spotify.dmg
diskutil image attach ~/Downloads/Spotify.dmg
cp -R "/Volumes/Spotify/Spotify.app" "$HOME/Applications/"
diskutil eject "/Volumes/Spotify"
codesign --verify --deep --strict "$APP"
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

open "$APP"
Read -r -p "Wait for Spotify to fully load before continue (press return/continue on keyboard)"
osascript -e 'quit app "Spotify"'
sleep 3

echo "Downloading spicetify..."
rm -rf $HOME/.spicetify/
rm -rf $HOME/.config/spicetify 
curl -fsSL https://raw.githubusercontent.com/spicetify/cli/main/install.sh | sh
spicetify config spotify_path "$HOME/Applications/Spotify.app/Contents/Resources"
spicetify config prefs_path "$HOME/Library/Application Support/Spotify/prefs"
spicetify backup
spicetify apply
sleep 3
rm -rf $DOWNLOAD
rm -rf $HOME/install.log
codesign --verify --deep --strict "$APP"
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

mkdir -p ~/.config/spicetify/Extensions
curl -fL "https://raw.githubusercontent.com/rxri/spicetify-extensions/main/adblock/adblock.js" -o ~/.config/spicetify/Extensions/adblock.js
spicetify config extensions adblock.js
spicetify apply

clear && clear
echo "-Finished-"
echo ""
echo "Press your F4 button on your keyboard and search up 'spotify' to launch or just launch the way you usually"
exit 1 
