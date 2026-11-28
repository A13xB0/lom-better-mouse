# Better Mouse ++ for Legendary Mir

Calmer wheel zoom, and keyboard zoom.

## Wheel zoom sensitivity

Alt and the mouse wheel zoom the world one step per notch, which is twitchy. Better Mouse ++
makes it take **N notches per step** (1–10, default 3) and can reverse the wheel's direction.
Set both on its page: Settings → Addons → Better Mouse ++.

The wheel zoom is done by the client, not the interface, so an addon can't slow it at the
source. Instead the addon notices each step the client makes while Alt is held, puts it back,
and counts it: every Nth step in the same direction becomes a real one (turning back resets
the count). That step can show for a single frame before it is put back. Untick "Slow down Alt
and wheel zoom" to get the game's own behaviour.

## Zoom keys

| Keys | Does |
|---|---|
| Ctrl `=` / Ctrl `+` | zoom in one step |
| Ctrl `-` | zoom out one step |
| Ctrl `0` | back to 1x |

On Settings → Controls, rebindable; they don't fire while you're typing. The numpad + and −
aren't bound (the client gives addons no keypad key names).

Both change the game's own `Graphics.WorldZoom` setting (1–8), so the level is saved as usual,
and a short "Zoom 3x" shows near the top of the screen.

## Install

```sh
./install.sh      # copies better_mouse/ into the game's addons folder
```

Then type `/reload` in the game's chat line.
