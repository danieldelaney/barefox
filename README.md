# barefox

A 30-line Firefox stylesheet that hides the tab bar and address bar until you need them.

![barefox tiled alongside a terminal in Hyprland](assets/hyprland.png)

On Hyprland and Omarchy, terminals and editors are pure edge-to-edge content while the window manager handles splits and workspaces. Firefox breaks that by sticking ~85px of tab bar and address bar on every tile, even with a single tab open. barefox hides both at rest so every Firefox window tiles like a native app, while staying unmodified Firefox underneath.

## How it behaves

![barefox behavior animation: at rest, Ctrl+L address bar, and Ctrl+T tabs](assets/how-it-behaves.gif)

- **1 tab at rest:** No tab bar, no address bar. Just the page.
- **`Ctrl+L` (or any menu/extension popup):** Firefox's real navigation bar drops in with the address selected, then hides again once focus returns to the page. No mouse-hover triggers fighting site headers.
- **2+ tabs (`Ctrl+T`):** Firefox's native tab bar appears automatically, and vanishes again when you close back down to one tab.

## Why a stylesheet

- **Stock Firefox, untouched:** Not a fork, wrapper, or extension. DevTools, sync, extensions, and shortcuts keep working with no custom binary to maintain.
- **Inherits every theme:** Overrides zero colors, so Omarchy themes and standard Firefox themes apply cleanly as-is.
- **30 lines to audit:** Everything lives in [chrome/userChrome.css](chrome/userChrome.css) and two preferences in [user.js](user.js).

## Try & install

Test it in a throwaway profile without touching yours:

```bash
./run.sh https://omarchy.org
```

Install into your default Firefox profile (or pass a profile path) and restart Firefox:

```bash
./install.sh
```

Revert anytime:

```bash
./uninstall.sh
```
