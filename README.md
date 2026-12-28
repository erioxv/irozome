# Irozome 色染め

*"color dyeing"*. a tiny dylib tweak that dyes your LiveContainer apps. no jailbreak, no Mac.

## colors

| | color | |
|---|---|---|
| 1 | fuji 藤 | purple |
| 2 | sakura 桜 | pink |
| 3 | matcha 抹茶 | green |
| 4 | sora 空 | sky blue |
| 5 | momiji 紅葉 | maple red |
| 6 | mikan 蜜柑 | orange |
| 7 | yuzu 柚子 | yellow |
| 8 | mizu 水 | aqua |
| 9 | kuro 黒 | plain dark, no tint |

## tutorial

you need LiveContainer already set up.

1. download `Irozome.dylib` from [releases](https://github.com/erioxv/irozome/releases/latest)
2. LiveContainer → **Tweaks**
3. import it on the main screen (not in a folder) so every app gets it
4. tap **Sign**
5. force close LiveContainer and open any app
6. **hold with three fingers** to switch colors. the name pops up at the top

want it in one app only? put it in its own folder and pick that folder in the app's settings under **Tweak Folder**.

## how it works

- lays a light see-through color over the screen, so it shows even in apps that draw their own colors
- sets the accent color where the app allows it
- swaps the system font for the rounded one and forces dark mode
- remembers your color for each app

the screen tint also covers photos and videos. switch to **kuro** when you want true colors. some apps keep their blue buttons.

## if something breaks

- app crashes: delete `Irozome.dylib` from Tweaks
- "code signature invalid": tap **Sign** again, or run JIT-Less Mode Diagnose in LiveContainer settings

## credits 💛

- **[erioxv](https://github.com/erioxv)**: idea, direction, colors and testing
- **Claude** (by Anthropic): wrote the code
