# barefox

Chromeless Firefox for tiling window managers. Tab strip and address bar disappear at rest, and return when you press `Ctrl+L` or open a second tab.

![Stock Firefox vs barefox](assets/hero.png)

## Why

In Hyprland (and Omarchy), every other window on screen is just content. Your terminal has no titlebar. Your editor is edge-to-edge text. The window manager already handles splits, workspaces, and window switching.

Then you open Firefox, and ~85px of top chrome sits on every tile, even with a single tab open. Stack two browser windows on a laptop screen and ~170px goes to a tab bar holding one tab and an address bar you aren't using.

With barefox, every single-tab Firefox window tiles like a native web app or terminal, without per-site `--app` wrappers, while still being full Firefox whenever you need it.

![barefox tiled alongside a terminal in Hyprland](assets/hyprland-workspace.png)

## How it behaves

![barefox states: at rest, summoned bar, and multiple tabs](assets/on-demand.png)

- **1 tab at rest:** No tab bar, no address bar. Just the page.
- **`Ctrl+L` / `Super+L` (or any menu/extension popup):** Firefox's real navigation bar appears in place, then hides again once focus returns to the page. There is no mouse-hover trigger to fight site headers.
- **2+ tabs (`Ctrl+T` / `Super+T`):** Firefox's native tab bar shows up automatically. Close back down to one tab and it disappears again.

## Why it works well as a distro default

- **Unmodified Firefox:** Extensions, DevTools, sync, and shortcuts stay untouched. There is no fork or custom binary to ship.
- **Follows your theme:** It doesn't touch colors, so Omarchy themes and standard Firefox themes keep working as-is.
- **Tiny surface area:** The whole thing is [~30 lines of CSS](chrome/userChrome.css) and two preferences in [user.js](user.js).

## Try it

Launches Firefox in a local throwaway profile without touching your existing setup:

```bash
./run.sh https://omarchy.org
```

## Install

```bash
./install.sh
```

Restart Firefox to apply. You can also pass an explicit profile directory (`./install.sh /path/to/profile`).

## Uninstall

```bash
./uninstall.sh
```
