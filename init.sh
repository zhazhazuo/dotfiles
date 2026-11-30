#!/bin/sh
# After running this script, all symlinks will be set up successfully.

set -e

# Hosts
# hosts/<profile>/ holds the values a machine must not share. The shared files
# carry no proxy, no Confluence flags and no default pi model, so a machine with
# no directory for its profile would start on an incomplete configuration. Test
# before the script changes anything.
#
# The profile is a label, not always the hostname: a Mac that answers
# `hostname -s` with a serial uses a readable profile such as `VCN`. A machine
# names its profile as the first argument, or records it in the zz-host.fish
# link that an earlier run made, or else takes its hostname.
link=~/.config/fish/conf.d/zz-host.fish
target=
if [ -L "$link" ]; then
  target=$(readlink "$link")
fi
profile=${1:-}
if [ -z "$profile" ]; then
  case $target in
  */hosts/*/fish/conf.d/zz-host.fish)
    profile=${target#*/hosts/}
    profile=${profile%%/*}
    ;;
  esac
fi
if [ -z "$profile" ]; then
  profile=$(hostname -s)
fi
HOST_DIR=~/dotfiles/hosts/"$profile"
if [ ! -d "$HOST_DIR" ]; then
  printf 'init.sh: no host configuration for %s\n' "$profile" >&2
  printf 'init.sh: it looked for %s/\n' "$HOST_DIR" >&2
  printf 'init.sh: copy hosts/VCN/ to hosts/%s/ and edit the values,\n' "$profile" >&2
  printf 'init.sh: then run sh init.sh %s\n' "$profile" >&2
  exit 1
fi

# Every source this script links. Each pair deletes its target before making the
# link, so a missing source leaves the account without that configuration. Test
# them all before the first change.
for source in \
  ~/dotfiles/nvim \
  ~/dotfiles/fish \
  ~/dotfiles/tmux/.tmux.conf \
  ~/dotfiles/herdr/config.toml \
  ~/dotfiles/rex \
  ~/dotfiles/ghostty \
  ~/dotfiles/aerospace \
  ~/dotfiles/AGENTS/AGENTS.md \
  ~/dotfiles/AGENTS/skills \
  ~/dotfiles/pi/keybindings.json \
  ~/dotfiles/pi/settings.json \
  ~/dotfiles/pi/themes \
  ~/dotfiles/pi/tool-whitelist.json \
  ~/dotfiles/pi/subagent-manager/settings.json \
  ~/dotfiles/pi/subagent-manager/agents \
  ~/dotfiles/pi/rpiv-todo \
  ~/dotfiles/task/.taskrc; do
  if [ ! -e "$source" ]; then
    printf 'init.sh: missing source %s\n' "$source" >&2
    printf 'init.sh: nothing was changed\n' >&2
    exit 1
  fi
done

# git
# This repository no longer holds a git configuration, so the link must not
# survive a run. A stale link leaves every git command reading a missing file.
rm -f ~/.gitconfig

# Neovim
rm -rf ~/.config/nvim
ln -sf ~/dotfiles/nvim ~/.config/nvim

# Fish
rm -rf ~/.config/fish
ln -sf ~/dotfiles/fish ~/.config/fish

# Hosts: link the fish fragments into conf.d after the shared files. The
# zz- prefix sorts them last, so a host value wins.
if [ -d "$HOST_DIR/fish/conf.d" ]; then
  for fragment in "$HOST_DIR"/fish/conf.d/*.fish; do
    ln -sf "$fragment" ~/.config/fish/conf.d/
  done
fi

# Tmux
rm -rf ~/.tmux.conf
ln -sf ~/dotfiles/tmux/.tmux.conf ~/.tmux.conf

# Leaf
mkdir -p ~/.config/leaf
rm -rf ~/.config/leaf/config.toml
ln -sf ~/dotfiles/leaf/config.toml ~/.config/leaf/config.toml

# herdr
rm -rf ~/.config/herdr/config.toml
ln -sf ~/dotfiles/herdr/config.toml ~/.config/herdr/config.toml

# Rex
rm -rf ~/.config/rex
ln -sf ~/dotfiles/rex ~/.config/rex
# The Raycast extension switches windows through this, and it is off by default.
defaults write com.superlogical.rex rex.client.remoteControl -bool true
# The theme importer, the daemons, and the golden ratio binary are implementation and live in
# ~/Research/rice-configuration/packages/rex-themes and rex-services. `rice apply` runs them.

# Ghostty
rm -rf ~/.config/ghostty
ln -sf ~/dotfiles/ghostty ~/.config/ghostty

# Aerospace
rm -rf ~/.config/aerospace
ln -sf ~/dotfiles/aerospace ~/.config/aerospace

# Sketchybar
# The bar scripts are implementation and live in ~/Research/rice-configuration/packages/sketchybar-bar.
# That package links them into ~/.config/sketchybar, so this script must not delete that directory.

# AGENT
mkdir -p ~/.config/opencode ~/.gemini ~/.claude ~/.pi/agent
rm -f ~/.config/opencode/AGENTS.md ~/.gemini/GEMINI.md ~/.claude/CLAUDE.md ~/.agents/AGENTS.md
ln -sf ~/dotfiles/AGENTS/AGENTS.md ~/.config/opencode/AGENTS.md
ln -sf ~/dotfiles/AGENTS/AGENTS.md ~/.gemini/GEMINI.md
ln -sf ~/dotfiles/AGENTS/AGENTS.md ~/.claude/CLAUDE.md
ln -sf ~/dotfiles/AGENTS/AGENTS.md ~/.agents/AGENTS.md
mkdir -p ~/.agents/skills
link_failures=0
for item in ~/dotfiles/AGENTS/skills/*; do
  name=${item##*/}
  dest=~/.agents/skills/$name
  # A directory already in place under this name is someone else's; keep it.
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    printf 'init.sh: kept the directory already at %s\n' "$dest" >&2
    continue
  fi
  if ! ln -sfn "$item" "$dest"; then
    printf 'init.sh: failed to link %s\n' "$dest" >&2
    link_failures=$((link_failures + 1))
  fi
done
# A link into this repository whose target is gone is stale, and it stays until
# something removes it. A link that resolves outside the repository belongs to
# another package and is left alone.
for dest in ~/.agents/skills/*; do
  [ -L "$dest" ] || continue
  target=$(readlink "$dest")
  case $target in
  */dotfiles/AGENTS/skills/*)
    if [ ! -e "$target" ]; then
      rm -f "$dest"
      printf 'init.sh: removed the stale link %s\n' "$dest" >&2
    fi
    ;;
  esac
done

# Pi
rm -f ~/.pi/agent/AGENTS.md
ln -sf ~/dotfiles/AGENTS/AGENTS.md ~/.pi/agent/AGENTS.md
ln -sf ~/dotfiles/pi/keybindings.json ~/.pi/agent/keybindings.json
ln -sf ~/dotfiles/pi/tool-whitelist.json ~/.pi/agent/tool-whitelist.json
# The subagent manager refuses a symlinked path. It lstats settings.json and
# agents/, warns "Unsafe symlink path", and drops that layer: the settings fall
# back to its defaults and every agent type disappears. So both are copied, as
# ~/.pi/agent/settings.json is. A save in `/agents settings` writes the copy, and
# a run of this script restores the file from the tree.
mkdir -p ~/.pi/agent/subagent-manager/agents
rm -f ~/.pi/agent/subagent-manager/settings.json
cp ~/dotfiles/pi/subagent-manager/settings.json ~/.pi/agent/subagent-manager/settings.json
cp -R ~/dotfiles/pi/subagent-manager/agents/. ~/.pi/agent/subagent-manager/agents/
# Every skill an agent definition names must resolve. Nothing checked those paths
# before, so a deleted skill or a renamed package left a definition naming a file
# that was gone, and the defect surfaced only when that type ran. The check reads
# the repository copy, which is the source the line above copied.
RICE_DIR="${RICE_DIR:-$HOME/Research/rice-configuration}"
check_skill_refs="$RICE_DIR/packages/pi-extensions/files/scripts/check-skill-refs.py"
if [ -x "$check_skill_refs" ]; then
  "$check_skill_refs" ~/dotfiles/pi/subagent-manager/agents
else
  printf 'init.sh: skill reference check missing at %s\n' "$check_skill_refs" >&2
fi
# settings.json is a single file with no include mechanism, so the host
# overlay merges over the shared file into a generated copy at ~/.pi/agent.
# A stale symlink from an older layout must go first, or the merge writes
# through it into the repository.
rm -f ~/.pi/agent/settings.json
cp ~/dotfiles/pi/settings.json ~/.pi/agent/settings.json
if [ -f "$HOST_DIR/pi-settings.json" ]; then
  python3 - "$HOME/.pi/agent/settings.json" "$HOST_DIR/pi-settings.json" <<'PY'
import json, sys

live_path, overlay_path = sys.argv[1], sys.argv[2]
with open(live_path) as f:
    live = json.load(f)
with open(overlay_path) as f:
    overlay = json.load(f)
live.update(overlay)
with open(live_path, "w") as f:
    json.dump(live, f, indent=2)
    f.write("\n")
PY
fi
rm -rf ~/.pi/agent/themes
ln -sf ~/dotfiles/pi/themes ~/.pi/agent/themes
# The rpiv-todo package reads its config from ~/.config/rpiv-todo/config.json.
rm -rf ~/.config/rpiv-todo
ln -sf ~/dotfiles/pi/rpiv-todo ~/.config/rpiv-todo
# The extensions are implementation and live in rice packages, which link them here:
# `pi-extensions` links eleven, `rtk-extension` links rtk.ts, and `agent-monitor` links
# agent-monitor.ts. herdr rewrites herdr-agent-state.ts on install. This script must not replace
# those links.

# Taskwarrior
rm -f ~/.taskrc
ln -sf ~/dotfiles/task/.taskrc ~/.taskrc

RICE_DIR="${RICE_DIR:-$HOME/Research/rice-configuration}"
# Report a failed link before the package run, because `rice apply` stops the
# script on its own error and this summary must not be lost behind it.
if [ "$link_failures" -ne 0 ]; then
  printf 'init.sh: %s skill links failed\n' "$link_failures" >&2
  exit 1
fi
if [ -x "$RICE_DIR/bin/rice" ]; then
	"$RICE_DIR/bin/rice" apply
fi
