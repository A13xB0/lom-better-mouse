# Zoom Keys for Legendary Mir

Zoom the world with the keyboard, the way a browser does:

| Keys | Does |
|---|---|
| Ctrl `=` / Ctrl `+` | zoom in one step |
| Ctrl `-` | zoom out one step |
| Ctrl `0` | back to 1x |

It steps the game's own `Graphics.WorldZoom` setting (whole numbers 1–8, the same thing Alt and the
mouse wheel change), so the level is saved like any other setting. A short "Zoom 3x" shows near
the top of the screen. All four keys are on Settings → Controls and can be rebound there. They
don't fire while you're typing.

Limits: the numpad + and − aren't bound (the client exposes no keypad key names to addons), and
Alt and the wheel still zoom too, because that is in the client and not reachable from an addon.

## Install

```sh
./install.sh      # copies zoom_keys/ into the game's addons folder
```

Then type `/reload` in the game's chat line.
