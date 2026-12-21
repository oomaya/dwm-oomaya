#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cli=$repo_root/scripts/oomaya-config
schema_file=$repo_root/schema/oomaya.schema.json

work=$(mktemp -d "${TMPDIR:-/tmp}/test-oomaya-config.XXXXXX")
cleanup() {
	rm -rf -- "$work"
}
trap cleanup EXIT

fail() {
	printf 'FAIL: %s\n' "$*" >&2
	exit 1
}

assert_eq() {
	local expected=$1 actual=$2 label=$3
	if [[ $expected != "$actual" ]]; then
		fail "$label (expected '$expected', got '$actual')"
	fi
}

# 1. Schema output is valid JSON with expected Draft 2020-12 metadata
"$cli" schema >"$work/schema.json" </dev/null
python3 - "$work/schema.json" "$schema_file" <<'PY'
import json, sys
from pathlib import Path

out = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
src = json.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
assert out == src, "schema command output differs from schema/oomaya.schema.json"
assert out["$schema"] == "https://json-schema.org/draft/2020-12/schema"
for d in ("ThemeDefinition", "PluginManifest", "KeyBinding", "TagKey", "ButtonBinding", "WindowRule"):
    assert d in out["$defs"], f"missing $defs.{d}"
PY

# 2. Lossless migration of real repo config/hotkeys.toml + themes.toml + window-rules.toml
"$cli" migrate \
	--config-dir "$repo_root/config" \
	--builtin-themes "$repo_root/config/themes.toml" \
	-o "$work/oomaya.toml" </dev/null >/dev/null

"$cli" validate --json \
	--builtin-themes "$repo_root/config/themes.toml" \
	"$work/oomaya.toml" >"$work/validate.json" </dev/null

"$cli" resolve \
	--builtin-themes "$repo_root/config/themes.toml" \
	"$work/oomaya.toml" \
	-o "$work/resolved.json" </dev/null

python3 - "$repo_root/config" "$work/oomaya.toml" "$work/validate.json" "$work/resolved.json" <<'PY'
import json, sys, tomllib
from pathlib import Path

cfg_dir = Path(sys.argv[1])
migrated = tomllib.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
val = json.loads(Path(sys.argv[3]).read_text(encoding="utf-8"))
res = json.loads(Path(sys.argv[4]).read_text(encoding="utf-8"))

assert val["ok"] is True, f"validation failed: {val}"
assert val["errors"] == []

hotkeys = tomllib.loads((cfg_dir / "hotkeys.toml").read_text(encoding="utf-8"))
themes = tomllib.loads((cfg_dir / "themes.toml").read_text(encoding="utf-8"))
rules = tomllib.loads((cfg_dir / "window-rules.toml").read_text(encoding="utf-8"))

# Built-in themes must NOT be duplicated into user oomaya.toml
assert "themes" not in migrated, "builtin themes should not be copied into migrated oomaya.toml"

# Legacy hotkeys.toml placed keys/tag_keys/buttons after [vars]
legacy_vars = {
    k: v for k, v in hotkeys.get("vars", {}).items()
    if k not in ("keys", "tag_keys", "buttons")
}
legacy_keys = hotkeys.get("keys", hotkeys.get("vars", {}).get("keys", []))
legacy_tag_keys = hotkeys.get("tag_keys", hotkeys.get("vars", {}).get("tag_keys", []))
legacy_buttons = hotkeys.get("buttons", hotkeys.get("vars", {}).get("buttons", []))

# Deep lossless parity checks
assert res["schema_version"] == 1
assert res["vars"] == legacy_vars
assert res["keys"] == legacy_keys
assert res["tag_keys"] == legacy_tag_keys
assert res["buttons"] == legacy_buttons
assert res["rules"] == rules["rules"]
assert res["appearance"]["theme"] == themes["active"]["theme"]
assert res["appearance"]["borderpx"] == themes["appearance"]["borderpx"]
assert len(res["themes"]) == len(themes["theme"])
PY

# 3. Overwrite protection without --force, succeeds with --force
if "$cli" migrate --config-dir "$repo_root/config" --builtin-themes "$repo_root/config/themes.toml" -o "$work/oomaya.toml" </dev/null 2>/dev/null; then
	fail "migrate should refuse to overwrite existing file without --force"
fi
"$cli" migrate --force --config-dir "$repo_root/config" --builtin-themes "$repo_root/config/themes.toml" -o "$work/oomaya.toml" </dev/null >/dev/null

# 4. Migration preserves custom themes and shell-mode
mkdir -p "$work/legacy"
cp "$repo_root/config/hotkeys.toml" "$work/legacy/hotkeys.toml"
cp "$repo_root/config/window-rules.toml" "$work/legacy/window-rules.toml"
cp "$repo_root/config/themes.toml" "$work/legacy/themes.toml"
cat >>"$work/legacy/themes.toml" <<'EOF'

[theme.my-custom]
normfgcolor = "#EEEEEE"
normbgcolor = "#111111"
normbordercolor = "#222222"
selfgcolor = "#FFFFFF"
selbgcolor = "#333333"
selbordercolor = "#44AAFF"
dark_mode = true
EOF
printf 'classic\n' >"$work/legacy/shell-mode"

"$cli" migrate \
	--config-dir "$work/legacy" \
	--builtin-themes "$repo_root/config/themes.toml" \
	-o "$work/custom-oomaya.toml" </dev/null >/dev/null

python3 - "$work/custom-oomaya.toml" <<'PY'
import sys, tomllib
from pathlib import Path

doc = tomllib.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
assert doc["shell"]["mode"] == "classic"
assert list(doc["themes"].keys()) == ["my-custom"]
assert doc["themes"]["my-custom"]["selbordercolor"] == "#44AAFF"
PY

# 5. Drop-in themes/<name>.toml and plugins/<name>/plugin.toml
mkdir -p "$work/dropin/themes" "$work/dropin/plugins/hello-status"
cat >"$work/dropin/themes/solar-custom.toml" <<'EOF'
normfgcolor = "#EEE8D5"
normbgcolor = "#073642"
normbordercolor = "#002B36"
selfgcolor = "#FDF6E3"
selbgcolor = "#586E75"
selbordercolor = "#268BD2"
dark_mode = true
EOF
cat >"$work/dropin/plugins/hello-status/plugin.toml" <<'EOF'
name = "hello-status"
version = "0.1.0"
enabled = true
description = "Sample statusbar segment plugin"
kind = "statusbar"
entrypoint = "status.sh"
hooks = ["on_apply"]
EOF
cat >"$work/dropin/oomaya.toml" <<'EOF'
schema_version = 1

[shell]
mode = "quickshell"

[appearance]
theme = "solar-custom"
borderpx = 2
EOF

"$cli" resolve \
	--builtin-themes "$repo_root/config/themes.toml" \
	"$work/dropin/oomaya.toml" \
	-o "$work/dropin-resolved.json" </dev/null

python3 - "$work/dropin-resolved.json" <<'PY'
import json, sys
from pathlib import Path

res = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
assert res["appearance"]["theme"] == "solar-custom"
assert res["appearance"]["palette"]["selbordercolor"] == "#268BD2"
assert len(res["plugins"]) == 1
assert res["plugins"][0]["name"] == "hello-status"
assert res["plugins"][0]["kind"] == "statusbar"
PY

# 6. Negative validation tests
expect_invalid() {
	local name=$1 file=$2 expected_substr=$3
	local extra_args=()
	if (($# >= 4)); then
		extra_args=("${@:4}")
	fi
	if "$cli" validate --json --builtin-themes "$repo_root/config/themes.toml" "${extra_args[@]}" "$file" >"$work/err.json" </dev/null; then
		fail "expected validation failure for $name"
	fi
	if ! grep -Fq "$expected_substr" "$work/err.json"; then
		cat "$work/err.json" >&2
		fail "expected '$expected_substr' in error output for $name"
	fi
}

cat >"$work/bad-version.toml" <<'EOF'
schema_version = 2
EOF
expect_invalid "bad-version" "$work/bad-version.toml" "schema_version must be integer 1"

cat >"$work/bad-dup-key.toml" <<'EOF'
schema_version = 1
keys = [
  { mod = "SUPER SHIFT", key = "Return", func = "spawn", cmd = "ghostty" },
  { mod = "SHIFT SUPER", key = "Return", func = "killclient" },
]
EOF
# Default mode warns; --strict fails
"$cli" validate --json --builtin-themes "$repo_root/config/themes.toml" "$work/bad-dup-key.toml" >"$work/warn.json" </dev/null
grep -Fq "Duplicate keybinding" "$work/warn.json" || fail "expected duplicate keybinding warning"
expect_invalid "bad-dup-key-strict" "$work/bad-dup-key.toml" "Duplicate keybinding" --strict

cat >"$work/bad-func.toml" <<'EOF'
schema_version = 1
keys = [
  { mod = "SUPER", key = "x", func = "nonexistent_action" },
]
EOF
expect_invalid "bad-func" "$work/bad-func.toml" "Unknown dwm func"

cat >"$work/bad-spawn.toml" <<'EOF'
schema_version = 1
keys = [
  { mod = "SUPER", key = "x", func = "spawn" },
]
EOF
expect_invalid "bad-spawn" "$work/bad-spawn.toml" "requires either 'exec' or 'cmd'"

cat >"$work/bad-theme.toml" <<'EOF'
schema_version = 1
[appearance]
theme = "does-not-exist"
EOF
expect_invalid "bad-theme" "$work/bad-theme.toml" "not found in builtin, drop-in, or inline themes"

cat >"$work/bad-hex.toml" <<'EOF'
schema_version = 1
[themes.broken]
normfgcolor = "not-a-color"
normbgcolor = "#000000"
normbordercolor = "#000000"
selfgcolor = "#FFFFFF"
selbgcolor = "#000000"
selbordercolor = "#000000"
EOF
expect_invalid "bad-hex" "$work/bad-hex.toml" "Expected #RRGGBB hex color"

cat >"$work/bad-rule.toml" <<'EOF'
schema_version = 1
rules = [
  { isfloating = 1 },
]
EOF
expect_invalid "bad-rule" "$work/bad-rule.toml" "at least one of class, instance, or title"

mkdir -p "$work/bad-plugin/plugins/evil"
cat >"$work/bad-plugin/plugins/evil/plugin.toml" <<'EOF'
name = "evil"
kind = "hook"
entrypoint = "../../etc/passwd"
EOF
cat >"$work/bad-plugin/oomaya.toml" <<'EOF'
schema_version = 1
EOF
expect_invalid "bad-plugin-traversal" "$work/bad-plugin/oomaya.toml" "without '..' traversal"

printf 'PASS: test-oomaya-config.sh\n'
