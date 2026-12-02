#!/bin/bash
#
#  install_build.sh: stops the sample app on the device, installs a build over it (keeping its data, so the Local
#  Network permission stays granted) and launches it, for the hand-scroll recordings.
#
#  Usage: ./install_build.sh <devicectl device id> <path/to/VizbeeDemo.app>
#  The devicectl id is the "Identifier" column of `xcrun devicectl list devices`.
#
set -eu
DIR=$(cd "$(dirname "$0")/../tools" && pwd)
source "$DIR/device_app.sh"
stop_app "$1"
xcrun devicectl device install app --device "$1" "$2" > /dev/null
xcrun devicectl device process launch --device "$1" "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$2/Info.plist")" > /dev/null
echo "launched $2"
