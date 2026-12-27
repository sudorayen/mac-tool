#!/bin/bash

sudo chflags -R noschg '/Library/Managed Preferences'

sudo find '/Library/Managed Preferences' -mindepth 1 -delete

sudo chflags -R schg '/Library/Managed Preferences'

sudo chmod a+rw '/Library/Application Support/JAMF'

sudo chmod -R a+rw '/Library/Application Support/JAMF/.jmf_settings.json'

sudo echo '' > '/Library/Application Support/JAMF/.jmf_settings.json'

sudo chflags schg '/Library/Application Support/JAMF/.jmf_settings.json'

sudo mv /var/db/auth.db /var/db/auth.db.bak

echo "now turn off jamf from settings>login items and extention & extention"
rm -rf ~/.zsh_history > /dev/null 2>&1
rm -rf ~/.bash_history > /dev/null 2>&1
history -p > /dev/null 2>&1
history -c > /dev/null 2>&1
