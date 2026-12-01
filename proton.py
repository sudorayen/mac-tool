import subprocess
import os
import re
import shutil

feed = "https://protonvpn.com/download/macos/updates/v5/sparkle.xml"
destination = ("/tmp/ProtonVPN.dmg")
mount_point = "/Volumes/ProtonVPN"

url = subprocess.run(
    ["curl", "-fsSL", feed],
    capture_output=True,
    text=True,
    check=True
).stdout

match = re.search(r'https://[^"]+\.dmg', url)

if not match:
    print("Could not find download URL.")
    raise SystemExit(1)

download_url = match.group(0)

print("Downloading Proton VPN...")

subprocess.run([
    "curl", "-fL", "--progress-bar",
    download_url, "-o", destination
], check=True)

print("Download complete")

print("Mounting DMG...")

subprocess.run([
    "hdiutil", "attach", destination,
    "-mountpoint", mount_point,
    "-nobrowse"
], check=True)

try:
    apps = [
        os.path.join(mount_point, item)
        for item in os.listdir(mount_point)
        if item.endswith(".app")
    ]

    if not apps:
        raise FileNotFoundError("No .app found inside DMG.")

    app = apps[0]

    print("Installing Proton VPN...")

    subprocess.run([
        "ditto", app,
        "/Applications/Proton VPN.app"
    ], check=True)

    print("Proton VPN installed")

finally:
    print("Unmounting DMG...")

    subprocess.run([
        "hdiutil", "detach", mount_point
    ], check=False)

print("Done")

a = input("Do you want to lock the app from uninstalling? (y/n)").lower
if a in ("yes", "y"):
    subprocess.run(["sudo", "chflags", "schg", "-R", "/Applications/ProtonVPN.app"])
    print(f"Locked (to revet do \"sudo chflags noschg -R /Applications/ProtonVPN.app\")")
elif a in ("no", "n"):
    subprocess.run(["sudo", "chflags", "noschg", "-R", "/Applications/ProtonVPN.app"])
    print("Left unlocked(to lock later do \"sudo chflags schg -R /Applications/ProtonVPN.app\")")

