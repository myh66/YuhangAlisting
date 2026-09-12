import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { mkdtemp, mkdir, readFile, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { promisify } from "node:util";
import test from "node:test";
import { extractWindowsZip } from "./windows-archive.js";

const execFileAsync = promisify(execFile);

test("Windows ZIP extraction preserves spaces, Unicode and PowerShell metacharacters", {
  skip: process.platform !== "win32",
}, async () => {
  const root = await mkdtemp(join(tmpdir(), "yuhang-zip-"));
  try {
    const source = join(root, "source");
    await mkdir(source);
    await writeFile(join(source, "alist.exe"), "archive fixture");
    const archive = join(root, "中文 space ' $value ; &.zip");
    await execFileAsync("powershell.exe", ["-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-Command",
      "$ErrorActionPreference = 'Stop'; Compress-Archive -LiteralPath $env:YUHANG_TEST_SOURCE -DestinationPath $env:YUHANG_TEST_ZIP",
    ], { windowsHide: true, env: { ...process.env, YUHANG_TEST_SOURCE: join(source, "alist.exe"), YUHANG_TEST_ZIP: archive } });
    const output = join(root, "中文 space ' $value ; &");
    await extractWindowsZip(archive, output);
    assert.equal(await readFile(join(output, "alist.exe"), "utf8"), "archive fixture");
    await assert.rejects(extractWindowsZip(join(root, "missing.zip"), output));
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});
