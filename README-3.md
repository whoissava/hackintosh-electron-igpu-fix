# hackintosh-electron-igpu-fix

Fix glitchy, flickering or black-screen Electron apps on Hackintosh (AMD APUs like Raven/Picasso, unsupported GPUs). A tiny shell script that creates a clickable macOS app which launches an Electron app (Discord by default) with GPU acceleration disabled, so you never have to type the flags in Terminal again.

It does **not** modify, patch, or redistribute the target app. It only creates a small launcher bundle in `~/Applications`.

## Why

Electron apps (Discord, Slack, VS Code, and others) use Chromium's GPU compositing, which relies on Metal on macOS. On unsupported or partially supported GPUs, this can cause glitches, flickering, black windows, or visual artifacts. This is common on:

- Hackintoshes with AMD APUs (for example Raven/Picasso such as the Ryzen 5 3500U) using NootedRed or no GPU driver at all
- Unsupported or legacy GPUs on newer macOS versions

Disabling GPU acceleration usually fixes it:

```
open -a Discord --args --disable-gpu --disable-gpu-compositing
```

This project wraps that command in a normal app you can put in the Dock.

## Why a separate launcher?

Alternatives and their drawbacks:

| Approach | Problem |
| --- | --- |
| Editing the app's `settings.json` (`enableHardwareAcceleration: false`) | Only calls `app.disableHardwareAcceleration()`. It may not disable compositing, so glitches can remain. |
| Replacing the app's executable with a wrapper script | Breaks on every update, and re-signing the app can make updates fail. |
| **External launcher (this project)** | Lives outside the app bundle, so updates don't remove it. |

## Usage

```bash
git clone https://github.com/whoissava/hackintosh-electron-igpu-fix.git
cd hackintosh-electron-igpu-fix
chmod +x create-launcher.sh
./create-launcher.sh
```

This creates `~/Applications/Discord GPU off.app` with Discord's icon. Drag it into the Dock and use it instead of the regular app.

### Other apps

Pass the app name as the first argument:

```bash
./create-launcher.sh "Slack"
```

### Custom flags

Pass flags as the second argument (quote them):

```bash
./create-launcher.sh "Discord" "--use-angle=swiftshader"
```

Default flags: `--disable-gpu --disable-gpu-compositing`

Other flags worth trying if the defaults don't work well:

- `--use-angle=swiftshader`: software rendering through SwiftShader, often smoother than fully disabling the GPU
- `--use-angle=gl`: avoids the Metal backend (may not work on every Electron version)

## Notes

- Always start the app from the launcher. Opening the original app starts it without the flags.
- If the app updates and restarts itself, it restarts without the flags. Quit it and reopen it from the launcher.
- The launcher copies the icon from the installed app on your machine. No icons or binaries are included in this repository.
- Settings and login are untouched.
- If you get "Operation not permitted", enable Terminal under System Settings → Privacy & Security → App Management (or Full Disk Access).

## Uninstall

```bash
rm -rf "$HOME/Applications/Discord GPU off.app"
```

## Proper fix for Hackintosh users

Flags are a workaround. For AMD Raven/Picasso APUs, a working graphics driver fixes the root cause for all apps at once. See [NootedRed](https://github.com/ChefKissInc/NootedRed) and check which macOS versions it supports before updating.

## Disclaimer

This project is not affiliated with, endorsed by, or sponsored by the developers or owners of any application it can be used with. All product names, logos, brands, and trademarks mentioned or used (including any app names and icons) are the property of their respective owners and are used for identification purposes only. The script does not modify, bundle, or redistribute any third-party software or assets; it only reads the icon from the app already installed on the user's machine.

## License

MIT
