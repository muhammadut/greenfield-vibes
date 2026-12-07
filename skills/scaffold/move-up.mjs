// greenfield-vibes scaffold helper: move everything from a staging folder into the project folder.
// Works in any shell (bash, PowerShell, cmd) because it's plain Node.
// - Never overwrites: if a file/folder already exists in the project, it's left in staging and reported.
// - Resumable: re-running after an interruption moves whatever is still in staging.
// - Removes the staging folder only when it's empty.
// Usage: node move-up.mjs <staging-folder> [project-folder]
import { existsSync, readdirSync, renameSync, rmdirSync, cpSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";

const staging = resolve(process.argv[2] ?? "vibes-app-tmp");
const project = resolve(process.argv[3] ?? ".");

if (!existsSync(staging)) {
  console.log(`nothing to move: ${staging} does not exist`);
  process.exit(0);
}

const moved = [];
const conflicts = [];
for (const name of readdirSync(staging)) {
  const from = join(staging, name);
  const to = join(project, name);
  if (existsSync(to)) {
    conflicts.push(name);
    continue;
  }
  try {
    renameSync(from, to);
  } catch {
    // rename can fail across drives or when a file is locked: copy, then remove the original
    cpSync(from, to, { recursive: true, errorOnExist: true, force: false });
    rmSync(from, { recursive: true, force: true });
  }
  moved.push(name);
}

let stagingRemoved = false;
if (readdirSync(staging).length === 0) {
  rmdirSync(staging);
  stagingRemoved = true;
}

console.log(JSON.stringify({ moved: moved.length, conflicts, stagingRemoved }, null, 2));
// Exit 3 when something couldn't be moved, so the caller knows to compare and merge by hand.
process.exit(conflicts.length ? 3 : 0);
