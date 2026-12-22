# Productivity OS — iOS & Apple Platforms Makefile
#
# Compatible with GNU Make 3.81 (macOS default) and BSD Make.
# Run `make help` from `apps/ios/` to see available targets.

PROJECT = ProductivityOS.xcodeproj
SCHEME = ProductivityOS
BUNDLE_ID = com.productivityos.app
DERIVED_DATA = .build/DerivedData
APP_PATH = $(DERIVED_DATA)/Build/Products/Debug-iphonesimulator/ProductivityOS.app

# Optional simulator name override, e.g.: make run SIMULATOR="iPhone 16 Pro"
SIMULATOR ?=

.PHONY: help run build test open clean

help:
	@printf '%s\n' \
		'Productivity OS (iOS) Makefile' \
		'' \
		'Targets:' \
		'  run    Resolve/boot an iOS Simulator, build, install, and launch $(SCHEME)' \
		'  build  Build $(SCHEME) for generic iOS Simulator' \
		'  test   Run Swift package unit tests (swift test)' \
		'  open   Open $(PROJECT) in Xcode' \
		'  clean  Remove Xcode DerivedData ($(DERIVED_DATA))' \
		'  help   Show this help message' \
		'' \
		'Examples:' \
		'  make run' \
		'  make run SIMULATOR="iPhone 16 Pro"' \
		'  make build' \
		'  make test'

run:
	@set -e; \
	RESOLVED=$$(xcrun simctl list devices available -j | SIMULATOR="$(SIMULATOR)" python3 -c "$$(printf '%s\n' \
		'import json, os, re, sys' \
		'raw = sys.stdin.read()' \
		'if not raw.strip():' \
		'    sys.stderr.write("Error: empty output from xcrun simctl.\n")' \
		'    sys.exit(1)' \
		'data = json.loads(raw)' \
		'target = os.environ.get("SIMULATOR", "").strip()' \
		'def ios_version(runtime):' \
		'    if "iOS" not in runtime:' \
		'        return None' \
		'    m = re.search(r"iOS[- ](\d+(?:[-.]\d+)*)", runtime)' \
		'    if not m:' \
		'        return (0,)' \
		'    return tuple(int(p) for p in re.split(r"[-.]", m.group(1)))' \
		'candidates = []' \
		'for runtime, devices in data.get("devices", {}).items():' \
		'    ver = ios_version(runtime)' \
		'    if ver is None:' \
		'        continue' \
		'    for d in devices:' \
		'        if not d.get("isAvailable", True):' \
		'            continue' \
		'        name = d.get("name", "")' \
		'        dtype = d.get("deviceTypeIdentifier", "")' \
		'        if "iPhone" not in name and "iPhone" not in dtype:' \
		'            continue' \
		'        booted = 1 if d.get("state") == "Booted" else 0' \
		'        candidates.append((booted, ver, name, d["udid"]))' \
		'if not candidates:' \
		'    sys.stderr.write("Error: no available iPhone simulator found.\n")' \
		'    sys.exit(1)' \
		'if target:' \
		'    matched = [c for c in candidates if c[2] == target]' \
		'    if not matched:' \
		'        matched = [c for c in candidates if c[2].lower() == target.lower()]' \
		'    if not matched:' \
		'        names = ", ".join(sorted(set(c[2] for c in candidates)))' \
		'        sys.stderr.write("Error: no available iPhone simulator matching SIMULATOR=\"%s\". Available: %s\n" % (target, names))' \
		'        sys.exit(1)' \
		'    matched.sort(key=lambda c: (c[0], c[1]), reverse=True)' \
		'    chosen = matched[0]' \
		'else:' \
		'    booted = [c for c in candidates if c[0] == 1]' \
		'    if booted:' \
		'        booted.sort(key=lambda c: c[1], reverse=True)' \
		'        chosen = booted[0]' \
		'    else:' \
		'        candidates.sort(key=lambda c: (c[1], c[2]), reverse=True)' \
		'        chosen = candidates[0]' \
		'print("%s|%s" % (chosen[3], chosen[2]))' \
	)"); \
	UDID=$${RESOLVED%%|*}; \
	SIM_NAME=$${RESOLVED#*|}; \
	echo "Using simulator: $$SIM_NAME ($$UDID)"; \
	xcrun simctl boot "$$UDID" 2>/dev/null || true; \
	xcrun simctl bootstatus "$$UDID" -b; \
	open -a Simulator; \
	xcodebuild \
		-project $(PROJECT) \
		-scheme $(SCHEME) \
		-destination "id=$$UDID" \
		-derivedDataPath $(DERIVED_DATA) \
		build; \
	xcrun simctl install "$$UDID" "$(APP_PATH)"; \
	xcrun simctl launch "$$UDID" $(BUNDLE_ID)

build:
	xcodebuild \
		-project $(PROJECT) \
		-scheme $(SCHEME) \
		-destination "generic/platform=iOS Simulator" \
		-derivedDataPath $(DERIVED_DATA) \
		build

test:
	swift test

open:
	open $(PROJECT)

clean:
	rm -rf $(DERIVED_DATA)
