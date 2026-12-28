# unstock 🎨

make your LiveContainer apps look less stock. a tiny dylib tweak, no jailbreak.

## what you get

| color | |
|---|---|
| sunset purple | the default |
| sakura pink | |
| matcha green | |

plus a rounded font and forced dark mode.

**hold with three fingers** (about a second) to switch colors. you'll feel a tap.

## how to apply

1. download `Unstock.dylib` from [releases](https://github.com/erioxv/unstock/releases/latest)
2. open LiveContainer and go to **Tweaks**
3. import the dylib in the **main** Tweaks screen, not inside a folder, so every app gets it
4. tap **Sign** and wait for it to finish
5. force close LiveContainer, open any app, done

only want it in one app? make a folder, put the dylib in there, then hold the app, **Settings**, **Tweak Folder**, pick it.

## if something breaks

- **app crashes**: delete `Unstock.dylib` from Tweaks, open the app again
- **code signature invalid**: tap **Sign** again. still broken? LiveContainer Settings, JIT-Less Mode Diagnose
- **some stuff didn't change color**: close and reopen the app. games, web apps and apps with their own design may barely change

## credits

made by erioxv, with Claude writing the code
