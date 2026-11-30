#!/usr/bin/env bash
#
# apply.sh — apply the local patches to installed pi packages.
#
# Why this exists: the subagent manager hardcodes a 💵, 🪙 or 👛 glyph into
# every cost value it publishes, and `costIcon` takes only those three icons, so
# no setting leaves the footer clean. The patch makes `refresh()` publish
# nothing, which removes the footer item, the status key and the widget value.
#
# The questionnaire needed a patch of its own until release 2.16.0, which
# declares the `blocked` report that pi raises over OSC 7501. That patch is gone.
#
# A package update replaces the patched file, so run this again after
# `pi update`. Each patch reports one of three outcomes: applied, already
# applied, or does not apply. The last one exits non-zero, because a patch whose
# context no longer matches needs a new target and no repair of its own.
#
# Usage: pi/patches/apply.sh
set -euo pipefail

here=$(cd -- "$(dirname -- "$0")" && pwd)
packages="${PI_NODE_MODULES_DIR:-$HOME/.pi/agent/npm/node_modules}"

# True when every line the patch adds is already in the file. `patch` cannot
# answer this: Apple's /usr/bin/patch answers its own "previously applied"
# prompt with yes, so a reverse dry-run exits 0 on a file the patch never
# touched.
holds_change() {
	local target="$1" patch_file="$2" line
	while IFS= read -r line; do
		grep -Fqx -- "$line" "$target" || return 1
	done < <(sed -n '/^+++ /d; s/^+//p' "$patch_file")
	return 0
}

apply() {
	local package="$1" patch_file="$2" dir="$packages/$1"

	if [[ ! -d "$dir" ]]; then
		printf 'skip %s: not installed\n' "$package"
		return 0
	fi

	local target patched
	target=$(sed -n 's/^+++ b\///p' "$patch_file" | head -1)
	if [[ -z "$target" ]]; then
		printf 'fail %s: patch declares no target\n' "$(basename "$patch_file")"
		return 1
	fi
	if [[ ! -f "$dir/$target" ]]; then
		printf 'fail %s: %s is not in %s\n' "$(basename "$patch_file")" "$target" "$package"
		return 1
	fi

	# Forward-apply to a copy and judge by content, so a patch that looks
	# already applied to `patch` is still decided by the bytes on disk.
	local probe probe_dir
	probe=$(mktemp -d "$dir/.apply-probe.XXXXXX")
	probe_dir="$dir/$(basename "$probe")"
	mkdir -p "$probe_dir/$(dirname "$target")"
	cp "$dir/$target" "$probe_dir/$target"
	if (cd "$probe_dir" && patch -p1 -N -s <"$patch_file" >/dev/null 2>&1) \
		&& ! cmp -s "$dir/$target" "$probe_dir/$target"; then
		patched=0
	else
		patched=1
	fi
	rm -rf "$probe_dir"

	if [[ "$patched" == "1" ]]; then
		if holds_change "$dir/$target" "$patch_file"; then
			printf 'ok   %s: already applied\n' "$(basename "$patch_file")"
			return 0
		fi
		printf 'fail %s: does not apply to %s, and is not applied there\n' \
			"$(basename "$patch_file")" "$target"
		return 1
	fi

	(cd "$dir" && patch -p1 -N --silent <"$patch_file")
	printf 'ok   %s: applied to %s\n' "$(basename "$patch_file")" "$package"
}

# The manager puts its icon into every cost value, and `costIcon` accepts no
# "none", so the only way to keep the footer free of it is to publish nothing.
apply "pi-subagent-manager" \
	"$here/pi-subagent-manager-hide-cost.patch"