# homebrew-spindle

The Homebrew tap for [Spindle](https://spindle.fyi): search everything on
your Mac, for you and your AI apps.

In short:

```sh
brew tap spindle-fyi/spindle
brew install spindle-fyi/spindle/spindle
spindle install
spindle ui
```

Spindle searches everything on your Mac (your notes, browser history,
AI chats, Messages, Mail, the folders you choose) from one search box, and
lets your AI apps search it too. It runs on your Mac only; nothing you
index leaves it.

There are two parts:

- **the Spindle app**, on your Mac: it does the indexing and the search.
  Homebrew installs it.
- **the Spindle extension**, in Chrome: it syncs your web sources (YouTube,
  Reddit, Goodreads, …) through your signed-in Chrome and hands them to
  the Spindle app. It's optional: without it, the Spindle app still
  searches what's on your Mac.

This is a beta: things will break, and your reports are what it's for.

## Install

You need a Mac with Apple silicon and macOS 14 (Sonoma) or later, and
[Homebrew](https://brew.sh). More about Spindle: https://spindle.fyi.

1. Add the tap and install the Spindle app:

   ```sh
   brew tap spindle-fyi/spindle
   brew install spindle-fyi/spindle/spindle
   ```

   Install it by its full name the first time: that's how Homebrew learns
   you trust this tap, and a plain `brew install spindle` is refused until
   then. Later, `brew upgrade spindle` is enough.

2. Check that `which spindle` prints Homebrew's
   (`/opt/homebrew/bin/spindle`). If it prints another, an older Spindle
   comes first on your PATH: remove it (if it's under `~/.local/bin`, from
   `uv tool`: `uv tool uninstall spindle`) and open a new terminal window.
   (`spindle install` and `spindle restart` warn about this too.)

3. Set it up, once:

   ```sh
   spindle install
   ```

   This starts the Spindle app now and at each login, readies the Spindle
   extension's files for Chrome, and downloads the search models (about
   150 MB, once). macOS may say a background item was added: that's
   Spindle starting at login. You can turn that off on the ⋯ menu.

4. Open it and choose what to search:

   ```sh
   spindle ui
   ```

   Or use its own window, with a menu-bar item (Control-Option-Space opens
   search from anywhere):

   ```sh
   cp -R "$(brew --prefix spindle)/libexec/Spindle Search.app" ~/Applications/
   open ~/Applications/"Spindle Search.app"
   ```

## First run: macOS permissions

Beta builds aren't signed with an Apple Developer ID yet. Two things
follow from that.

**If macOS won't open Spindle Search** ("can't be opened because Apple
cannot check it for malicious software"): open System Settings → Privacy
& Security, scroll to Security, and press **Open Anyway** beside Spindle
Search. You do this once per install. (On macOS 14, Control-click →
Open on Spindle Search works too; from macOS 15 it no longer skips this
check.)

**Full Disk Access.** Safari, Notes, Messages, Mail and Podcasts keep
their data where only apps with Full Disk Access can read it. To search
them:

1. In the Spindle app, open Sources; the button there opens the right
   setting (System Settings → Privacy & Security → Full Disk Access).
2. Turn on **Spindle** in that list. If it isn't listed, press + and
   choose `Spindle.app` from `$(brew --prefix spindle)/libexec` (in the
   file picker, Cmd+Shift+G and paste the folder's path, which
   `echo "$(brew --prefix spindle)/libexec"` prints).
3. Run `spindle restart`, then turn those sources on in Sources.

Until builds are signed, **each update loses this permission**, without
macOS saying so: after every `brew upgrade spindle`, turn Spindle off and
on again in Full Disk Access. Signed builds will keep it.

## Connecting the Spindle extension (Chrome)

`spindle install` put the Spindle extension's files in
`~/Library/Application Support/Spindle/extension`, and copied that path to
your clipboard.

1. In Chrome, open `chrome://extensions`.
2. Turn on **Developer mode** (top right).
3. Press **Load unpacked** and choose
   `~/Library/Application Support/Spindle/extension` (in the folder
   picker, Cmd+Shift+G, then paste).
4. Pin the Spindle extension and open its popup: it says whether it can
   reach the Spindle app. Then, in the Spindle app's Sources, turn on the
   web sources you want; the Spindle extension asks Chrome for each site's
   permission once.

## Updating

The Spindle app checks the tap once a day; when a new version is ready,
its ⋯ menu says so (a dot on ⋯ shows there's news). To update:

```sh
brew update && brew upgrade spindle
spindle restart
```

`spindle restart` also puts the Spindle extension's new files in place
(it says so when there are any). Then:

- press the reload arrow on the Spindle extension's card in
  `chrome://extensions` (Chrome keeps running the old files until you
  do);
- if you use Full Disk Access, turn Spindle off and on again there (see
  above), until builds are signed;
- if Spindle Search is in `~/Applications`, copy the new one over it
  (the `cp -R` line above) and open it again.

## Uninstalling

```sh
spindle uninstall          # stops the Spindle app; keeps what it indexed
spindle uninstall --data   # also deletes what it indexed, and its settings
brew uninstall spindle
brew untap spindle-fyi/spindle
```

Then remove the Spindle extension in `chrome://extensions`, and Spindle
Search from `~/Applications` if you copied it there.

## Reporting problems

Open an issue on the
[`homebrew-spindle`](https://github.com/spindle-fyi/homebrew-spindle)
repository, or message the person who invited you. Please include:

- what you did, what you expected, what happened;
- `brew info spindle` (the first lines say which version you have) and
  `sw_vers`;
- the end of the Spindle app's log:
  `tail -n 200 ~/Library/Application\ Support/Spindle/logs/serve.log`
  (check it for anything private before you send it).

## What's here

- `Formula/spindle.rb`: the formula. It downloads the release (a
  compiled build, about 134 MB) from `downloads.spindle.fyi` and checks
  its SHA-256.
- This README.
