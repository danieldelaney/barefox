# barefox

A ~30-line native-first `userChrome.css` layer that turns stock Firefox into a calm, keyboard-first, zero-chrome browser—designed for tiling/minimal Linux desktops like Omarchy and GNOME.

## What it does

Only two things—leaving all buttons, toolbar customization, extensions, and themes completely up to Firefox:

1. **Pure canvas on a single tab:** Hides the tab strip when only one tab is open, and shows Firefox's native tab strip once you open a second tab (`Ctrl+T` / `Super+T`).
2. **Chrome on demand:** Hides the navigation bar at rest (with no hover trigger to collide with website headers) and reveals Firefox's native nav bar when you press `Ctrl+L` / `Super+L`, open a menu/extension popup, or customize the toolbar.

## Why ~30 lines instead of a fork or heavy CSS theme?

- **Respects every theme** (GTK/GNOME, Omarchy themes via Omafox, standard Firefox themes) without overriding a single color.
- **Zero discoverability loss:** Your real Back/Forward, Extensions, Settings, History, and Customize Toolbar stay right where you expect them when you summon the bar.
- **Resilient across updates:** No 3D rotation hacks, no layout rewrites, and zero custom binaries to maintain.

## Try it safely (isolated profile)

```bash
./run.sh example.com
```

Launches Firefox in a throwaway local `profile/` directory without touching your personal profile.

## Install

```bash
./install.sh
```

Or target a specific profile explicitly:

```bash
./install.sh /path/to/your/firefox-profile
```

Existing `userChrome.css` files are backed up automatically, and `user.js` preferences are appended inside a marked block rather than overwriting existing prefs. Restart Firefox to apply.

## Uninstall

```bash
./uninstall.sh
```

Removes the `barefox` rules and restores any backed-up `userChrome.css`.
