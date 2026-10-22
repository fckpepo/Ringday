#!/bin/sh
# Xcode 26+ embeds companion watch apps in PlugIns, not Watch/.
# XcodeGen 2.46 keeps only Base and the development region, so the
# regions declared in project.yml are written here after generation.
set -e
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
proj="$root/Ringday.xcodeproj/project.pbxproj"
[ -f "$proj" ] || exit 0
python3 - "$proj" <<'PY'
import pathlib, re, sys
path = pathlib.Path(sys.argv[1])
text = path.read_text()
old = 'dstPath = "$(CONTENTS_FOLDER_PATH)/Watch";'
if old in text:
    text = text.replace(old, 'dstPath = "";')
    text = text.replace("dstSubfolderSpec = 16;", "dstSubfolderSpec = 13;")
regions = """knownRegions = (
				Base,
				"pt-BR",
				en,
				es,
				"zh-Hans",
				ja,
				de,
				fr,
			);"""
text, count = re.subn(r"knownRegions = \([^;]*\);", regions, text, count=1)
if count != 1:
    sys.exit("knownRegions block was not updated")
path.write_text(text)
PY
