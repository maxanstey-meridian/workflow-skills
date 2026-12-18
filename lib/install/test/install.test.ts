import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { after, describe, it } from "node:test";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const REAL_INSTALL_SH = path.resolve(__dirname, "../../../install.sh");

const tmpDirs: string[] = [];

const makeTempDir = (prefix: string): string => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), `workflow-install-${prefix}-`));
  tmpDirs.push(dir);
  return dir;
};

after(() => {
  for (const dir of tmpDirs) {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

const writeFile = (filePath: string, content: string, mode?: number): void => {
  fs.mkdirSync(path.dirname(filePath), { recursive: true });
  fs.writeFileSync(filePath, content, "utf8");
  if (mode !== undefined) {
    fs.chmodSync(filePath, mode);
  }
};

const runGit = (cwd: string, args: string[]): string => {
  const res = spawnSync("git", args, {
    cwd,
    encoding: "utf8",
    env: {
      ...process.env,
      GIT_AUTHOR_NAME: "Test User",
      GIT_AUTHOR_EMAIL: "test@example.com",
      GIT_COMMITTER_NAME: "Test User",
      GIT_COMMITTER_EMAIL: "test@example.com",
    },
  });
  assert.equal(res.status, 0, `git ${args.join(" ")} failed: ${res.stderr}`);
  return res.stdout.trim();
};

const listFilesRecursive = (dir: string): string[] => {
  if (!fs.existsSync(dir)) {
    return [];
  }
  const results: string[] = [];
  const walk = (current: string): void => {
    for (const entry of fs.readdirSync(current, { withFileTypes: true })) {
      const full = path.join(current, entry.name);
      if (entry.isDirectory()) {
        walk(full);
      } else {
        results.push(path.relative(dir, full));
      }
    }
  };
  walk(dir);
  return results.sort();
};

type TestFixture = {
  repo: string;
  home: string;
  runInstall: (
    args: string[],
    extraEnv?: Record<string, string>,
  ) => { status: number | null; stdout: string; stderr: string };
  commitAll: (message: string) => void;
  gitObjectsSnapshot: () => string[];
};

const createFixture = (prefix: string): TestFixture => {
  const root = makeTempDir(prefix);
  const repo = path.join(root, "repo");
  const home = path.join(root, "home");
  fs.mkdirSync(repo, { recursive: true });
  fs.mkdirSync(home, { recursive: true });

  fs.copyFileSync(REAL_INSTALL_SH, path.join(repo, "install.sh"));
  writeFile(path.join(repo, "AGENTS.md"), "# Rules v1\n");
  writeFile(path.join(repo, "hooks/after-compaction.sh"), "#!/bin/sh\nexit 0\n", 0o755);
  writeFile(path.join(repo, "skills/meridian/SKILL.md"), "# Meridian v1\n");
  writeFile(path.join(repo, "skills/alpha/SKILL.md"), "# Alpha v1\n");
  writeFile(path.join(repo, "skills/alpha/scripts/run.sh"), "#!/bin/sh\necho v1\n", 0o755);
  writeFile(path.join(repo, "skills/beta/SKILL.md"), "# Beta v1\n");
  writeFile(path.join(repo, "skills/gamma/SKILL.md"), "# Gamma v1\n");

  runGit(repo, ["init"]);
  runGit(repo, ["add", "."]);
  runGit(repo, ["commit", "-m", "v1"]);

  const runInstall = (
    args: string[],
    extraEnv: Record<string, string> = {},
  ): { status: number | null; stdout: string; stderr: string } => {
    const res = spawnSync("sh", [path.join(repo, "install.sh"), ...args], {
      cwd: repo,
      encoding: "utf8",
      env: {
        PATH: process.env.PATH ?? "/usr/bin:/bin",
        HOME: home,
        ...extraEnv,
      },
    });
    return {
      status: res.status,
      stdout: res.stdout,
      stderr: res.stderr,
    };
  };

  const commitAll = (message: string): void => {
    runGit(repo, ["add", "-A"]);
    runGit(repo, ["commit", "-m", message]);
  };

  const gitObjectsSnapshot = (): string[] => listFilesRecursive(path.join(repo, ".git", "objects"));

  return { repo, home, runInstall, commitAll, gitObjectsSnapshot };
};

describe("install.sh copy-based installation", () => {
  it("copies real files for antigravity into both skill folders, preserves +x, and writes zero git objects", () => {
    const fx = createFixture("fresh-antigravity");
    const objectsBefore = fx.gitObjectsSnapshot();

    const res = fx.runInstall(["antigravity"]);
    assert.equal(res.status, 0, res.stdout + res.stderr);

    const cliAlpha = path.join(fx.home, ".gemini/antigravity-cli/skills/alpha");
    const appAlpha = path.join(fx.home, ".gemini/config/skills/alpha");
    const agRules = path.join(fx.home, ".gemini/antigravity-cli/rules/workflow-skills.md");

    for (const dir of [cliAlpha, appAlpha]) {
      assert.equal(fs.lstatSync(dir).isSymbolicLink(), false);
      assert.equal(fs.lstatSync(dir).isDirectory(), true);
      assert.equal(fs.readFileSync(path.join(dir, "SKILL.md"), "utf8"), "# Alpha v1\n");
      const scriptPath = path.join(dir, "scripts/run.sh");
      assert.equal(fs.lstatSync(scriptPath).isSymbolicLink(), false);
      assert.notEqual(fs.statSync(scriptPath).mode & 0o111, 0, "executable bit should be kept");
    }

    assert.equal(fs.lstatSync(agRules).isSymbolicLink(), false);
    assert.equal(fs.readFileSync(agRules, "utf8"), "# Rules v1\n");

    const cliEntries = fs.readdirSync(path.join(fx.home, ".gemini/antigravity-cli/skills"));
    assert.equal(
      cliEntries.some((entry) => entry.startsWith(".workflow-skills-")),
      false,
      "no temp dirs left behind",
    );
    assert.deepEqual(fx.gitObjectsSnapshot(), objectsBefore);
  });

  it("is idempotent even when .DS_Store files exist inside installed skill directories", () => {
    const fx = createFixture("ds-store");
    assert.equal(fx.runInstall(["claude-code"]).status, 0);

    const alphaDir = path.join(fx.home, ".claude/skills/alpha");
    writeFile(path.join(alphaDir, ".DS_Store"), "finder-junk");
    writeFile(path.join(alphaDir, "scripts/.DS_Store"), "nested-finder-junk");

    const objectsBefore = fx.gitObjectsSnapshot();
    const rerun = fx.runInstall(["claude-code"]);
    assert.equal(rerun.status, 0, rerun.stdout + rerun.stderr);
    assert.match(rerun.stdout, /already up to date .*\/skills\/alpha/);
    assert.match(rerun.stdout, /already up to date .*\/rules\/workflow-skills\.md/);
    assert.deepEqual(fx.gitObjectsSnapshot(), objectsBefore);
  });

  it("updates historical v1 copies to v2 without --force for skills, rules folders, and antigravity shared AGENTS.md", () => {
    const fx = createFixture("v1-to-v2");
    assert.equal(fx.runInstall(["claude-code"]).status, 0);
    assert.equal(fx.runInstall(["gemini"]).status, 0);
    assert.equal(fx.runInstall(["antigravity"]).status, 0);

    // Advance repo to v2
    writeFile(path.join(fx.repo, "AGENTS.md"), "# Rules v2\n");
    writeFile(path.join(fx.repo, "skills/alpha/SKILL.md"), "# Alpha v2\n");
    writeFile(path.join(fx.repo, "skills/alpha/scripts/run.sh"), "#!/bin/sh\necho v2\n", 0o755);
    fx.commitAll("v2");

    const objectsBefore = fx.gitObjectsSnapshot();

    const claudeUpdate = fx.runInstall(["claude-code"]);
    assert.equal(claudeUpdate.status, 0, claudeUpdate.stdout + claudeUpdate.stderr);
    assert.match(claudeUpdate.stdout, /updated .*\/\.claude\/skills\/alpha/);
    assert.match(claudeUpdate.stdout, /updated .*\/\.claude\/rules\/workflow-skills\.md/);
    assert.equal(
      fs.readFileSync(path.join(fx.home, ".claude/skills/alpha/SKILL.md"), "utf8"),
      "# Alpha v2\n",
    );
    assert.equal(
      fs.readFileSync(path.join(fx.home, ".claude/rules/workflow-skills.md"), "utf8"),
      "# Rules v2\n",
    );

    // Antigravity sees v1 ~/.gemini/AGENTS.md (installed by gemini), updates it in place,
    // and removes any stray antigravity-cli/rules/workflow-skills.md.
    const strayAgRules = path.join(fx.home, ".gemini/antigravity-cli/rules/workflow-skills.md");
    writeFile(strayAgRules, "# Rules v1\n");

    const agUpdate = fx.runInstall(["antigravity"]);
    assert.equal(agUpdate.status, 0, agUpdate.stdout + agUpdate.stderr);
    assert.equal(fs.readFileSync(path.join(fx.home, ".gemini/AGENTS.md"), "utf8"), "# Rules v2\n");
    assert.equal(fs.existsSync(strayAgRules), false);
    assert.equal(
      fs.readFileSync(path.join(fx.home, ".gemini/antigravity-cli/skills/alpha/SKILL.md"), "utf8"),
      "# Alpha v2\n",
    );
    assert.equal(
      fs.readFileSync(path.join(fx.home, ".gemini/config/skills/alpha/SKILL.md"), "utf8"),
      "# Alpha v2\n",
    );
    assert.deepEqual(fx.gitObjectsSnapshot(), objectsBefore);
  });

  it("migrates legacy symlinks into real copies for both skills and rules and prunes broken repo symlinks", () => {
    const fx = createFixture("legacy-symlinks");
    const claudeSkills = path.join(fx.home, ".claude/skills");
    const claudeRules = path.join(fx.home, ".claude/rules");
    fs.mkdirSync(claudeSkills, { recursive: true });
    fs.mkdirSync(claudeRules, { recursive: true });

    const alphaLink = path.join(claudeSkills, "alpha");
    const deadLink = path.join(claudeSkills, "old-removed");
    const rulesLink = path.join(claudeRules, "workflow-skills.md");
    fs.symlinkSync(path.join(fx.repo, "skills/alpha"), alphaLink);
    fs.symlinkSync(path.join(fx.repo, "skills/old-removed"), deadLink);
    fs.symlinkSync(path.join(fx.repo, "AGENTS.md"), rulesLink);

    const res = fx.runInstall(["claude-code"]);
    assert.equal(res.status, 0, res.stdout + res.stderr);
    assert.match(res.stdout, /migrated symlink to copy .*\/skills\/alpha/);
    assert.match(res.stdout, /migrated symlink to copy .*\/rules\/workflow-skills\.md/);
    assert.match(
      res.stdout,
      /removed .*\/skills\/old-removed: its skill is no longer in this repo/,
    );

    assert.equal(fs.lstatSync(alphaLink).isSymbolicLink(), false);
    assert.equal(fs.lstatSync(alphaLink).isDirectory(), true);
    assert.equal(fs.readFileSync(path.join(alphaLink, "SKILL.md"), "utf8"), "# Alpha v1\n");
    assert.equal(fs.lstatSync(rulesLink).isSymbolicLink(), false);
    assert.equal(fs.readFileSync(rulesLink, "utf8"), "# Rules v1\n");
    assert.equal(fs.existsSync(deadLink), false);
    assert.throws(() => fs.lstatSync(deadLink));
  });

  it("refuses to clobber locally modified files or foreign symlinks without --force and overwrites with --force", () => {
    const fx = createFixture("conflicts-and-force");
    assert.equal(fx.runInstall(["codex"]).status, 0);

    const alphaSkill = path.join(fx.home, ".agents/skills/alpha/SKILL.md");
    const codexRules = path.join(fx.home, ".codex/AGENTS.md");
    const foreignTarget = path.join(fx.home, "foreign-skill");
    writeFile(path.join(foreignTarget, "SKILL.md"), "# Foreign\n");
    const betaPath = path.join(fx.home, ".agents/skills/beta");
    fs.rmSync(betaPath, { recursive: true, force: true });
    fs.symlinkSync(foreignTarget, betaPath);

    const editedSkill = "# Alpha local edit\n";
    const editedRules = "# My custom codex rules\n";
    writeFile(alphaSkill, editedSkill);
    writeFile(codexRules, editedRules);

    const conflict = fx.runInstall(["codex"]);
    assert.equal(conflict.status, 1, "should exit 1 on conflicts");
    assert.match(conflict.stdout, /skipped .*\/skills\/alpha:.*--force/);
    assert.match(conflict.stdout, /skipped .*\/skills\/beta:.*--force/);
    assert.match(conflict.stdout, /skipped .*\/\.codex\/AGENTS\.md:.*--force/);
    assert.equal(fs.readFileSync(alphaSkill, "utf8"), editedSkill);
    assert.equal(fs.readFileSync(codexRules, "utf8"), editedRules);
    assert.equal(fs.lstatSync(betaPath).isSymbolicLink(), true);

    const forced = fx.runInstall(["--force", "codex"]);
    assert.equal(forced.status, 0, forced.stdout + forced.stderr);
    assert.match(forced.stdout, /overwrote .*\/skills\/alpha \(--force\)/);
    assert.match(forced.stdout, /overwrote .*\/skills\/beta \(--force\)/);
    assert.match(forced.stdout, /overwrote .*\/\.codex\/AGENTS\.md \(--force\)/);
    assert.equal(fs.readFileSync(alphaSkill, "utf8"), "# Alpha v1\n");
    assert.equal(fs.readFileSync(codexRules, "utf8"), "# Rules v1\n");
    assert.equal(fs.lstatSync(betaPath).isSymbolicLink(), false);
    assert.equal(fs.readFileSync(path.join(betaPath, "SKILL.md"), "utf8"), "# Beta v1\n");
    // Foreign target itself was never modified
    assert.equal(fs.readFileSync(path.join(foreignTarget, "SKILL.md"), "utf8"), "# Foreign\n");
  });

  it("handles foreign-skill clashes across sibling folders and does not override them with --force", () => {
    const fx = createFixture("foreign-clash");
    assert.equal(fx.runInstall(["claude-code"]).status, 0);

    const claudeAlpha = path.join(fx.home, ".claude/skills/alpha");
    const foreignCursorAlpha = path.join(fx.home, ".cursor/skills/alpha/SKILL.md");
    writeFile(foreignCursorAlpha, "# User's own alpha skill\n");

    const clashRun = fx.runInstall(["claude-code"]);
    assert.equal(clashRun.status, 1);
    assert.match(
      clashRun.stdout,
      /removed .*\/\.claude\/skills\/alpha: a skill of yours called alpha/,
    );
    assert.equal(fs.existsSync(claudeAlpha), false);
    assert.equal(fs.readFileSync(foreignCursorAlpha, "utf8"), "# User's own alpha skill\n");

    // --force must still refuse the foreign clash and never edit or install over it
    const forcedClash = fx.runInstall(["--force", "claude-code"]);
    assert.equal(forcedClash.status, 1);
    assert.match(
      forcedClash.stdout,
      /skipped .*\/\.claude\/skills\/alpha: a skill of yours called alpha/,
    );
    assert.equal(fs.existsSync(claudeAlpha), false);
    assert.equal(fs.readFileSync(foreignCursorAlpha, "utf8"), "# User's own alpha skill\n");
  });

  it("prunes unmodified removed skills, keeps modified removed skills with a warning, and ignores user skills", () => {
    const fx = createFixture("removed-skills");
    assert.equal(fx.runInstall(["claude-code"]).status, 0);

    const betaDir = path.join(fx.home, ".claude/skills/beta");
    const gammaFile = path.join(fx.home, ".claude/skills/gamma/SKILL.md");
    const userSkillFile = path.join(fx.home, ".claude/skills/my-custom/SKILL.md");

    writeFile(gammaFile, "# Gamma local edit\n");
    writeFile(userSkillFile, "# User custom skill\n");

    // Remove beta and gamma in v2
    fs.rmSync(path.join(fx.repo, "skills/beta"), { recursive: true, force: true });
    fs.rmSync(path.join(fx.repo, "skills/gamma"), { recursive: true, force: true });
    fx.commitAll("remove beta and gamma");

    const res = fx.runInstall(["claude-code"]);
    assert.equal(res.status, 0, res.stdout + res.stderr);
    assert.match(res.stdout, /removed .*\/skills\/beta: its skill is no longer in this repo/);
    assert.match(
      res.stdout,
      /kept .*\/skills\/gamma: its skill was removed from this repo, but this copy was modified locally/,
    );
    assert.doesNotMatch(res.stdout, /my-custom/);

    assert.equal(fs.existsSync(betaDir), false);
    assert.equal(fs.readFileSync(gammaFile, "utf8"), "# Gamma local edit\n");
    assert.equal(fs.readFileSync(userSkillFile, "utf8"), "# User custom skill\n");
  });

  it("uninstalls unmodified copies and legacy symlinks across both antigravity folders while keeping modified and user files", () => {
    const fx = createFixture("uninstall");
    assert.equal(fx.runInstall(["antigravity"]).status, 0);
    assert.equal(fx.runInstall(["claude-code"]).status, 0);
    assert.equal(fx.runInstall(["codex"]).status, 0);

    // Modify one installed copy in ~/.gemini/config/skills
    const modifiedAppAlpha = path.join(fx.home, ".gemini/config/skills/alpha/SKILL.md");
    writeFile(modifiedAppAlpha, "# Locally edited in app folder\n");

    // Add unrelated user skill and user rules
    const userSkill = path.join(fx.home, ".gemini/config/skills/user-only/SKILL.md");
    const userRules = path.join(fx.home, ".claude/rules/personal.md");
    writeFile(userSkill, "# Mine\n");
    writeFile(userRules, "# Personal rules\n");

    // Add a legacy symlink in ~/.dsh/skills
    const dshLink = path.join(fx.home, ".dsh/skills/meridian");
    fs.mkdirSync(path.dirname(dshLink), { recursive: true });
    fs.symlinkSync(path.join(fx.repo, "skills/meridian"), dshLink);

    const res = fx.runInstall(["uninstall"]);
    assert.equal(res.status, 0, res.stdout + res.stderr);
    assert.match(res.stdout, /kept .*\/\.gemini\/config\/skills\/alpha: modified locally/);

    // Unmodified copies removed across both antigravity folders, claude, codex, and dsh symlink
    assert.equal(fs.existsSync(path.join(fx.home, ".gemini/antigravity-cli/skills/alpha")), false);
    assert.equal(fs.existsSync(path.join(fx.home, ".gemini/config/skills/meridian")), false);
    assert.equal(
      fs.existsSync(path.join(fx.home, ".gemini/antigravity-cli/rules/workflow-skills.md")),
      false,
    );
    assert.equal(fs.existsSync(path.join(fx.home, ".claude/skills/alpha")), false);
    assert.equal(fs.existsSync(path.join(fx.home, ".claude/rules/workflow-skills.md")), false);
    assert.equal(fs.existsSync(path.join(fx.home, ".codex/AGENTS.md")), false);
    assert.throws(() => fs.lstatSync(dshLink));

    // Locally modified copy and user files untouched
    assert.equal(fs.readFileSync(modifiedAppAlpha, "utf8"), "# Locally edited in app folder\n");
    assert.equal(fs.readFileSync(userSkill, "utf8"), "# Mine\n");
    assert.equal(fs.readFileSync(userRules, "utf8"), "# Personal rules\n");
  });

  it("emits cursor User Rules reminder only on first install and respects codex AGENTS.override.md", () => {
    const fx = createFixture("agent-specifics");

    const firstCursor = fx.runInstall(["cursor"]);
    assert.equal(firstCursor.status, 0, firstCursor.stdout + firstCursor.stderr);
    assert.match(firstCursor.stdout, /Customize → Rules → User Rules/);

    const secondCursor = fx.runInstall(["cursor"]);
    assert.equal(secondCursor.status, 0, secondCursor.stdout + secondCursor.stderr);
    assert.doesNotMatch(secondCursor.stdout, /Customize → Rules → User Rules/);

    // Non-empty user AGENTS.override.md blocks codex rules install
    writeFile(path.join(fx.home, ".codex/AGENTS.override.md"), "# User override\n");
    const codexRes = fx.runInstall(["codex"]);
    assert.equal(codexRes.status, 1);
    assert.match(codexRes.stdout, /skipped the rules: Codex reads .*AGENTS\.override\.md/);
  });

  it("exits 1 when run from a folder that is not a git repository", () => {
    const root = makeTempDir("non-git");
    const nonGitRepo = path.join(root, "repo");
    const home = path.join(root, "home");
    fs.mkdirSync(nonGitRepo, { recursive: true });
    fs.mkdirSync(home, { recursive: true });

    fs.copyFileSync(REAL_INSTALL_SH, path.join(nonGitRepo, "install.sh"));
    writeFile(path.join(nonGitRepo, "AGENTS.md"), "# Rules v1\n");
    writeFile(path.join(nonGitRepo, "hooks/after-compaction.sh"), "#!/bin/sh\nexit 0\n", 0o755);
    writeFile(path.join(nonGitRepo, "skills/meridian/SKILL.md"), "# Meridian v1\n");

    const res = spawnSync("sh", [path.join(nonGitRepo, "install.sh"), "claude-code"], {
      cwd: nonGitRepo,
      encoding: "utf8",
      env: {
        PATH: process.env.PATH ?? "/usr/bin:/bin",
        HOME: home,
      },
    });

    assert.equal(res.status, 1, res.stdout + res.stderr);
    assert.match(res.stdout, /nothing installed: .* is not a git repository/);
    assert.equal(fs.existsSync(path.join(home, ".claude/skills/meridian")), false);
  });

  it("notes duplicate repo skills in ~/.gemini/skills and hands off antigravity rules when installing gemini", () => {
    const fx = createFixture("gemini-handoff");

    // Install antigravity first so antigravity-cli/rules/workflow-skills.md exists as a repo copy.
    assert.equal(fx.runInstall(["antigravity"]).status, 0);
    const agRules = path.join(fx.home, ".gemini/antigravity-cli/rules/workflow-skills.md");
    assert.equal(fs.existsSync(agRules), true);

    // Place a known repo copy of alpha in ~/.gemini/skills/alpha to trigger the duplicate note.
    fs.cpSync(path.join(fx.repo, "skills/alpha"), path.join(fx.home, ".gemini/skills/alpha"), {
      recursive: true,
    });

    const res = fx.runInstall(["gemini"]);
    assert.equal(res.status, 0, res.stdout + res.stderr);
    assert.match(
      res.stdout,
      /note: .*\/\.gemini\/skills\/alpha also holds this repo's skill, so Gemini warns of a skill conflict/,
    );
    assert.doesNotMatch(res.stdout, /\/\.gemini\/skills\/beta also holds this repo's skill/);
    assert.match(res.stdout, /removed .*\/\.gemini\/antigravity-cli\/rules\/workflow-skills\.md/);
    assert.match(res.stdout, /Antigravity now loads the rules from .*\/\.gemini\/AGENTS\.md/);

    assert.equal(fs.existsSync(agRules), false);
    assert.equal(fs.readFileSync(path.join(fx.home, ".gemini/AGENTS.md"), "utf8"), "# Rules v1\n");
  });

  it("refreshes only already-installed agent folders on update and respects --force", () => {
    const fx = createFixture("update-cmd");

    // Before any install, update reports nothing to update and leaves unused folders absent.
    const emptyUpdate = fx.runInstall(["update"]);
    assert.equal(emptyUpdate.status, 0, emptyUpdate.stdout + emptyUpdate.stderr);
    assert.match(emptyUpdate.stdout, /nothing to update/);
    assert.equal(fs.existsSync(path.join(fx.home, ".claude/skills")), false);

    // Install antigravity and dsh only (leaving claude-code and ~/.agents/skills uninstalled).
    assert.equal(fx.runInstall(["antigravity"]).status, 0);
    assert.equal(fx.runInstall(["dsh"]).status, 0);

    // Commit v2 of alpha and AGENTS.md.
    writeFile(path.join(fx.repo, "skills/alpha/SKILL.md"), "# Alpha v2\n");
    writeFile(path.join(fx.repo, "AGENTS.md"), "# Rules v2\n");
    runGit(fx.repo, ["add", "skills/alpha/SKILL.md", "AGENTS.md"]);
    runGit(fx.repo, ["commit", "-m", "v2"]);

    // Locally modify dsh's alpha copy to verify update protects modified files without --force.
    const dshAlpha = path.join(fx.home, ".dsh/skills/alpha/SKILL.md");
    writeFile(dshAlpha, "# User edit\n");

    const upd = fx.runInstall(["update"]);
    assert.equal(upd.status, 1, upd.stdout + upd.stderr);
    assert.equal(
      fs.readFileSync(path.join(fx.home, ".gemini/config/skills/alpha/SKILL.md"), "utf8"),
      "# Alpha v2\n",
    );
    assert.equal(
      fs.readFileSync(path.join(fx.home, ".gemini/antigravity-cli/skills/alpha/SKILL.md"), "utf8"),
      "# Alpha v2\n",
    );
    assert.equal(
      fs.readFileSync(
        path.join(fx.home, ".gemini/antigravity-cli/rules/workflow-skills.md"),
        "utf8",
      ),
      "# Rules v2\n",
    );
    assert.equal(fs.readFileSync(dshAlpha, "utf8"), "# User edit\n");
    assert.equal(fs.existsSync(path.join(fx.home, ".claude/skills")), false);
    assert.equal(fs.existsSync(path.join(fx.home, ".agents/skills")), false);

    // With --force, update overwrites the locally edited dsh copy too.
    const forced = fx.runInstall(["--force", "update"]);
    assert.equal(forced.status, 0, forced.stdout + forced.stderr);
    assert.equal(fs.readFileSync(dshAlpha, "utf8"), "# Alpha v2\n");
    assert.equal(fs.existsSync(path.join(fx.home, ".claude/skills")), false);
  });

  it("exits 2 on arbitrary-path invocations, unknown flags, and invalid uninstall arguments", () => {
    const fx = createFixture("usage-errors");

    for (const args of [
      [],
      ["/tmp/some-agent/skills"],
      ["~/some-agent/skills"],
      ["--unknown", "claude-code"],
      ["claude-code", "--force"],
      ["--force", "uninstall"],
      ["uninstall", "/tmp/some-agent/skills"],
    ]) {
      const res = fx.runInstall(args);
      assert.equal(res.status, 2, `expected exit 2 for args ${JSON.stringify(args)}`);
      assert.match(res.stdout, /usage: sh install\.sh \[--force\] <agent>/);
    }
  });
});
