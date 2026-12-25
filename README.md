# barefox

A 30-line Firefox stylesheet that hides the tab bar and address bar until you need them.

![barefox tiled alongside a terminal in Hyprland](assets/hyprland.png)

On Hyprland and Omarchy, terminals and editors are pure edge-to-edge content. Browsers break that by sticking a tab bar and address bar on every tile, even with a single tab open. barefox hides the elements you're not using, so every Firefox window tiles like a native app while staying unmodified Firefox underneath.

## How it behaves

![barefox behavior animation: at rest, Ctrl+L address bar, and Ctrl+T tabs](assets/how-it-behaves.gif)

- When the browser first opens, it only shows the page.
- `Ctrl+L` works normally: it opens the address bar, and you can access whatever UI you need.
- If you have 2+ tabs open (`Ctrl+T`), the native tab bar appears automatically, and disappears when you close back down to one tab.

## Install & uninstall

Install into your default Firefox profile (or pass a profile path) and restart Firefox:

```bash
./install.sh
```

Revert anytime:

```bash
./uninstall.sh
```

## On Omarchy

Pair with [omarchy-firefox-userchrome](https://github.com/danieldelaney/omarchy-firefox-userchrome) (shown in the animation above) so the address bar, tabs, menus, and popups match your Omarchy colors, monospace font, borders, and corners too. Both install via `@import` in `userChrome.css`:

```bash
git clone https://github.com/danieldelaney/barefox && ./barefox/install.sh
git clone https://github.com/danieldelaney/omarchy-firefox-userchrome && ./omarchy-firefox-userchrome/install.sh
```
