import { execFile } from "node:child_process";
import { promisify } from "node:util";

const execFileAsync = promisify(execFile);

export async function extractWindowsZip(archivePath, destination) {
  // Pass paths as data: PowerShell -Command joins argv and reparses it as code.
  await execFileAsync("powershell.exe", [
    "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-Command",
    "$ErrorActionPreference = 'Stop'; Expand-Archive -LiteralPath $env:YUHANG_ARCHIVE_PATH -DestinationPath $env:YUHANG_EXTRACT_PATH -Force",
  ], {
    windowsHide: true,
    env: {
      ...process.env,
      YUHANG_ARCHIVE_PATH: archivePath,
      YUHANG_EXTRACT_PATH: destination,
    },
  });
}
