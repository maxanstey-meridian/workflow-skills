# Install

The [README](README.md#install) has the prerequisites and the two commands: clone the repo, then run `install.sh` with your agent's name. This file has the rest.

The install copies skills and `AGENTS.md` as real files into each supported agent's folders, and never edits a config file. It verifies ownership statelessly against this repo's working tree and git history: unmodified copies update automatically on rerun, and legacy symlinks pointing into this clone migrate in place to real copies. Locally modified copies or files and folders of yours are skipped with a warning and a non-zero exit unless you pass `--force` (`sh install.sh --force <agent>`). Rerunning it is safe. Running `install.sh` from outside the clone changes nothing.

If a folder the install copies into already holds a skill of yours called `brief`, `consider`, `ask-consider`, `ask-go`, `spec`, `go`, `cycle`, `waypoint`, `slop-hunt`, `readme`, `oracle`, or `meridian`, the install skips it unless you pass `--force`. If another folder an agent reads beside it holds one of those skills, the install skips that skill even with `--force` and names the folder; rename yours and rerun.

## Claude Code

```bash
sh ~/src/workflow-skills/install.sh claude-code
```

- **Skills:** copied into `~/.claude/skills`. Claude Code doesn't read `~/.agents/skills`.
- **Rules:** copied as `~/.claude/rules/workflow-skills.md`. Every `.md` file in `~/.claude/rules/` loads beside your `~/.claude/CLAUDE.md`, so your own rules stay where they are. If you already have a `workflow-skills.md` there, rename yours and rerun (or pass `--force` to overwrite it).
- **After a compaction:** add the hook the install prints under "To finish" to `~/.claude/settings.json`. It's a `SessionStart` hook on `compact` that runs `hooks/after-compaction.sh`, which puts the session's waypoint back and has the agent read `AGENTS.md`, the house Laws, and the files the waypoint names. See [After a compaction](README.md#after-a-compaction).
- **Call a skill:** `/name`.
- **Check:** in a new session, `/skills` lists the workflow skills, and `/context` lists the rules file under Memory files, beside your `CLAUDE.md`.
- Cowork desktop sessions load neither: they skip personal skills, and rules that live outside the working folder. Cloud sessions have no `~/.claude` at all. The skills reach both only when they're enabled on your claude.ai account. The skills take their shared definitions from `AGENTS.md`, so those sessions also need its text added to their instructions.

## Codex

This covers the Codex CLI, the IDE extension, and Codex in the ChatGPT desktop app.

```bash
sh ~/src/workflow-skills/install.sh codex
```

- **Skills:** copied into `~/.agents/skills`. Codex also reads `$CODEX_HOME/skills` (`~/.codex/skills` by default), and the install skips a skill of yours there with the same name.
- **Rules:** Codex loads exactly one global rules file and can't import another, so the install copies this repo's `AGENTS.md` as `~/.codex/AGENTS.md`. Your own rules go in `developer_instructions`, which loads beside it. Put it at the very top of `~/.codex/config.toml`, before any `[section]` line: after one, the key belongs to that section. Under `[features]` Codex refuses to start, under `[profiles.<name>]` it applies to that profile only, and elsewhere Codex ignores it. The `'''` quotes keep a backslash in a rule from breaking the file.

  ```toml
  developer_instructions = '''
  - Your own rules, one per line.
  '''
  ```

  Don't edit `~/.codex/AGENTS.md` locally: it is a copy of this repo's `AGENTS.md`, so local edits there will block future updates unless you pass `--force`. If you already have a `~/.codex/AGENTS.md` of your own, a file or a link to your dotfiles (working or broken), the install leaves it alone and says so: move its lines into `developer_instructions`, remove it, and rerun (or pass `--force` to overwrite it). If you have a non-blank `~/.codex/AGENTS.override.md` of your own, Codex reads it in place of `AGENTS.md`, so the install skips the rules (even with `--force`): move its lines into `developer_instructions`, remove it, and rerun.
- **After a compaction:** add the lines the install prints under "To finish" to the end of `~/.codex/config.toml`: a `SessionStart` hook on `compact` that runs `hooks/after-compaction.sh`, with `additionalContextLimit = 0` so Codex passes the whole waypoint rather than a preview. Codex asks you to review a new hook at startup before it runs ("hooks need review before they can run"), so approve it once. See [After a compaction](README.md#after-a-compaction).
- **Call a skill:** `$name`, or pick it from `/skills`.
- **Check:** start a new session: `/skills` lists the workflow skills, `/status` lists `~/.codex/AGENTS.md` on its `Agents.md` row, and asking "List the instruction sources you loaded" names your `developer_instructions`.
- Codex's default sandbox keeps `.git` read-only, so it asks before `/cycle` commits and before a routine adds `.plans/` to `.git/info/exclude`. Approve those, or allow `.git` writes in your sandbox settings.

## Cursor

```bash
sh ~/src/workflow-skills/install.sh cursor
```

- **Skills:** copied into `~/.agents/skills`, not `~/.cursor/skills`, which Cursor's "Sync Skills for Cloud Agents" moves into synced storage. Cursor also reads `~/.claude/skills` and `~/.codex/skills`, so if you install for Claude Code too, Cursor finds each skill twice; the Cursor CLI lists each once.
- **Rules:** copied as `~/.cursor/rules/workflow-skills.mdc`. `AGENTS.md` starts with `alwaysApply: true` frontmatter, so Cursor loads it on every request, beside your own User Rules and rule files. `cursor-agent` reads it only in projects under your home folder. If you already have a `workflow-skills.mdc` there, rename yours and rerun (or pass `--force` to overwrite it). If you pasted `AGENTS.md` into Customize → Rules → User Rules for an earlier install, remove it: the install reminds you once.
- **Call a skill:** type `/` in Agent chat and pick it.
- **Check:** in a new Agent chat or `cursor-agent` session, `/` lists the workflow skills; in the IDE, Customize → Rules lists `workflow-skills`.

## Copilot CLI

```bash
sh ~/src/workflow-skills/install.sh copilot
```

- **Skills:** copied into `~/.copilot/skills`, or `$COPILOT_HOME/skills` when you've set `COPILOT_HOME`. Copilot also reads `~/.agents/skills` unless `COPILOT_HOME` is set; the install checks both for a skill of yours with the same name.
- **Rules:** copied as `~/.copilot/instructions/workflow-skills.instructions.md` (or in `$COPILOT_HOME/instructions`), which loads in every repo beside your own `~/.copilot/copilot-instructions.md` (or `$COPILOT_HOME/copilot-instructions.md`). If you already have a `workflow-skills.instructions.md` there, rename yours and rerun (or pass `--force` to overwrite it). Changes to instruction files apply in a new or resumed session. If your shell profile sets `COPILOT_CUSTOM_INSTRUCTIONS_DIRS` to the clone from an earlier install, the install says so: remove the clone from it, or the rules load twice.
- **Call a skill:** `/name`.
- **Check:** start a new or resumed `copilot` session: `/skills list` shows the workflow skills, and `/instructions` lists `workflow-skills.instructions.md` beside your `~/.copilot/copilot-instructions.md`.

## OpenCode

This needs OpenCode 2 or later.

```bash
sh ~/src/workflow-skills/install.sh opencode
```

- **Skills:** copied into `~/.agents/skills`.
- **Rules:** list the clone's `AGENTS.md` under `instructions` in `opencode.json` in OpenCode's config folder: `$OPENCODE_CONFIG_DIR`, else `$XDG_CONFIG_HOME/opencode`, else `~/.config/opencode`. If the file doesn't exist yet, create it with just this; if it does, add the `instructions` line to it. OpenCode reloads the file when it changes.

  ```json
  { "instructions": ["~/src/workflow-skills/AGENTS.md"] }
  ```

  Your own rules stay in `AGENTS.md` in that folder.
- **Call a skill:** mention it in your prompt as `@name`.
- **Check:** in a new session, ask "Which skills can you load, and which instruction files did you load?": it names the workflow skills, the clone's `AGENTS.md`, and your own.

## Gemini CLI

Gemini CLI is for Gemini Code Assist Standard and Enterprise accounts, and for paid Gemini API key and Gemini Enterprise Agent Platform key users. Personal Google accounts moved to Antigravity CLI in June 2026: see [Antigravity CLI](#antigravity-cli).

```bash
sh ~/src/workflow-skills/install.sh gemini
```

- **Skills:** copied into `~/.agents/skills`.
- **Rules:** copied as `~/.gemini/AGENTS.md`. Gemini loads it once `~/.gemini/settings.json` lists it after `GEMINI.md`. The order matters: Gemini saves the memories you ask it to keep into the first file listed, which must be your own. If the file doesn't exist yet, create it with just this; if it does, set `fileName` inside its `context` block.

  ```json
  { "context": { "fileName": ["GEMINI.md", "AGENTS.md"] } }
  ```

  Your own rules stay in `~/.gemini/GEMINI.md`; if you already keep them in `~/.gemini/AGENTS.md`, the install says so: move them into `GEMINI.md`, remove it, and rerun (or pass `--force` to overwrite it). Gemini then also loads a repo's `AGENTS.md`, which is what it's for, once you trust the repo's folder. If you installed for Antigravity CLI first, the install removes its rules copy, because Antigravity CLI also loads `~/.gemini/AGENTS.md`. An `@` import in `GEMINI.md` won't do instead: Gemini refuses imports from outside `~/.gemini`.
- **Call a skill:** `/name`. Gemini asks before it starts a skill by itself.
- **Check:** `/skills list` shows the workflow skills, and `/memory list` names `~/.gemini/GEMINI.md` and `~/.gemini/AGENTS.md`.

## Antigravity CLI

```bash
sh ~/src/workflow-skills/install.sh antigravity
```

- **Skills:** copied into both `~/.gemini/antigravity-cli/skills` (Antigravity CLI) and `~/.gemini/config/skills` (Antigravity Desktop App).
- **Rules:** copied as `~/.gemini/antigravity-cli/rules/workflow-skills.md`, which loads beside your own rules; if `~/.gemini/AGENTS.md` already holds a known copy or legacy symlink from this repo (from a Gemini install), the install updates that instead and removes `~/.gemini/antigravity-cli/rules/workflow-skills.md`. If you already have a `workflow-skills.md` there, rename yours and rerun (or pass `--force` to overwrite it).
- **After a compaction:** Antigravity has no `compact` `SessionStart` matcher, so add the `PreInvocation` hook the install prints under "To finish" to `~/.gemini/config/hooks.json`:

  ```json
  {
    "after-compaction": {
      "PreInvocation": [
        {
          "type": "command",
          "command": "sh \"~/src/workflow-skills/hooks/agy-after-compaction.sh\"",
          "timeout": 10
        }
      ]
    }
  }
  ```

  `hooks/agy-after-compaction.sh` watches `transcriptPath` for a new `CHECKPOINT` step (recording the last handled `step_index` in `$artifactDirectoryPath/.after-compaction-step`), delegates to `hooks/after-compaction.sh`, and returns the waypoint and mandatory reads via `injectSteps`. See [After a compaction](README.md#after-a-compaction).
- **Call a skill:** `/name`.
- **Check:** start a new session: `/skills` lists the workflow skills, and `/context` lists `~/.gemini/antigravity-cli/rules/workflow-skills.md` under System files, or `~/.gemini/AGENTS.md` when the install used that.

## DeepSeek Harness (`dsh`)

```bash
sh ~/src/workflow-skills/install.sh dsh
```

- **Skills:** copied into `~/.dsh/skills`.
- **After a compaction:** DeepSeek Harness has no native post-compaction hook, so this repo ships a Cordis plugin at `hooks/dsh-after-compaction` that watches for new `compact-checkpoint` entries and delegates to `hooks/after-compaction.sh`. Add `"dsh-after-compaction": "link:~/src/workflow-skills/hooks/dsh-after-compaction"` to `dependencies` and `"dsh-after-compaction"` to `dsh.profile.bundles` in `~/.dsh/profiles/<profile>/package.json`, then run `pnpm install` in that profile folder. See [After a compaction](README.md#after-a-compaction).
- **Check:** start a new `dsh` session: the workflow skills appear in the skills list, and after a compaction the waypoint and rules are re-injected.

## Each repo

`/brief`, `/consider`, `/cycle`, `/slop-hunt`, `/readme`, and the subagents of `/spec` and `/go` read the repo's `AGENTS.md`, or, when it has none, the agent instructions file in the repo root (such as `CLAUDE.md` or `GEMINI.md`). Put these there:

- the full gate command;
- the targeted test commands, and where the tests live;
- format and lint in check mode, for the critic;
- a mutation command (optional), such as Mutato (for .NET) or StrykerJS (for TypeScript). It takes named source files (exact match, with no git or history dependence), clears stale reports on entry, exits non-zero on any survivor, uncovered mutant, or incomplete/recovery-loss run, and writes a `mutation-testing-elements` JSON report (plus HTML when mutable sites exist) at a path you name. Keep its output folder git-ignored. `/cycle`'s auditor runs it once, over the files the cycle changed; without one, the report says so under Mutation. `/go` never runs it;
- the contract regeneration command, if any;
- the UI skill, if any;
- the paths never to commit;
- the docs voice, if the README shouldn't use `/readme`'s house voice.

A command you'd rather not write there can be a task in the repo root's `Taskfile.yml` ([Task](https://taskfile.dev/)): where the instructions name no command, the routines run `task gate` for the gate, `task build` for the build, and `task test`, `task lint` (lint in check mode), and `task format:check` (format in check mode) for those checks, when the Taskfile has them. `task format` rewrites files, so a step that asks for check mode never runs it; when the Taskfile has no `format:check`, the report says the format check was not run.

Claude Code skips a repo's `AGENTS.md` when the repo also has a `CLAUDE.md` or a `CLAUDE.local.md`, so in such a repo, add the line `@AGENTS.md` to `CLAUDE.md`. Reading `AGENTS.md` needs Claude Code 2.1.277 or later.

The skills keep their working files in the main checkout's `.plans/`, and add `.plans/` to `.git/info/exclude` when the repo doesn't ignore it.

## Update and uninstall

- **Update:** run `git pull && sh install.sh update` in the clone to refresh every agent folder that already holds a `workflow-skills` install (or `sh install.sh <agent>` for one). Unmodified copies update automatically against the repo's git history, legacy symlinks pointing into the clone migrate in place to real copies, new skills are copied, and unmodified copies of removed skills are cleaned up. Locally modified copies or foreign files at the target destination are skipped with a warning and a non-zero exit; pass `--force` (`sh install.sh --force update` or `sh install.sh --force <agent>`) to overwrite them.
- **Uninstall:** `sh install.sh uninstall` removes every unmodified copy and legacy symlink from the folders above (including `~/.gemini/config/skills`), while leaving user-owned or locally modified files untouched. Set `CODEX_HOME` or `COPILOT_HOME` as you did for the install. It leaves the clone and your config files alone, and lists what you may have added by hand: the after-compaction hook in Claude Code's `settings.json` or Codex's `config.toml`, OpenCode's `instructions` entry, and Gemini's `AGENTS.md` in `context.fileName`, plus, from an earlier install, Cursor's pasted User Rules and `COPILOT_CUSTOM_INSTRUCTIONS_DIRS` in your shell profile.
