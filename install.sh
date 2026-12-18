#!/bin/sh
# Installs this repo's skills and shared rules (AGENTS.md) as real file copies into each agent's folder.
# Usage: sh install.sh [--force] <agent>   claude-code, codex, cursor, copilot, opencode, gemini, antigravity, or dsh
#        sh install.sh [--force] update    refreshes every agent folder that already holds a workflow-skills install
#        sh install.sh uninstall           removes every unmodified copy and legacy link from this repo
# Ownership is verified statelessly against the working tree and git history; user-owned or locally modified files are skipped unless --force is passed.

repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
if [ ! -f "$repo/skills/meridian/SKILL.md" ] || [ ! -f "$repo/AGENTS.md" ] || [ ! -f "$repo/hooks/after-compaction.sh" ]; then
  echo "nothing installed: run install.sh from its place in the workflow-skills repo"
  exit 1
fi

usage() {
  echo "usage: sh install.sh [--force] <agent>   (claude-code, codex, cursor, copilot, opencode, gemini, antigravity, or dsh)"
  echo "       sh install.sh [--force] update"
  echo "       sh install.sh uninstall"
  exit 2
}

force=0
if [ "${1:-}" = "--force" ]; then
  force=1
  shift
fi
[ $# -ge 1 ] || usage

git_dir=$(git -C "$repo" rev-parse --path-format=absolute --git-dir 2>/dev/null) || {
  echo "nothing installed: $repo is not a git repository"
  exit 1
}
git_common_dir=$(git -C "$repo" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || {
  echo "nothing installed: $repo is not a git repository"
  exit 1
}

failed=0
todo=""
check=""
add_todo() { todo="$todo
- $1"; }

file_blob_hash() { # <path>
  git -C "$repo" hash-object -- "$1"
}

dir_tree_hash() { # <dir>
  dt_dir=$(CDPATH= cd -- "$1" 2>/dev/null && pwd) || return 1
  dt_td=$(mktemp -d) || return 1
  mkdir -p "$dt_td/objects" || { rm -rf -- "$dt_td"; return 1; }
  dt_hash=$(
    cd -- "$dt_dir" &&
    GIT_INDEX_FILE="$dt_td/index" \
    GIT_OBJECT_DIRECTORY="$dt_td/objects" \
    GIT_ALTERNATE_OBJECT_DIRECTORIES="$git_common_dir/objects" \
    git --git-dir="$git_dir" --work-tree="$dt_dir" add -A -- . ':!.DS_Store' ':!*/.DS_Store' &&
    GIT_INDEX_FILE="$dt_td/index" \
    GIT_OBJECT_DIRECTORY="$dt_td/objects" \
    GIT_ALTERNATE_OBJECT_DIRECTORIES="$git_common_dir/objects" \
    git --git-dir="$git_dir" write-tree
  )
  dt_rc=$?
  rm -rf -- "$dt_td"
  [ "$dt_rc" -eq 0 ] || return "$dt_rc"
  printf '%s\n' "$dt_hash"
}

is_repo_symlink() { # <path>
  [ -L "$1" ] || return 1
  case $(readlink "$1") in
    "$repo"/skills/* | "$repo"/AGENTS.md) return 0 ;;
    *) return 1 ;;
  esac
}

is_known_rules_file() { # <path>
  if is_repo_symlink "$1"; then
    return 0
  fi
  [ -f "$1" ] && [ ! -L "$1" ] || return 1
  kr_hash=$(file_blob_hash "$1") || return 1
  kr_cur=$(file_blob_hash "$repo/AGENTS.md") || return 1
  [ "$kr_hash" = "$kr_cur" ] && return 0
  git -C "$repo" log --all --format=%H -- AGENTS.md 2>/dev/null | {
    while IFS= read -r kr_c; do
      [ -n "$kr_c" ] || continue
      if [ "$(git -C "$repo" rev-parse "$kr_c:AGENTS.md" 2>/dev/null)" = "$kr_hash" ]; then
        exit 0
      fi
    done
    exit 1
  }
}

is_known_skill_dir() { # <name> <path>
  if is_repo_symlink "$2"; then
    return 0
  fi
  [ -d "$2" ] && [ ! -L "$2" ] || return 1
  ks_hash=$(dir_tree_hash "$2") || return 1
  if [ -d "$repo/skills/$1" ]; then
    ks_cur=$(dir_tree_hash "$repo/skills/$1") || return 1
    [ "$ks_hash" = "$ks_cur" ] && return 0
  fi
  git -C "$repo" log --all --format=%H -- "skills/$1" 2>/dev/null | {
    while IFS= read -r ks_c; do
      [ -n "$ks_c" ] || continue
      if [ "$(git -C "$repo" rev-parse "$ks_c:skills/$1" 2>/dev/null)" = "$ks_hash" ]; then
        exit 0
      fi
    done
    exit 1
  }
}

skill_ever_existed() { # <name>
  [ -n "$(git -C "$repo" log --all -n 1 --format=%H -- "skills/$1" 2>/dev/null)" ]
}

remove_known_skill_entry() { # <name> <path>
  if is_repo_symlink "$2"; then
    rm -- "$2"
  elif [ -d "$2" ] && [ ! -L "$2" ] && is_known_skill_dir "$1" "$2"; then
    rm -rf -- "$2"
  else
    return 1
  fi
}

remove_known_rules_file() { # <path>
  is_known_rules_file "$1" || return 1
  rm -- "$1" && echo "removed $1"
}

swap_path() { # <staged_tmp> <dest> <parent_dir>
  sp_old=$(mktemp -d "$3/.workflow-skills-old.XXXXXX") || return 1
  rmdir -- "$sp_old" || { rm -rf -- "$sp_old"; return 1; }
  if mv -- "$2" "$sp_old" && mv -- "$1" "$2"; then
    rm -rf -- "$sp_old"
    return 0
  fi
  if [ ! -e "$2" ] && [ ! -L "$2" ] && { [ -e "$sp_old" ] || [ -L "$sp_old" ]; }; then
    mv -- "$sp_old" "$2" 2>/dev/null
  fi
  return 1
}

install_skill_copy() { # <name> <dest>
  isc_name=$1
  isc_dest=$2
  isc_parent=$(dirname -- "$isc_dest")
  isc_tmp=$(mktemp -d "$isc_parent/.workflow-skills-tmp.XXXXXX") || { failed=1; return 1; }
  if ! cp -Rp "$repo/skills/$isc_name/." "$isc_tmp/"; then
    rm -rf -- "$isc_tmp"
    failed=1
    return 1
  fi
  find "$isc_tmp" -name .DS_Store -delete

  if is_repo_symlink "$isc_dest"; then
    if rm -- "$isc_dest" && mv -- "$isc_tmp" "$isc_dest"; then
      echo "migrated symlink to copy $isc_dest"
    else
      rm -rf -- "$isc_tmp"
      failed=1
      return 1
    fi
  elif [ ! -e "$isc_dest" ] && [ ! -L "$isc_dest" ]; then
    if mv -- "$isc_tmp" "$isc_dest"; then
      echo "copied $isc_dest"
    else
      rm -rf -- "$isc_tmp"
      failed=1
      return 1
    fi
  elif [ -d "$isc_dest" ] && [ ! -L "$isc_dest" ]; then
    isc_dest_hash=$(dir_tree_hash "$isc_dest")
    isc_tmp_hash=$(dir_tree_hash "$isc_tmp")
    if [ -n "$isc_dest_hash" ] && [ "$isc_dest_hash" = "$isc_tmp_hash" ]; then
      rm -rf -- "$isc_tmp"
      echo "already up to date $isc_dest"
    elif is_known_skill_dir "$isc_name" "$isc_dest"; then
      if swap_path "$isc_tmp" "$isc_dest" "$isc_parent"; then
        echo "updated $isc_dest"
      else
        rm -rf -- "$isc_tmp"
        failed=1
        return 1
      fi
    elif [ "$force" -eq 1 ]; then
      if swap_path "$isc_tmp" "$isc_dest" "$isc_parent"; then
        echo "overwrote $isc_dest (--force)"
      else
        rm -rf -- "$isc_tmp"
        failed=1
        return 1
      fi
    else
      rm -rf -- "$isc_tmp"
      echo "skipped $isc_dest: does not match any known workflow-skills version (user skill or locally modified); remove it or rerun with --force"
      failed=1
      return 1
    fi
  elif [ "$force" -eq 1 ]; then
    if swap_path "$isc_tmp" "$isc_dest" "$isc_parent"; then
      echo "overwrote $isc_dest (--force)"
    else
      rm -rf -- "$isc_tmp"
      failed=1
      return 1
    fi
  else
    rm -rf -- "$isc_tmp"
    echo "skipped $isc_dest: does not match any known workflow-skills version (user skill or locally modified); remove it or rerun with --force"
    failed=1
    return 1
  fi
}

install_rules_copy() { # <dest> [<conflict_hint>]
  irc_dest=$1
  irc_hint=${2:-}
  irc_parent=$(dirname -- "$irc_dest")
  irc_tmp=$(mktemp "$irc_parent/.workflow-skills-tmp.XXXXXX") || { failed=1; return 1; }
  if ! cp -p "$repo/AGENTS.md" "$irc_tmp"; then
    rm -f -- "$irc_tmp"
    failed=1
    return 1
  fi

  if is_repo_symlink "$irc_dest"; then
    if rm -- "$irc_dest" && mv -- "$irc_tmp" "$irc_dest"; then
      echo "migrated symlink to copy $irc_dest"
    else
      rm -f -- "$irc_tmp"
      failed=1
      return 1
    fi
  elif [ ! -e "$irc_dest" ] && [ ! -L "$irc_dest" ]; then
    if mv -- "$irc_tmp" "$irc_dest"; then
      echo "copied $irc_dest"
    else
      rm -f -- "$irc_tmp"
      failed=1
      return 1
    fi
  elif [ -f "$irc_dest" ] && [ ! -L "$irc_dest" ]; then
    irc_dest_hash=$(file_blob_hash "$irc_dest")
    irc_tmp_hash=$(file_blob_hash "$irc_tmp")
    if [ -n "$irc_dest_hash" ] && [ "$irc_dest_hash" = "$irc_tmp_hash" ]; then
      rm -f -- "$irc_tmp"
      echo "already up to date $irc_dest"
    elif is_known_rules_file "$irc_dest"; then
      if mv -- "$irc_tmp" "$irc_dest"; then
        echo "updated $irc_dest"
      else
        rm -f -- "$irc_tmp"
        failed=1
        return 1
      fi
    elif [ "$force" -eq 1 ]; then
      if mv -- "$irc_tmp" "$irc_dest"; then
        echo "overwrote $irc_dest (--force)"
      else
        rm -f -- "$irc_tmp"
        failed=1
        return 1
      fi
    else
      rm -f -- "$irc_tmp"
      if [ -n "$irc_hint" ]; then
        echo "skipped $irc_dest: does not match any known workflow-skills version; $irc_hint, or rerun with --force"
      else
        echo "skipped $irc_dest: does not match any known workflow-skills version; remove it or rerun with --force"
      fi
      failed=1
      return 1
    fi
  elif [ "$force" -eq 1 ]; then
    if swap_path "$irc_tmp" "$irc_dest" "$irc_parent"; then
      echo "overwrote $irc_dest (--force)"
    else
      rm -f -- "$irc_tmp"
      failed=1
      return 1
    fi
  else
    rm -f -- "$irc_tmp"
    if [ -n "$irc_hint" ]; then
      echo "skipped $irc_dest: does not match any known workflow-skills version; $irc_hint, or rerun with --force"
    else
      echo "skipped $irc_dest: does not match any known workflow-skills version; remove it or rerun with --force"
    fi
    failed=1
    return 1
  fi
}

noted="
"
note_if_linked() { # <folder>; says so, once per folder, when it or a folder above it is a link (a home behind a link doesn't count)
  real=$(CDPATH= cd -P -- "$1" 2>/dev/null && pwd) || return 0
  given=$(CDPATH= cd -- "$1" 2>/dev/null && pwd) || return 0
  case $given in
    "$HOME") given=$home_real ;;
    "$HOME"/*) given=$home_real/${given#"$HOME"/} ;;
  esac
  [ "$real" != "$given" ] || return 0
  case $noted in
    *"
$1
"*) return 0 ;;
  esac
  noted="$noted$1
"
  echo "note: $1 is a link to $real, so these files live there"
}

install_skills() { # <skills folder> [<another folder an agent reads beside it>…]
  dest=${1%/}
  shift
  mkdir -p "$dest" || { failed=1; return; }
  note_if_linked "$dest"
  dest_real=$(CDPATH= cd -P -- "$dest" && pwd)
  n=$#
  while [ "$n" -gt 0 ]; do
    other=${1%/}
    shift
    n=$((n - 1))
    [ "$(CDPATH= cd -P -- "$other" 2>/dev/null && pwd)" = "$dest_real" ] || set -- "$@" "$other"
  done
  for skill in "$repo"/skills/*/SKILL.md; do
    name=$(basename -- "$(dirname -- "$skill")")
    clash=""
    for other in "$@"; do
      if [ -e "$other/$name/SKILL.md" ] && ! is_known_skill_dir "$name" "$other/$name"; then
        clash=$other
        break
      fi
    done
    if [ -n "$clash" ]; then
      why="a skill of yours called $name is in $clash, and an agent that reads both folders would load one in place of the other; rename yours and rerun"
      if is_known_skill_dir "$name" "$dest/$name"; then
        remove_known_skill_entry "$name" "$dest/$name" && echo "removed $dest/$name: $why"
      else
        echo "skipped $dest/$name: $why"
      fi
      failed=1
    elif install_skill_copy "$name" "$dest/$name" && [ "$dest" = "$HOME/.agents/skills" ] &&
      is_known_skill_dir "$name" "$HOME/.gemini/skills/$name" && [ ! "$HOME/.gemini/skills" -ef "$dest" ]; then
      echo "note: $HOME/.gemini/skills/$name also holds this repo's skill, so Gemini warns of a skill conflict each time it starts; remove it to stop it"
    fi
  done
  for entry in "$dest"/*; do
    [ -e "$entry" ] || [ -L "$entry" ] || continue
    name=$(basename -- "$entry")
    [ ! -f "$repo/skills/$name/SKILL.md" ] || continue
    if is_repo_symlink "$entry"; then
      rm -- "$entry" && echo "removed $entry: its skill is no longer in this repo"
    elif [ -d "$entry" ] && [ ! -L "$entry" ] && skill_ever_existed "$name"; then
      if is_known_skill_dir "$name" "$entry"; then
        rm -rf -- "$entry" && echo "removed $entry: its skill is no longer in this repo"
      else
        echo "kept $entry: its skill was removed from this repo, but this copy was modified locally"
      fi
    fi
  done
}

install_agents_skills() { # ~/.agents/skills, beside the folders Codex, Cursor, Copilot, OpenCode, and Gemini read with it
  set -- "$codex_home/skills" "$HOME/.cursor/skills" "$HOME/.claude/skills" "$HOME/.codex/skills" "$HOME/.grok/skills"
  [ -n "${COPILOT_HOME:-}" ] || set -- "$@" "$HOME/.copilot/skills"
  install_skills "$HOME/.agents/skills" "$@" "$opencode_home/skills" "$opencode_home/skill" "$HOME/.gemini/skills"
}

install_rules_in_folder() { # <rules folder> <file name> <name pattern the agent loads> <depth it loads: 1 | any> <what to do instead, for a file of yours>
  irf_dir=${1%/}
  if [ -d "$irf_dir" ]; then
    found=$(if [ "$4" = 1 ]; then find "$irf_dir/" -mindepth 1 -maxdepth 1 -name "$3"; else find "$irf_dir/" -mindepth 1 -name "$3"; fi | while IFS= read -r file; do
      file=${file#"$irf_dir/"}
      file=${file#/}
      file="$irf_dir/$file"
      if is_known_rules_file "$file"; then
        printf '%s\n' "$file"
        break
      fi
    done)
    if [ -n "$found" ]; then
      note_if_linked "$irf_dir"
      install_rules_copy "$found"
      return
    fi
  fi
  mkdir -p "$irf_dir" || { failed=1; return 1; }
  note_if_linked "$irf_dir"
  install_rules_copy "$irf_dir/$2" "$5"
}

install_only_rules_file() { # <rules file the agent loads> <where your own rules go instead>
  mkdir -p "$(dirname -- "$1")" || { failed=1; return 1; }
  note_if_linked "$(dirname -- "$1")"
  install_rules_copy "$1" "if it's yours, move its lines into $2, remove it, and rerun"
}

runs_hook() { # <config file>: whether it runs the hook after a compaction (a JSON file needs jq to say so)
  case $1 in
    *.json)
      command -v jq >/dev/null 2>&1 && jq -e --arg h "$hook" --arg t "$repo_from_home/hooks/after-compaction.sh" \
        '[.hooks.SessionStart[]? | select((.matcher // "") | test("compact")) | .hooks[]? | (.command // "") | select(contains($h) or contains($t))] | length > 0' \
        "$1" >/dev/null 2>&1
      ;;
    *) # one pass: a [[hooks.SessionStart]] line starts a group, any other header but its [[hooks.SessionStart.hooks]] ends it
      [ -f "$1" ] || return 1
      group="" matcher=""
      while IFS= read -r l_ || [ -n "$l_" ]; do
        l_=${l_#"${l_%%[![:space:]]*}"}
        case $l_ in
          "#"*) ;;
          "[[hooks.SessionStart]]"*) group=1 matcher="" ;;
          "[[hooks.SessionStart.hooks]]"*) ;;
          "["*) group="" matcher="" ;;
          matcher*=*) [ -z "$group" ] || matcher=$l_ ;;
          *"$hook"* | *"$repo_from_home/hooks/after-compaction.sh"*)
            case $matcher in *compact*) return 0 ;; esac
            ;;
        esac
      done < "$1"
      return 1
      ;;
  esac
}

ask_for_hook() { # <what to add> <config file>…; asks for the after-compaction hook unless a config file already runs it
  what=$1
  shift
  found="" unchecked=""
  for config in "$@"; do
    if runs_hook "$config"; then
      found=$config
      break
    fi
    case $config in
      *.json)
        if ! command -v jq >/dev/null 2>&1 && grep -qF -e "$hook" -e "$repo_from_home/hooks/after-compaction.sh" "$config" 2>/dev/null; then
          unchecked=$config
        fi
        ;;
    esac
  done
  if [ -n "$found" ]; then
    echo "already installed: $found runs $hook after a compaction"
  elif [ -n "$unchecked" ]; then
    echo "can't check $unchecked without jq: install jq and rerun"
  else
    add_todo "$what"
  fi
  command -v jq >/dev/null 2>&1 || add_todo "install jq: $hook needs it"
}

codex_home=${CODEX_HOME:-$HOME/.codex}
copilot_home=${COPILOT_HOME:-$HOME/.copilot}
opencode_home=${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}
home_real=$(CDPATH= cd -P -- "$HOME" 2>/dev/null && pwd) || home_real=$HOME
repo_from_home=$(printf '%s' "$repo" | sed "s|^$HOME/|~/|")
hook=$repo/hooks/after-compaction.sh

dir_has_known_skill() { # <dir>
  [ -d "$1" ] || return 1
  for dh_entry in "$1"/*; do
    [ -e "$dh_entry" ] || [ -L "$dh_entry" ] || continue
    dh_name=$(basename -- "$dh_entry")
    if is_repo_symlink "$dh_entry" || is_known_skill_dir "$dh_name" "$dh_entry"; then
      return 0
    fi
    if [ "$force" -eq 1 ] && [ -d "$repo/skills/$dh_name" ]; then
      return 0
    fi
  done
  return 1
}

case $1 in
  update)
    [ $# -eq 1 ] || usage
    updated_any=0
    if dir_has_known_skill "$HOME/.claude/skills"; then
      install_skills "$HOME/.claude/skills" "$HOME/.cursor/skills" "$HOME/.agents/skills" "$HOME/.codex/skills" "$HOME/.grok/skills" \
        "$opencode_home/skills" "$opencode_home/skill"
      updated_any=1
    fi
    if dir_has_known_skill "$HOME/.agents/skills"; then
      install_agents_skills
      updated_any=1
    fi
    if dir_has_known_skill "$copilot_home/skills"; then
      if [ -n "${COPILOT_HOME:-}" ]; then
        install_skills "$copilot_home/skills"
      else
        install_skills "$copilot_home/skills" "$HOME/.agents/skills"
      fi
      updated_any=1
    fi
    if dir_has_known_skill "$HOME/.gemini/antigravity-cli/skills"; then
      install_skills "$HOME/.gemini/antigravity-cli/skills"
      updated_any=1
    fi
    if dir_has_known_skill "$HOME/.gemini/config/skills"; then
      install_skills "$HOME/.gemini/config/skills"
      updated_any=1
    fi
    if dir_has_known_skill "$HOME/.dsh/skills"; then
      install_skills "$HOME/.dsh/skills"
      updated_any=1
    fi
    for target in "$codex_home/AGENTS.md" "$HOME/.gemini/AGENTS.md"; do
      if is_known_rules_file "$target"; then
        install_rules_copy "$target"
        updated_any=1
      fi
    done
    for dir in "$HOME/.claude/rules" "$HOME/.cursor/rules" "$copilot_home/instructions" "$HOME/.gemini/antigravity-cli/rules"; do
      [ -d "$dir" ] || continue
      upd_list=$(mktemp) || { failed=1; continue; }
      find "$dir/" -mindepth 1 \( -type f -o -type l \) > "$upd_list"
      while IFS= read -r entry; do
        entry=${entry#"$dir/"}
        entry=${entry#/}
        if is_known_rules_file "$dir/$entry"; then
          install_rules_copy "$dir/$entry"
          updated_any=1
        fi
      done < "$upd_list"
      rm -f -- "$upd_list"
    done
    if [ "$updated_any" -eq 0 ]; then
      echo "nothing to update: no existing workflow-skills installs found; run sh install.sh <agent> first"
    fi
    ;;
  uninstall)
    [ "$force" -eq 0 ] && [ $# -eq 1 ] || usage
    for dir in "$HOME/.claude/skills" "$HOME/.agents/skills" "$codex_home/skills" "$HOME/.cursor/skills" \
      "$copilot_home/skills" "$opencode_home/skills" "$HOME/.gemini/skills" "$HOME/.gemini/antigravity-cli/skills" \
      "$HOME/.gemini/config/skills" "$HOME/.dsh/skills"; do
      [ -d "$dir" ] || continue
      for entry in "$dir"/*; do
        [ -e "$entry" ] || [ -L "$entry" ] || continue
        name=$(basename -- "$entry")
        if is_repo_symlink "$entry"; then
          rm -- "$entry" && echo "removed $entry"
        elif [ -d "$entry" ] && [ ! -L "$entry" ]; then
          if is_known_skill_dir "$name" "$entry"; then
            rm -rf -- "$entry" && echo "removed $entry"
          elif [ -d "$repo/skills/$name" ] || skill_ever_existed "$name"; then
            echo "kept $entry: modified locally"
          fi
        fi
      done
    done
    for target in "$codex_home/AGENTS.md" "$HOME/.gemini/AGENTS.md"; do
      remove_known_rules_file "$target"
    done
    for dir in "$HOME/.claude/rules" "$HOME/.cursor/rules" "$copilot_home/instructions" "$HOME/.gemini/antigravity-cli/rules"; do
      [ -d "$dir" ] || continue
      find "$dir/" -mindepth 1 \( -type f -o -type l \) | while IFS= read -r entry; do
        entry=${entry#"$dir/"}
        entry=${entry#/}
        remove_known_rules_file "$dir/$entry"
      done
    done
    echo "If you installed with CODEX_HOME or COPILOT_HOME set, rerun this with the same values."
    echo "Remove by hand what you added only for this: the after-compaction hook in Claude Code's settings.json or Codex's config.toml, OpenCode's \"instructions\" entry, and Gemini's \"AGENTS.md\" in context.fileName; from an earlier install, Cursor's pasted User Rules and COPILOT_CUSTOM_INSTRUCTIONS_DIRS in your shell profile."
    exit 0
    ;;
  claude-code)
    [ $# -eq 1 ] || usage
    install_skills "$HOME/.claude/skills" "$HOME/.cursor/skills" "$HOME/.agents/skills" "$HOME/.codex/skills" "$HOME/.grok/skills" \
      "$opencode_home/skills" "$opencode_home/skill"
    install_rules_in_folder "$HOME/.claude/rules" workflow-skills.md '*.md' any \
      "rename yours (every .md file in $HOME/.claude/rules loads, whatever its name) and rerun"
    ask_for_hook "add this hook to $HOME/.claude/settings.json, so the waypoint comes back after a compaction, inside its \"hooks\" block if it has one (and into its SessionStart list if that exists): \"hooks\": { \"SessionStart\": [{ \"matcher\": \"compact\", \"hooks\": [{ \"type\": \"command\", \"command\": \"sh \\\"$hook\\\"\" }] }] }" \
      "$HOME/.claude/settings.json"
    check="start a new session: /skills lists the workflow skills, and /context lists the rules file in $HOME/.claude/rules under Memory files, beside your own CLAUDE.md"
    ;;
  codex)
    [ $# -eq 1 ] || usage
    install_agents_skills
    if grep -q '[^[:space:]]' "$codex_home/AGENTS.override.md" 2>/dev/null && ! is_known_rules_file "$codex_home/AGENTS.override.md"; then
      echo "skipped the rules: Codex reads $codex_home/AGENTS.override.md in place of AGENTS.md while it holds anything but blank lines; move its lines into developer_instructions in $codex_home/config.toml (see INSTALL.md), remove it, and rerun"
      failed=1
    elif install_only_rules_file "$codex_home/AGENTS.md" "developer_instructions in $codex_home/config.toml (see INSTALL.md)"; then
      echo "Your own Codex rules go in developer_instructions = '''…''' at the top of $codex_home/config.toml, before any [section] line: $codex_home/AGENTS.md is a copy of this repo's AGENTS.md, so local edits there will block future updates."
    fi
    ask_for_hook "add these lines to the end of $codex_home/config.toml, so the waypoint comes back after a compaction (additionalContextLimit = 0 passes the whole waypoint, not a preview):
    [[hooks.SessionStart]]
    matcher = \"^compact\$\"
    [[hooks.SessionStart.hooks]]
    type = \"command\"
    command = 'sh \"$hook\"'
    additionalContextLimit = 0" \
      "$codex_home/config.toml" "$codex_home/hooks.json"
    check="start a new session: /skills lists the workflow skills, /status lists $codex_home/AGENTS.md on its Agents.md row, and asking \"List the instruction sources you loaded\" names your developer_instructions"
    ;;
  cursor)
    [ $# -eq 1 ] || usage
    install_agents_skills
    mdc=$HOME/.cursor/rules/workflow-skills.mdc
    was_ours=""
    [ -e "$mdc" ] && is_known_rules_file "$mdc" && was_ours=1
    install_rules_in_folder "$HOME/.cursor/rules" workflow-skills.mdc '*.mdc' any "rename yours and rerun"
    if [ -z "$was_ours" ] && [ -f "$mdc" ] && is_known_rules_file "$mdc"; then
      add_todo "if you pasted AGENTS.md into Cursor's Customize → Rules → User Rules for an earlier install, remove it: the rules now load from $mdc"
    fi
    check="in a new Agent chat or cursor-agent session, / lists the workflow skills; in the IDE, Customize → Rules lists workflow-skills"
    ;;
  copilot)
    [ $# -eq 1 ] || usage
    if [ -n "${COPILOT_HOME:-}" ]; then
      install_skills "$copilot_home/skills"
    else
      install_skills "$copilot_home/skills" "$HOME/.agents/skills"
    fi
    install_rules_in_folder "$copilot_home/instructions" workflow-skills.instructions.md '*.instructions.md' any "rename yours and rerun"
    dirs=,$(printf '%s' "${COPILOT_CUSTOM_INSTRUCTIONS_DIRS:-}" | sed 's/[[:space:]]*,[[:space:]]*/,/g; s/^[[:space:]]*//; s/[[:space:]]*$//'),   # Copilot trims each entry
    case $dirs in
      *",$repo,"* | *",$repo/,"*) add_todo "remove $repo from COPILOT_CUSTOM_INSTRUCTIONS_DIRS in your shell profile and open a new terminal: the rules now load from $copilot_home/instructions/workflow-skills.instructions.md, and with both they load twice" ;;
    esac
    check="start a new or resumed copilot session: /skills list shows the workflow skills, and /instructions lists workflow-skills.instructions.md beside your $copilot_home/copilot-instructions.md"
    ;;
  opencode)
    [ $# -eq 1 ] || usage
    install_agents_skills
    if grep -qF -e "\"$repo/AGENTS.md\"" -e "\"$repo_from_home/AGENTS.md\"" "$opencode_home/opencode.json" "$opencode_home/opencode.jsonc" 2>/dev/null; then
      echo "already installed: $opencode_home's config lists $repo/AGENTS.md in its instructions"
    elif [ -e "$opencode_home/opencode.json" ] || [ -e "$opencode_home/opencode.jsonc" ]; then
      add_todo "add \"$repo/AGENTS.md\" to the \"instructions\" list in your $opencode_home config, creating the list if it has none: \"instructions\": [\"$repo/AGENTS.md\"]"
    else
      add_todo "create $opencode_home/opencode.json holding: { \"instructions\": [\"$repo/AGENTS.md\"] }"
    fi
    check="start a new session and ask \"Which skills can you load, and which instruction files did you load?\": it names the workflow skills, $repo/AGENTS.md, and your own $opencode_home/AGENTS.md"
    ;;
  gemini)
    [ $# -eq 1 ] || usage
    install_agents_skills
    if install_only_rules_file "$HOME/.gemini/AGENTS.md" "$HOME/.gemini/GEMINI.md" &&
      remove_known_rules_file "$HOME/.gemini/antigravity-cli/rules/workflow-skills.md"; then
      echo "Antigravity now loads the rules from $HOME/.gemini/AGENTS.md"
    fi
    if [ -f "$HOME/.gemini/settings.json" ] && tr -d ' \t\r\n' < "$HOME/.gemini/settings.json" | grep -qF '"fileName":["GEMINI.md","AGENTS.md"'; then
      echo "already installed: $HOME/.gemini/settings.json loads GEMINI.md, then AGENTS.md"
    elif [ -e "$HOME/.gemini/settings.json" ]; then
      add_todo "in $HOME/.gemini/settings.json, set context.fileName to [\"GEMINI.md\", \"AGENTS.md\"], in that order and inside its existing \"context\" block if it has one: \"context\": { \"fileName\": [\"GEMINI.md\", \"AGENTS.md\"] }"
    else
      add_todo "create $HOME/.gemini/settings.json holding: { \"context\": { \"fileName\": [\"GEMINI.md\", \"AGENTS.md\"] } }"
    fi
    check="start a new session: /skills list shows the workflow skills, and /memory list names $HOME/.gemini/GEMINI.md and $HOME/.gemini/AGENTS.md"
    ;;
  antigravity)
    [ $# -eq 1 ] || usage
    install_skills "$HOME/.gemini/antigravity-cli/skills"
    install_skills "$HOME/.gemini/config/skills"
    if is_known_rules_file "$HOME/.gemini/AGENTS.md"; then
      install_rules_copy "$HOME/.gemini/AGENTS.md"
      remove_known_rules_file "$HOME/.gemini/antigravity-cli/rules/workflow-skills.md"
      ag_rules=$HOME/.gemini/AGENTS.md
    else
      install_rules_in_folder "$HOME/.gemini/antigravity-cli/rules" workflow-skills.md '*.md' 1 "rename yours and rerun"
      ag_rules=$HOME/.gemini/antigravity-cli/rules/workflow-skills.md
    fi
    agy_hook=$repo/hooks/agy-after-compaction.sh
    if grep -qF -e "$agy_hook" -e "$repo_from_home/hooks/agy-after-compaction.sh" "$HOME/.gemini/config/hooks.json" 2>/dev/null; then
      echo "already installed: $HOME/.gemini/config/hooks.json runs $agy_hook on PreInvocation"
    else
      add_todo "add this PreInvocation hook to $HOME/.gemini/config/hooks.json, so the waypoint comes back after a compaction: { \"after-compaction\": { \"PreInvocation\": [{ \"type\": \"command\", \"command\": \"sh \\\"$agy_hook\\\"\", \"timeout\": 10 }] } }"
    fi
    check="start a new session: /skills lists the workflow skills, and /context lists $ag_rules under System files"
    ;;
  dsh)
    [ $# -eq 1 ] || usage
    install_skills "$HOME/.dsh/skills"
    dsh_plugin=$repo/hooks/dsh-after-compaction
    if grep -qF -e "link:$dsh_plugin" -e "link:$repo_from_home/hooks/dsh-after-compaction" "$HOME/.dsh/profiles"/*/package.json 2>/dev/null; then
      echo "already installed: a dsh profile links dsh-after-compaction"
    else
      add_todo "in your dsh profile's package.json (~/.dsh/profiles/<profile>/package.json), add \"dsh-after-compaction\": \"link:$dsh_plugin\" to dependencies and \"dsh-after-compaction\" to dsh.profile.bundles, then run pnpm install in that profile folder"
    fi
    check="start a new dsh session: the workflow skills appear in the skills list, and after a compaction the waypoint and rules are re-injected"
    ;;
  *)
    echo "unknown agent: $1"
    usage
    ;;
esac

if [ -n "$todo" ]; then
  echo
  echo "To finish:$todo"
fi
if [ -n "$check" ]; then
  echo
  echo "Check: $check."
fi
if [ $failed -ne 0 ]; then
  echo
  echo "Not everything was installed: see the skipped lines above."
  exit 1
fi
