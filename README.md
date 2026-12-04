# herdr-runthrough

A mod for [Herdr](https://herdr.dev), the desktop app for terminals and coding agents: answer every agent that's
asking for you, one after another, without hunting through tabs.

![The run-through: the first of three asking agents, over the tab](shots/runthrough-light.png)

Press **⌥E** and the oldest agent that's waiting on you (Herdr says it's blocked) opens in a dialog over your tab. The
bar on top names it, its space, an ASKING badge, what it wants and its place in the run ("1 of 3"). Type your answer
straight into it: once the agent starts working again, the next one swipes in. Agents in settled tabs are left out.

| Key | Does |
|---|---|
| ⌥E | Start a run; during a run, skip the shown agent |
| ⌥⇧E | End the run and go back to the tab you started from |

At the end you get "All clear", or "Can't tell" if Herdr hasn't listed every machine's agents yet.

![All clear](shots/runthrough-end-light.png)

Lists such as [herdr-radar](https://github.com/hhdebb/herdr-radar) show you who's waiting, and you still go to each
one; this steps you through them.

Details worth knowing:

- The list is fixed when you press ⌥E, oldest first, so an agent that changes state mid-run doesn't reshuffle it.
  One you answer elsewhere, or that ends, drops out.
- Between agents a card swipes off the outgoing pane and holds the keyboard for 240 ms, so a key you're still typing
  never lands in the next agent.
- It only reads Herdr's own agent list: no files, no programs, nothing on the network.

## Install

```sh
git clone https://github.com/kevin-nous/herdr-runthrough && cd herdr-runthrough
./install.sh
```

Herdr must have run once (so `~/.config/herdr-app` exists, or set `HERDR_APP_HOME`), and the script needs `python3`.
It copies the mod into `~/.config/herdr-app/mods` and adds the keys in [keys.json](keys.json) to your `keys.json` only
where the key is free (it lists any it left alone, and backs the file up first). `./install.sh --link` symlinks the
mod instead, for working on it; `./install.sh --uninstall` takes it out again.

On macOS the ⌥ keys need Herdr's "Option as Alt" (`"option_as_alt": "on"` in `settings.json`), or ⌥E types é. Bind
other keys in `keys.json` if you'd rather keep Option for typing.

## Checking a change

```sh
node --test                 # the run-through's pure logic
node preview/shots.mjs      # a throwaway Herdr window, light and dark
```

`preview/shots.mjs` runs `install.sh` against a separate Herdr window with its own home folder and herdr-core, fills
it with made-up agents, runs `herdr-app check` on the mod, steps through a run, and saves the screenshots in `shots/`.
On a Mac the window never comes to the front or takes the keyboard (`preview/quiet.m`). Tested with Herdr 0.1.20.

MIT licence.
