// Quality gate for the plugin marketplace: manifests, shell scripts, the
// session-start hook fixture test and `claude plugin validate`.
import { execFileSync, spawnSync } from "node:child_process";
import { readFileSync, readdirSync } from "node:fs";
import { join, relative } from "node:path";

const root = join(import.meta.dirname, "..");
const failures = [];

function walk(dir) {
  return readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    if (entry.name === ".git" || entry.name === "node_modules") return [];
    const path = join(dir, entry.name);
    return entry.isDirectory() ? walk(path) : [path];
  });
}

function hasVersion(value) {
  if (Array.isArray(value)) return value.some(hasVersion);
  if (value && typeof value === "object") {
    return Object.entries(value).some(([key, v]) => key === "version" || hasVersion(v));
  }
  return false;
}

const files = walk(root);
const rel = (path) => relative(root, path);

// 1. Every JSON file parses; the manifests carry no `version`.
const manifests = new Set([".claude-plugin/marketplace.json", "plugins/marolence/.claude-plugin/plugin.json"]);
for (const required of [...manifests, "plugins/marolence/.mcp.json", "plugins/marolence/hooks/hooks.json"]) {
  if (!files.some((f) => rel(f) === required)) failures.push(`missing ${required}`);
}
for (const file of files.filter((f) => f.endsWith(".json"))) {
  try {
    const json = JSON.parse(readFileSync(file, "utf8"));
    if (manifests.has(rel(file)) && hasVersion(json)) {
      failures.push(`${rel(file)} carries a "version": leave it out so every commit is a new version`);
    }
  } catch (error) {
    failures.push(`${rel(file)} is not valid JSON: ${error.message}`);
  }
}
console.log("json: checked");

// 2. Every shell script parses.
for (const file of files.filter((f) => f.endsWith(".sh") || rel(f) === ".githooks/pre-commit")) {
  const result = spawnSync("bash", ["-n", file], { encoding: "utf8" });
  if (result.status !== 0) failures.push(`bash -n ${rel(file)}: ${result.stderr.trim()}`);
}
console.log("bash -n: checked");

// 3. The session-start hook against fixture workspaces.
const test = spawnSync("bash", [join(root, "scripts/test-session-start.sh")], { encoding: "utf8" });
process.stdout.write(test.stdout + test.stderr);
if (test.status !== 0) failures.push("scripts/test-session-start.sh failed");

// 4. Claude Code's own validation, when the CLI is here.
const hasClaude = spawnSync("claude", ["--version"], { encoding: "utf8" }).status === 0;
if (hasClaude) {
  for (const target of [".", "plugins/marolence"]) {
    try {
      const out = execFileSync("claude", ["plugin", "validate", target], { cwd: root, encoding: "utf8" });
      console.log(`claude plugin validate ${target}: ${out.trim().split("\n").at(-1)}`);
    } catch (error) {
      failures.push(`claude plugin validate ${target} failed:\n${error.stdout ?? ""}${error.stderr ?? ""}`);
    }
  }
} else {
  console.log("claude plugin validate: skipped, the claude CLI is not on PATH");
}

if (failures.length) {
  console.error(`\nverify FAILED:\n- ${failures.join("\n- ")}`);
  process.exit(1);
}
console.log("\nverify passed");
