# Windows Desktop Custom Icon & Quick Shortcut

Custom white rounded-square DeepSeek whale icon (`#4D6BFE`) and a Windows Desktop shortcut setup for launching the source-built DeepSeek Harness Desktop app quickly.

## Files

- `dsh-custom.svg`: Vector source (`512x512`, white rounded square with `#4D6BFE` whale mark).
- `dsh-custom.ico`: High-DPI multi-size Windows icon (`16, 24, 32, 48, 64, 128, 256 px`).
- `render-custom-ico.mjs`: Regenerates `dsh-custom.ico` from `dsh-custom.svg` using the `sharp` dependency already installed in `apps/desktop`.
- `create-desktop-shortcut.ps1`: Creates `DeepSeek Harness.lnk` on the Windows Desktop pointing directly to the prepared Electron desktop runtime and refreshes the Explorer icon cache.

## Setup (Windows)

1. Build workspace artifacts and prepare the Electron desktop runtime once from the repository root:

```powershell
pnpm install
pnpm run build:artifacts
pnpm --filter @deepseek-ai/dsh-desktop exec install-electron
pnpm run start:desktop
```

2. After the first launch finishes preparing `apps/desktop/.desktop-build`, create the quick Desktop shortcut with the custom icon:

```powershell
powershell -ExecutionPolicy Bypass -File apps/desktop/windows-shortcut/create-desktop-shortcut.ps1
```

Double-clicking `DeepSeek Harness` on the Desktop launches Electron directly in 1–2 seconds without re-running the development runtime verification checks on every launch.

### Updating After `git pull`

Whenever you pull new upstream commits and rebuild (`pnpm run build:artifacts`), run `pnpm run start:desktop` once to refresh `.desktop-build`, then continue using the Desktop shortcut.

### Regenerating the ICO After Editing `dsh-custom.svg`

```powershell
node apps/desktop/windows-shortcut/render-custom-ico.mjs
powershell -ExecutionPolicy Bypass -File apps/desktop/windows-shortcut/create-desktop-shortcut.ps1
```
