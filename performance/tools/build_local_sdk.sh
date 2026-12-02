#!/bin/bash
#
#  build_local_sdk.sh: builds VizbeeKit from a Remote_SDK_iOS checkout into a local Swift package, so a sample app
#  build can use an SDK branch that is not released (for example perf/ios-6.10.0-allfixes).
#  The performance/vizbee-sdk-local branch of the sample app uses the package at ../perf-sdk-builds/vizbee-allfixes-6100
#  (next to the sample app checkout).
#
#  Usage: ./build_local_sdk.sh <Remote_SDK_iOS checkout> <output package dir>
#
set -eu
SRC=$(cd "$1" && pwd); OUT=$2
ARCHIVE=$(mktemp -d)/VizbeeKit-iphoneos.xcarchive
cd "$SRC/VizbeeKit"
xcodebuild archive -workspace VizbeeKit.xcworkspace -scheme VizbeeKit -sdk iphoneos -configuration Release \
    -archivePath "$ARCHIVE" BUILD_LIBRARY_FOR_DISTRIBUTION=YES SKIP_INSTALL=NO DEPLOYMENT_POSTPROCESSING=YES \
    STRIP_STYLE=non-global DEBUG_INFORMATION_FORMAT=dwarf-with-dsym GCC_GENERATE_DEBUGGING_SYMBOLS=YES > "$ARCHIVE.log" 2>&1 \
    || { echo "archive failed, see $ARCHIVE.log"; exit 1; }
rm -rf "$OUT"; mkdir -p "$OUT"
xcodebuild -create-xcframework -framework "$ARCHIVE/Products/Library/Frameworks/VizbeeKit.framework" \
    -debug-symbols "$ARCHIVE/dSYMs/VizbeeKit.framework.dSYM" -output "$OUT/VizbeeKit.xcframework" > /dev/null
cat > "$OUT/Package.swift" <<'SWIFT'
// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "VizbeeKit",
    platforms: [.iOS(.v15)],
    products: [.library(name: "VizbeeKit", targets: ["VizbeeKit"])],
    targets: [.binaryTarget(name: "VizbeeKit", path: "VizbeeKit.xcframework")])
SWIFT
echo "built $OUT from $(git -C "$SRC" rev-parse --abbrev-ref HEAD) $(git -C "$SRC" rev-parse --short HEAD)"
