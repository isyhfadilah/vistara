#!/usr/bin/env bun
/**
 * Auto-Commit Watcher (Local Only - No Push)
 *
 * Watches the repository for file changes, analyzes the git diff & file paths,
 * and creates meaningful Conventional Commits messages automatically.
 *
 * Usage:
 *   bun commit
 *   bun commit -- --debounce=5000
 *   bun commit -- --dry-run
 *   bun commit -- --once
 */

import { watch, existsSync, type FSWatcher } from "node:fs";
import { basename, extname, relative, resolve } from "node:path";

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

const ROOT_DIR = process.cwd();
const args = process.argv.slice(2);

function getArgValue(prefix: string): string | undefined {
  const found = args.find((a) => a.startsWith(prefix));
  return found ? found.slice(prefix.length) : undefined;
}

const DRY_RUN = args.includes("--dry-run");
const RUN_ONCE = args.includes("--once");
const DEBOUNCE_MS = Math.max(
  1000,
  Number(getArgValue("--debounce=") ?? process.env.AUTO_COMMIT_DEBOUNCE_MS ?? 5000) || 5000
);
const POLL_INTERVAL_MS = Math.max(
  2000,
  Number(getArgValue("--poll=") ?? process.env.AUTO_COMMIT_POLL_MS ?? 4000) || 4000
);

const IGNORED_PATH_SEGMENTS = new Set([
  ".git",
  ".dart_tool",
  "build",
  "node_modules",
  ".idea",
  ".vscode",
  "coverage",
  ".gradle",
]);

const IGNORED_EXTENSIONS = new Set([".log", ".tmp", ".swp", ".swo", ".iml"]);

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

type CommitType =
  | "feat"
  | "fix"
  | "docs"
  | "style"
  | "refactor"
  | "perf"
  | "test"
  | "build"
  | "ci"
  | "chore";

type FileChangeStatus = "A" | "M" | "D" | "R" | "C" | "U";

interface FileChange {
  status: FileChangeStatus;
  path: string;
  oldPath?: string;
  additions: number;
  deletions: number;
}

interface GeneratedCommit {
  type: CommitType;
  scope?: string;
  subject: string;
  body: string;
  fullMessage: string;
}

// ---------------------------------------------------------------------------
// Terminal Formatting Helpers
// ---------------------------------------------------------------------------

const c = {
  reset: "\x1b[0m",
  bold: "\x1b[1m",
  dim: "\x1b[2m",
  green: "\x1b[32m",
  yellow: "\x1b[33m",
  blue: "\x1b[34m",
  magenta: "\x1b[35m",
  cyan: "\x1b[36m",
  red: "\x1b[31m",
};

function timestamp(): string {
  const now = new Date();
  return now.toTimeString().slice(0, 8);
}

function logInfo(msg: string) {
  console.log(`${c.dim}[${timestamp()}]${c.reset} ${c.cyan}ℹ${c.reset} ${msg}`);
}

function logSuccess(msg: string) {
  console.log(`${c.dim}[${timestamp()}]${c.reset} ${c.green}✔${c.reset} ${msg}`);
}

function logWarn(msg: string) {
  console.log(`${c.dim}[${timestamp()}]${c.reset} ${c.yellow}⚠${c.reset} ${msg}`);
}

function logError(msg: string) {
  console.error(`${c.dim}[${timestamp()}]${c.reset} ${c.red}✖${c.reset} ${msg}`);
}

// ---------------------------------------------------------------------------
// Git Helpers
// ---------------------------------------------------------------------------

function runGit(gitArgs: string[]): { ok: boolean; stdout: string; stderr: string; code: number } {
  const proc = Bun.spawnSync(["git", ...gitArgs], {
    cwd: ROOT_DIR,
    stdout: "pipe",
    stderr: "pipe",
  });
  return {
    ok: proc.exitCode === 0,
    stdout: new TextDecoder().decode(proc.stdout).trimEnd(),
    stderr: new TextDecoder().decode(proc.stderr).trimEnd(),
    code: proc.exitCode,
  };
}

function isGitRepo(): boolean {
  return runGit(["rev-parse", "--is-inside-work-tree"]).ok;
}

function getCurrentBranch(): string {
  const res = runGit(["rev-parse", "--abbrev-ref", "HEAD"]);
  return res.ok && res.stdout ? res.stdout.trim() : "unknown";
}

function hasBlockingGitOperation(): string | null {
  const gitDirRes = runGit(["rev-parse", "--git-dir"]);
  if (!gitDirRes.ok) return "git directory unavailable";
  const gitDir = resolve(ROOT_DIR, gitDirRes.stdout.trim());

  if (existsSync(resolve(gitDir, "index.lock"))) return "git index is locked";
  if (existsSync(resolve(gitDir, "MERGE_HEAD"))) return "merge in progress";
  if (existsSync(resolve(gitDir, "REBASE_HEAD")) || existsSync(resolve(gitDir, "rebase-merge")) || existsSync(resolve(gitDir, "rebase-apply"))) {
    return "rebase in progress";
  }
  if (existsSync(resolve(gitDir, "CHERRY_PICK_HEAD"))) return "cherry-pick in progress";
  return null;
}

function hasWorkingTreeChanges(): boolean {
  const res = runGit(["status", "--porcelain"]);
  return res.ok && res.stdout.trim().length > 0;
}

function getStagedChanges(): FileChange[] {
  const statusRes = runGit(["diff", "--cached", "--name-status", "-M"]);
  if (!statusRes.ok || !statusRes.stdout.trim()) return [];

  const numstatRes = runGit(["diff", "--cached", "--numstat", "-M"]);
  const statsMap = new Map<string, { additions: number; deletions: number }>();

  if (numstatRes.ok && numstatRes.stdout.trim()) {
    for (const line of numstatRes.stdout.split(/\r?\n/)) {
      if (!line.trim()) continue;
      const parts = line.split("\t");
      if (parts.length < 3) continue;
      const additions = parts[0] === "-" ? 0 : Number(parts[0]) || 0;
      const deletions = parts[1] === "-" ? 0 : Number(parts[1]) || 0;
      // For renames, numstat may output 4 columns or "{old => new}"
      const filePath = parts.length >= 4 ? parts[3] : parts[2];
      statsMap.set(normalizePath(filePath), { additions, deletions });
    }
  }

  const changes: FileChange[] = [];
  for (const line of statusRes.stdout.split(/\r?\n/)) {
    if (!line.trim()) continue;
    const parts = line.split("\t");
    const rawStatus = parts[0].trim();
    const status = rawStatus[0] as FileChangeStatus;

    if ((status === "R" || status === "C") && parts.length >= 3) {
      const oldPath = normalizePath(parts[1]);
      const newPath = normalizePath(parts[2]);
      const stat = statsMap.get(newPath) ?? { additions: 0, deletions: 0 };
      changes.push({ status, oldPath, path: newPath, ...stat });
    } else if (parts.length >= 2) {
      const filePath = normalizePath(parts[1]);
      const stat = statsMap.get(filePath) ?? { additions: 0, deletions: 0 };
      changes.push({ status, path: filePath, ...stat });
    }
  }

  return changes;
}

function getWorkingTreeChanges(): FileChange[] {
  const statusRes = runGit(["status", "--porcelain", "-uall"]);
  if (!statusRes.ok || !statusRes.stdout.trim()) return [];

  const numstatRes = runGit(["diff", "--numstat", "-M"]);
  const statsMap = new Map<string, { additions: number; deletions: number }>();

  if (numstatRes.ok && numstatRes.stdout.trim()) {
    for (const line of numstatRes.stdout.split(/\r?\n/)) {
      if (!line.trim()) continue;
      const parts = line.split("\t");
      if (parts.length < 3) continue;
      const additions = parts[0] === "-" ? 0 : Number(parts[0]) || 0;
      const deletions = parts[1] === "-" ? 0 : Number(parts[1]) || 0;
      const filePath = parts.length >= 4 ? parts[3] : parts[2];
      statsMap.set(normalizePath(filePath), { additions, deletions });
    }
  }

  const changes: FileChange[] = [];
  for (const line of statusRes.stdout.split(/\r?\n/)) {
    if (!line.trim()) continue;
    const xy = line.slice(0, 2);
    const rawPath = line.slice(3).trim();

    let status: FileChangeStatus = "M";
    if (xy === "??" || xy.includes("A")) status = "A";
    else if (xy.includes("D")) status = "D";
    else if (xy.includes("R")) status = "R";
    else if (xy.includes("C")) status = "C";

    if (status === "R" && rawPath.includes(" -> ")) {
      const [oldP, newP] = rawPath.split(" -> ");
      const filePath = normalizePath(newP);
      const stat = statsMap.get(filePath) ?? { additions: 0, deletions: 0 };
      changes.push({ status, oldPath: normalizePath(oldP), path: filePath, ...stat });
    } else {
      const filePath = normalizePath(rawPath);
      const stat = statsMap.get(filePath) ?? { additions: 0, deletions: 0 };
      changes.push({ status, path: filePath, ...stat });
    }
  }

  return changes;
}

function getWorkingTreeDiff(): string {
  const res = runGit(["diff", "-U0", "--no-color"]);
  return res.ok ? res.stdout : "";
}

function getWorkingTreeWhitespaceOnlyCheck(): boolean {
  const res = runGit(["diff", "-w", "--no-color"]);
  return res.ok && res.stdout.trim().length === 0;
}

function getStagedDiff(): string {
  const res = runGit(["diff", "--cached", "-U0", "--no-color"]);
  return res.ok ? res.stdout : "";
}

function getStagedWhitespaceOnlyCheck(): boolean {
  // If `git diff --cached -w` produces empty output while staged changes exist
  // and all files are Modified, then the change is purely whitespace/formatting.
  const res = runGit(["diff", "--cached", "-w", "--no-color"]);
  return res.ok && res.stdout.trim().length === 0;
}

// ---------------------------------------------------------------------------
// Path & Symbol Analysis
// ---------------------------------------------------------------------------

function normalizePath(p: string): string {
  return p.replace(/\\/g, "/").replace(/^"(.*)"$/, "$1");
}

function isIgnoredWatchPath(rawPath: string): boolean {
  const normalized = normalizePath(rawPath);
  const segments = normalized.split("/");
  if (segments.some((seg) => IGNORED_PATH_SEGMENTS.has(seg))) return true;
  const ext = extname(normalized).toLowerCase();
  if (IGNORED_EXTENSIONS.has(ext)) return true;
  if (basename(normalized).startsWith(".#") || basename(normalized).endsWith("~")) return true;
  return false;
}

function isDocFile(p: string): boolean {
  const lower = p.toLowerCase();
  return (
    lower.endsWith(".md") ||
    lower.endsWith(".txt") ||
    lower.startsWith("docs/") ||
    basename(lower) === "license" ||
    basename(lower).startsWith("readme") ||
    basename(lower).startsWith("changelog")
  );
}

function isTestFile(p: string): boolean {
  const lower = p.toLowerCase();
  return (
    lower.startsWith("test/") ||
    lower.startsWith("tests/") ||
    lower.startsWith("integration_test/") ||
    lower.includes("_test.") ||
    lower.includes(".test.") ||
    lower.includes(".spec.")
  );
}

function isCiFile(p: string): boolean {
  const lower = p.toLowerCase();
  return (
    lower.startsWith(".github/workflows/") ||
    lower === ".gitlab-ci.yml" ||
    lower === "codemagic.yaml" ||
    lower.startsWith("fastlane/")
  );
}

function isBuildFile(p: string): boolean {
  const lower = p.toLowerCase();
  const base = basename(lower);
  return (
    base === "pubspec.yaml" ||
    base === "pubspec.lock" ||
    base === "package.json" ||
    base === "bun.lock" ||
    base === "bun.lockb" ||
    base === "package-lock.json" ||
    base === "build.gradle" ||
    base === "build.gradle.kts" ||
    base === "settings.gradle" ||
    base === "settings.gradle.kts" ||
    base === "gradle.properties" ||
    base === "podfile" ||
    base === "podfile.lock" ||
    base === "dockerfile" ||
    base === "makefile" ||
    lower.startsWith("android/gradle/")
  );
}

function isChoreConfigFile(p: string): boolean {
  const lower = p.toLowerCase();
  const base = basename(lower);
  return (
    base === ".gitignore" ||
    base === ".metadata" ||
    base === "analysis_options.yaml" ||
    base === ".env.example" ||
    base === "devtools_options.yaml" ||
    base.startsWith(".eslintrc") ||
    base.startsWith(".prettierrc") ||
    lower.startsWith("scripts/") ||
    lower.startsWith("tool/") ||
    lower.startsWith(".github/") ||
    (lower.startsWith("android/") && !isBuildFile(p)) ||
    (lower.startsWith("ios/") && !isBuildFile(p))
  );
}

function isAppSourceCodeFile(p: string): boolean {
  const lower = p.toLowerCase();
  const ext = extname(lower);
  if (isTestFile(p) || lower.startsWith("scripts/")) return false;
  if (lower.startsWith("android/") || lower.startsWith("ios/")) return false;
  return [".dart", ".ts", ".tsx", ".js", ".jsx"].includes(ext);
}

function isNativeSourceCodeFile(p: string): boolean {
  const ext = extname(p).toLowerCase();
  return [".kt", ".swift", ".java", ".m", ".mm"].includes(ext) && !isTestFile(p);
}

function isSourceCodeFile(p: string): boolean {
  return isAppSourceCodeFile(p) || isNativeSourceCodeFile(p);
}

function humanizeFileName(filePath: string): string {
  const ext = extname(filePath);
  const name = basename(filePath, ext);
  if (name.toLowerCase() === "readme") {
    const parent = filePath.split("/").slice(-2, -1)[0];
    return parent ? `${parent} README` : "README";
  }
  return name
    .replace(/([a-z0-9])([A-Z])/g, "$1 $2")
    .replace(/[_-]+/g, " ")
    .replace(/\s+/g, " ")
    .trim()
    .toLowerCase();
}

function detectFileScope(filePath: string): string | undefined {
  const parts = filePath.split("/");
  if (parts[0] === "lib") {
    if (parts[1] === "features" && parts[2]) return parts[2];
    if (parts[1] === "core" && parts[2]) return parts[2];
    if (parts[1] === "app" && parts[2] && !parts[2].endsWith(".dart")) return parts[2];
    if (parts[1] === "app") return "app";
    if (parts[1] === "main.dart") return "app";
    return parts[1]?.replace(/\.dart$/, "");
  }
  if (parts[0] === "test" && parts[1] && !parts[1].endsWith(".dart")) {
    return parts[1];
  }
  if (parts[0] === "docs") {
    const base = basename(filePath, extname(filePath)).toLowerCase();
    return base === "api" ? "api" : "docs";
  }
  if (parts[0] === "scripts") return "scripts";
  if (parts[0] === "android") return "android";
  if (parts[0] === "ios") return "ios";

  const base = basename(filePath).toLowerCase();
  if (base === "pubspec.yaml" || base === "pubspec.lock" || base === "package.json") return "deps";
  if (base === "analysis_options.yaml") return "lint";
  if (base === ".gitignore") return "git";
  return undefined;
}

function detectOverallScope(changes: FileChange[]): string | undefined {
  const scopeWeights = new Map<string, number>();

  for (const ch of changes) {
    const scope = detectFileScope(ch.path);
    if (!scope) continue;
    const weight = Math.max(1, ch.additions + ch.deletions);
    scopeWeights.set(scope, (scopeWeights.get(scope) ?? 0) + weight);
  }

  if (scopeWeights.size === 0) return undefined;
  if (scopeWeights.size === 1) return [...scopeWeights.keys()][0];

  // If one dominant scope accounts for >= 75% of changes, use it
  const sorted = [...scopeWeights.entries()].sort((a, b) => b[1] - a[1]);
  const total = sorted.reduce((sum, [, w]) => sum + w, 0);
  if (sorted[0][1] / total >= 0.75) {
    return sorted[0][0];
  }

  // Multiple equal scopes -> omit scope (Conventional Commits best practice)
  return undefined;
}

interface DiffSignals {
  addedLines: string[];
  removedLines: string[];
  addedSymbols: string[];
  addedDeps: string[];
  removedDeps: string[];
  hasFixSignal: boolean;
  hasPerfSignal: boolean;
  hasNewFeatureSignal: boolean;
}

function analyzeDiffContent(diff: string, changes: FileChange[]): DiffSignals {
  const addedLines: string[] = [];
  const removedLines: string[] = [];
  const addedSymbols = new Set<string>();
  const addedDeps = new Set<string>();
  const removedDeps = new Set<string>();

  let currentFile = "";
  for (const line of diff.split(/\r?\n/)) {
    if (line.startsWith("+++ b/")) {
      currentFile = line.slice(6);
      continue;
    }
    if (line.startsWith("+++") || line.startsWith("---")) continue;

    if (line.startsWith("+")) {
      const content = line.slice(1);
      addedLines.push(content);

      // Extract Dart / TS / JS symbols
      const classMatch = content.match(/\b(?:class|enum|mixin|extension|typedef)\s+([A-Z][A-Za-z0-9_]*)/);
      if (classMatch) addedSymbols.add(classMatch[1]);

      const fnMatch = content.match(
        /\b(?:Future<[^>]+>|Stream<[^>]+>|Widget|void|bool|int|double|String|function|async\s+function)\s+([a-zA-Z_][A-Za-z0-9_]*)\s*\(/
      );
      if (fnMatch && !["build", "initState", "dispose", "main", "toString", "if", "for", "while", "switch", "catch"].includes(fnMatch[1])) {
        addedSymbols.add(fnMatch[1]);
      }

      // Extract pubspec.yaml dependency additions
      if (currentFile === "pubspec.yaml") {
        const depMatch = content.match(/^\s{2}([a-z][a-z0-9_]+)\s*:/);
        if (depMatch && !["sdk", "flutter", "uses-material-design", "assets", "fonts"].includes(depMatch[1])) {
          addedDeps.add(depMatch[1]);
        }
      }
    } else if (line.startsWith("-")) {
      const content = line.slice(1);
      removedLines.push(content);

      if (currentFile === "pubspec.yaml") {
        const depMatch = content.match(/^\s{2}([a-z][a-z0-9_]+)\s*:/);
        if (depMatch && !["sdk", "flutter", "uses-material-design", "assets", "fonts"].includes(depMatch[1])) {
          removedDeps.add(depMatch[1]);
        }
      }
    }
  }

  const addedText = addedLines.join("\n");
  const removedText = removedLines.join("\n");

  // Detect bug-fix patterns in added code
  const fixPatterns = [
    /\bif\s*\(\s*!mounted\s*\)/,
    /\btry\s*\{/,
    /\bcatch\s*\(/,
    /\bonError\b/,
    /\bnull\b/,
    /\?\?/,
    /\?\./,
    /!=\s*null/,
    /==\s*null/,
    /\bfix(?:ed|es|ing)?\b/i,
    /\bbug\b/i,
    /\bprevent\b/i,
    /\bguard\b/i,
    /\bfallback\b/i,
    /\bhandle[A-Z]\w*Error\b/,
    /\bclamp\(/,
    /\bisEmpty\b|\bisNotEmpty\b/,
  ];

  // Count fix patterns that are NEWLY introduced (present in added, not just moved from removed)
  let fixScore = 0;
  for (const pattern of fixPatterns) {
    if (pattern.test(addedText) && !pattern.test(removedText)) {
      fixScore++;
    }
  }

  const perfPatterns = [
    /\bconst\s+[A-Z][A-Za-z0-9_]*\s*\(/,
    /\bListView\.builder\b/,
    /\bSliverList\b/,
    /\bcompute\s*\(/,
    /\bcache\b|\bmemoize\b|\bdebounce\b|\bthrottle\b/i,
    /\bRepaintBoundary\b/,
    /\bAutomaticKeepAliveClientMixin\b/,
  ];

  let perfScore = 0;
  for (const pattern of perfPatterns) {
    if (pattern.test(addedText) && !pattern.test(removedText)) {
      perfScore++;
    }
  }

  const totalAdded = changes.reduce((s, x) => s + x.additions, 0);
  const totalRemoved = changes.reduce((s, x) => s + x.deletions, 0);

  const hasNewFeatureSignal =
    addedSymbols.size > 0 ||
    changes.some((ch) => ch.status === "A" && isSourceCodeFile(ch.path)) ||
    (totalAdded > 20 && totalAdded > totalRemoved * 2);

  return {
    addedLines,
    removedLines,
    addedSymbols: [...addedSymbols],
    addedDeps: [...addedDeps],
    removedDeps: [...removedDeps],
    hasFixSignal: fixScore >= 1 && !changes.every((ch) => ch.status === "A"),
    hasPerfSignal: perfScore >= 2,
    hasNewFeatureSignal,
  };
}

function detectCommitType(changes: FileChange[], signals: DiffSignals, isWhitespaceOnly: boolean): CommitType {
  const paths = changes.map((ch) => ch.path);

  // 1. Pure single-category non-code files
  if (paths.every(isDocFile)) return "docs";
  if (paths.every(isTestFile)) return "test";
  if (paths.every(isCiFile)) return "ci";
  if (paths.every(isBuildFile)) return "build";
  if (paths.every((p) => isChoreConfigFile(p) || isBuildFile(p))) {
    return paths.some(isBuildFile) && !paths.some((p) => p.startsWith("scripts/")) ? "build" : "chore";
  }

  // 2. Formatting / whitespace-only edits
  if (isWhitespaceOnly && changes.every((ch) => ch.status === "M")) {
    return "style";
  }

  // 3. Pure renames / moves
  if (changes.every((ch) => ch.status === "R")) {
    return "refactor";
  }

  // 4. Pure deletions
  if (changes.every((ch) => ch.status === "D")) {
    return paths.some(isSourceCodeFile) ? "refactor" : "chore";
  }

  // 5. Source code changes (app code always counts; native code counts when it is the focus)
  const appCodeChanges = changes.filter((ch) => isAppSourceCodeFile(ch.path));
  const nativeCodeChanges = changes.filter((ch) => isNativeSourceCodeFile(ch.path));
  const codeChanges =
    appCodeChanges.length > 0
      ? appCodeChanges
      : nativeCodeChanges.length > 0 && nativeCodeChanges.length >= changes.length * 0.5
        ? nativeCodeChanges
        : [];
  if (codeChanges.length > 0) {
    const allAdded = codeChanges.every((ch) => ch.status === "A");
    if (allAdded) return "feat";

    const totalAdded = codeChanges.reduce((s, x) => s + x.additions, 0);
    const totalRemoved = codeChanges.reduce((s, x) => s + x.deletions, 0);

    // Small-to-medium targeted edit with bug-fix signal -> fix
    if (signals.hasFixSignal && totalAdded <= 60 && !codeChanges.some((ch) => ch.status === "A")) {
      return "fix";
    }

    // Performance optimizations
    if (signals.hasPerfSignal && !codeChanges.some((ch) => ch.status === "A")) {
      return "perf";
    }

    // New feature files or significant new symbols/logic
    if (signals.hasNewFeatureSignal) {
      return "feat";
    }

    // Balanced edits with notable deletions -> refactor
    if (totalRemoved >= 8 && Math.abs(totalAdded - totalRemoved) <= Math.max(totalAdded, totalRemoved) * 0.5) {
      return "refactor";
    }

    // Small modification to existing code without clear new feature -> fix or refactor
    if (totalAdded <= 15 && totalRemoved > 0) {
      return signals.hasFixSignal ? "fix" : "refactor";
    }

    return "feat";
  }

  return "chore";
}

function humanizeSymbol(sym: string): string {
  return sym
    .replace(/^_+/, "")
    .replace(/([a-z0-9])([A-Z])/g, "$1 $2")
    .toLowerCase()
    .trim();
}

function buildSubject(type: CommitType, scope: string | undefined, changes: FileChange[], signals: DiffSignals): string {
  // Special case: dependency updates in pubspec.yaml
  if (type === "build" && (signals.addedDeps.length > 0 || signals.removedDeps.length > 0)) {
    if (signals.addedDeps.length > 0 && signals.removedDeps.length === 0) {
      const list = signals.addedDeps.slice(0, 3).join(", ");
      const more = signals.addedDeps.length > 3 ? ` and ${signals.addedDeps.length - 3} more` : "";
      return `add ${list}${more} ${signals.addedDeps.length === 1 ? "dependency" : "dependencies"}`;
    }
    if (signals.removedDeps.length > 0 && signals.addedDeps.length === 0) {
      const list = signals.removedDeps.slice(0, 3).join(", ");
      return `remove ${list} ${signals.removedDeps.length === 1 ? "dependency" : "dependencies"}`;
    }
    return "update project dependencies";
  }

  // Single file change -> very specific subject
  if (changes.length === 1) {
    const ch = changes[0];
    const target = humanizeFileName(ch.path);

    if (ch.status === "R" && ch.oldPath) {
      return `rename ${humanizeFileName(ch.oldPath)} to ${target}`;
    }
    if (ch.status === "A") {
      return `add ${target}`;
    }
    if (ch.status === "D") {
      return `remove ${target}`;
    }

    if (type === "style") return `format ${target}`;
    if (type === "perf") return `optimize ${target}`;
    if (type === "fix") {
      if (signals.addedSymbols.length === 1) {
        return `handle ${humanizeSymbol(signals.addedSymbols[0])} in ${target}`;
      }
      return `fix issue in ${target}`;
    }
    if (type === "feat" && signals.addedSymbols.length === 1) {
      return `add ${humanizeSymbol(signals.addedSymbols[0])} in ${target}`;
    }
    if (type === "refactor") return `refactor ${target}`;
    if (type === "docs") return `update ${target} documentation`;
    if (type === "test") return `update ${target}`;
    return `update ${target}`;
  }

  // Multiple files changed
  const added = changes.filter((ch) => ch.status === "A");
  const modified = changes.filter((ch) => ch.status === "M");
  const deleted = changes.filter((ch) => ch.status === "D");
  const renamed = changes.filter((ch) => ch.status === "R");

  let verb = "update";
  if (added.length === changes.length) verb = "add";
  else if (deleted.length === changes.length) verb = "remove";
  else if (renamed.length === changes.length) verb = "rename";
  else if (type === "style") verb = "format";
  else if (type === "fix") verb = "fix";
  else if (type === "refactor") verb = "refactor";
  else if (type === "perf") verb = "optimize";
  else if (added.length > modified.length) verb = "add";

  // Pick up to 2 most significant files (by line changes)
  const prioritized = [...changes]
    .sort((a, b) => b.additions + b.deletions - (a.additions + a.deletions))
    .map((ch) => humanizeFileName(ch.path));

  const uniqueNames = [...new Set(prioritized)];

  if (uniqueNames.length === 2) {
    return `${verb} ${uniqueNames[0]} and ${uniqueNames[1]}`;
  }

  const remaining = changes.length - 2;
  if (scope) {
    return `${verb} ${uniqueNames[0]}, ${uniqueNames[1]}, and ${remaining} other ${remaining === 1 ? "file" : "files"}`;
  }
  return `${verb} ${uniqueNames[0]} and ${changes.length - 1} other files`;
}

function truncateSubject(headerPrefix: string, subject: string, maxLen = 72): string {
  const available = maxLen - headerPrefix.length;
  if (subject.length <= available) return subject;
  return subject.slice(0, Math.max(12, available - 3)).trimEnd() + "...";
}

function buildBody(changes: FileChange[]): string {
  const statusLabel: Record<FileChangeStatus, string> = {
    A: "Added",
    M: "Modified",
    D: "Deleted",
    R: "Renamed",
    C: "Copied",
    U: "Updated",
  };

  const lines = changes.slice(0, 20).map((ch) => {
    const label = statusLabel[ch.status] ?? "Changed";
    const stat = ch.additions || ch.deletions ? ` (+${ch.additions}/-${ch.deletions})` : "";
    if (ch.status === "R" && ch.oldPath) {
      return `- ${label}: ${ch.oldPath} -> ${ch.path}${stat}`;
    }
    return `- ${label}: ${ch.path}${stat}`;
  });

  if (changes.length > 20) {
    lines.push(`- ...and ${changes.length - 20} more files`);
  }

  return lines.join("\n");
}

function generateCommitMessage(changes: FileChange[], diff: string, isWhitespaceOnly: boolean): GeneratedCommit {
  const signals = analyzeDiffContent(diff, changes);
  const type = detectCommitType(changes, signals, isWhitespaceOnly);
  const scope = detectOverallScope(changes);
  const headerPrefix = scope ? `${type}(${scope}): ` : `${type}: `;
  const rawSubject = buildSubject(type, scope, changes, signals);
  const subject = truncateSubject(headerPrefix, rawSubject);
  const body = changes.length > 1 ? buildBody(changes) : "";
  const fullMessage = body ? `${headerPrefix}${subject}\n\n${body}` : `${headerPrefix}${subject}`;

  return { type, scope, subject, body, fullMessage };
}

// ---------------------------------------------------------------------------
// Auto-Commit Engine
// ---------------------------------------------------------------------------

let isCommitting = false;
let pendingRecheck = false;
let debounceTimer: ReturnType<typeof setTimeout> | null = null;
let pollTimer: ReturnType<typeof setInterval> | null = null;
let watcher: FSWatcher | null = null;
let totalCommits = 0;

async function processChanges(trigger: string) {
  if (isCommitting) {
    pendingRecheck = true;
    return;
  }

  const blocker = hasBlockingGitOperation();
  if (blocker) {
    logWarn(`Skipping commit (${blocker}). Will retry on next change.`);
    return;
  }

  if (!hasWorkingTreeChanges()) {
    return;
  }

  isCommitting = true;
  try {
    if (DRY_RUN) {
      const changes = getWorkingTreeChanges();
      if (changes.length === 0) return;

      const diff = getWorkingTreeDiff();
      const isWhitespaceOnly = getWorkingTreeWhitespaceOnlyCheck();
      const commit = generateCommitMessage(changes, diff, isWhitespaceOnly);
      const header = commit.scope ? `${commit.type}(${commit.scope}): ${commit.subject}` : `${commit.type}: ${commit.subject}`;

      logInfo(`[DRY-RUN] (${trigger}) Would commit ${changes.length} ${changes.length === 1 ? "file" : "files"}:`);
      console.log(`  ${c.bold}${c.magenta}${header}${c.reset}`);
      if (commit.body) {
        for (const line of commit.body.split("\n")) {
          console.log(`  ${c.dim}${line}${c.reset}`);
        }
      }
      return;
    }

    // Stage all changes (respects .gitignore)
    const addRes = runGit(["add", "-A"]);
    if (!addRes.ok) {
      logError(`Failed to stage changes: ${addRes.stderr}`);
      return;
    }

    const changes = getStagedChanges();
    if (changes.length === 0) {
      return;
    }

    const diff = getStagedDiff();
    const isWhitespaceOnly = getStagedWhitespaceOnlyCheck();
    const commit = generateCommitMessage(changes, diff, isWhitespaceOnly);
    const header = commit.scope ? `${commit.type}(${commit.scope}): ${commit.subject}` : `${commit.type}: ${commit.subject}`;

    const commitArgs = ["commit", "-m", header];
    if (commit.body) {
      commitArgs.push("-m", commit.body);
    }

    const commitRes = runGit(commitArgs);
    if (!commitRes.ok) {
      logError(`git commit failed: ${commitRes.stderr || commitRes.stdout}`);
      return;
    }

    const hashRes = runGit(["rev-parse", "--short", "HEAD"]);
    const shortHash = hashRes.ok ? hashRes.stdout.trim() : "???????";
    totalCommits++;

    logSuccess(
      `${c.bold}${c.green}${shortHash}${c.reset} ${c.bold}${header}${c.reset} ${c.dim}(${changes.length} ${changes.length === 1 ? "file" : "files"})${c.reset}`
    );
  } finally {
    isCommitting = false;
    if (pendingRecheck && !RUN_ONCE) {
      pendingRecheck = false;
      scheduleCommit("queued changes");
    }
  }
}

function scheduleCommit(trigger: string) {
  if (debounceTimer) {
    clearTimeout(debounceTimer);
  }
  debounceTimer = setTimeout(() => {
    debounceTimer = null;
    void processChanges(trigger);
  }, DEBOUNCE_MS);
}

function shutdown(signal: string) {
  console.log("");
  logInfo(`Stopping auto-commit watcher (${signal})...`);
  if (debounceTimer) clearTimeout(debounceTimer);
  if (pollTimer) clearInterval(pollTimer);
  if (watcher) watcher.close();
  logSuccess(`Session finished. Total local commits created: ${totalCommits} (no push performed).`);
  process.exit(0);
}

// ---------------------------------------------------------------------------
// Entrypoint
// ---------------------------------------------------------------------------

async function main() {
  if (!isGitRepo()) {
    logError(`Not a git repository: ${ROOT_DIR}`);
    process.exit(1);
  }

  const branch = getCurrentBranch();

  console.log("");
  console.log(`${c.bold}${c.cyan}Auto-Commit Watcher (Local Only / No Push)${c.reset}`);
  console.log(`${c.dim}────────────────────────────────────────────────────${c.reset}`);
  console.log(`  Repo     : ${ROOT_DIR}`);
  console.log(`  Branch   : ${c.yellow}${branch}${c.reset}`);
  console.log(`  Debounce : ${DEBOUNCE_MS}ms`);
  console.log(`  Mode     : ${DRY_RUN ? `${c.yellow}DRY-RUN (no commits)${c.reset}` : `${c.green}LIVE (local commit only, no push)${c.reset}`}`);
  console.log(`${c.dim}────────────────────────────────────────────────────${c.reset}`);

  if (RUN_ONCE) {
    await processChanges("single pass");
    return;
  }

  console.log(`  Press ${c.bold}Ctrl+C${c.reset} to stop watching.\n`);

  process.on("SIGINT", () => shutdown("SIGINT"));
  process.on("SIGTERM", () => shutdown("SIGTERM"));

  // Check if there are already uncommitted changes at startup
  if (hasWorkingTreeChanges()) {
    logInfo("Detected existing uncommitted changes. Scheduling initial commit...");
    scheduleCommit("initial scan");
  } else {
    logInfo("Working tree clean. Watching for file changes...");
  }

  // Primary file watcher
  try {
    watcher = watch(ROOT_DIR, { recursive: true }, (_eventType, filename) => {
      if (!filename) return;
      const rel = normalizePath(relative(ROOT_DIR, resolve(ROOT_DIR, filename.toString())));
      if (!rel || isIgnoredWatchPath(rel)) return;
      scheduleCommit(rel);
    });

    watcher.on("error", (err) => {
      logWarn(`File watcher warning: ${err.message} (polling fallback still active)`);
    });
  } catch (err) {
    logWarn(`Native fs.watch unavailable (${String(err)}). Using polling fallback.`);
  }

  // Safety-net polling in case OS misses rename/delete events
  pollTimer = setInterval(() => {
    if (!isCommitting && !debounceTimer && hasWorkingTreeChanges()) {
      scheduleCommit("poll check");
    }
  }, POLL_INTERVAL_MS);
}

void main();
