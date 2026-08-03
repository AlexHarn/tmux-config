Tmux Configuration
=====================
Tmux configuration, that supercharges your [tmux](https://tmux.github.io/) and builds cozy and cool terminal environment. Forked from [samoshkin/tmux-config](https://github.com/samoshkin/tmux-config) with additions for 3-level nesting and ultrawide monitor support.

![intro](https://user-images.githubusercontent.com/768858/33152741-ec5f1270-cfe6-11e7-9570-6d17330a83aa.gif)

Table of contents
-----------------

1. [Features](#features)
1. [Installation](#installation)
1. [General settings](#general-settings)
1. [Key bindings](#key-bindings)
1. [Status line](#status-line)
1. [Claude Code usage widget](#claude-code-usage-widget)
1. [Nested tmux sessions](#nested-tmux-sessions)
1. [Session save/restore](#session-saverestore)
1. [Ultrawide layout system](#ultrawide-layout-system)
1. [Agent team layout](#agent-team-layout)
1. [Copy mode](#copy-mode)
1. [Clipboard integration](#clipboard-integration)
1. [Themes and customization](#themes-and-customization)

Features
---------

- 3-level tmux nesting: laptop (L1) → dev node (L2) → compute node (L3)
- independent toggle keys: `C-f` for L1 ↔ inner, `C-g` for L2 ↔ L3
- ultrawide monitor layout system with auto-tripling new windows
- agent team layout for Claude Code (or similar multi-agent tools) with auto-focus resizing
- Claude Code quota widget in the status line (session, weekly, and today's burn with pacing colors)
- local vs remote vs compute node specific session configuration
- scroll and copy mode improvements
- integration with system clipboard (works for local, remote, and nested session scenarios)
- supercharged status line with level indicator and ultrawide mode indicator
- renew tmux and shell environment (SSH_AUTH_SOCK, DISPLAY, SSH_TTY) when reattaching back to old session
- newly created windows and panes retain current working directory
- monitor windows for activity/silence
- highlight focused pane
- merge current session with existing one (move all windows)
- configurable visual theme/colors, with some elements borrowed from [Powerline](https://github.com/powerline/powerline)
- manual session save/restore via [tmux-resurrect](https://github.com/tmux-plugins/tmux-resurrect) (`<prefix> F5` / `<prefix> F6`)
- integration with 3rd party plugins: [tmux-sidebar](https://github.com/tmux-plugins/tmux-sidebar), [tmux-copycat](https://github.com/tmux-plugins/tmux-copycat), [tmux-open](https://github.com/tmux-plugins/tmux-open), [tmux-plugin-sysstat](https://github.com/samoshkin/tmux-plugin-sysstat), [tmux-resurrect](https://github.com/tmux-plugins/tmux-resurrect)

**Status line widgets**:

- level indicator (L1/L2/L3) and ultrawide mode indicator (UW)
- Claude Code usage: 5-hour session, 7-day weekly, and today's weekly burn (see [Claude Code usage widget](#claude-code-usage-widget))
- CPU, memory usage, system load average metrics
- username and hostname, current date time
- battery information in status line
- color-coded SLURM remaining time on compute nodes (L3): green above 3.5 days, yellow from 1 to 3.5 days, red below 1 day
- visual indicator when you press `prefix`
- visual indicator when you're in `Copy` mode
- visual indicator when pane is zoomed
- visual indicator when key bindings are off (`OFF`)
- online/offline visual indicator
- toggle visibility of status bar


Installation
-------------
Prerequisites:
- tmux >= "3.4"

To install:
```
$ git clone https://github.com/AlexHarn/tmux-config.git
$ ./tmux-config/install.sh
```

`install.sh` script does following:
- copies files to `~/.tmux` directory
- symlink tmux config file at `~/.tmux.conf`, existing `~/.tmux.conf` will be backed up
- [Tmux Plugin Manager](https://github.com/tmux-plugins/tpm) will be installed at default location `~/.tmux/plugins/tpm`, unless already present
- required tmux plugins will be installed

Finally, you can jump into a new tmux session:

```
$ tmux new
```


General settings
----------------
Windows and pane indexing starts from `1`. Scrollback history limit is set to `20000`. Automatic window renaming is turned off. Aggressive resizing is on. Message line display timeout is `1.5s`. Mouse support is `on`.

256 color palette support is turned on, make sure that your parent terminal is configured properly. See [here](https://unix.stackexchange.com/questions/1045/getting-256-colors-to-work-in-tmux) and [there](https://github.com/tmux/tmux/wiki/FAQ)

```
# parent terminal
$ echo $TERM
xterm-256color

# jump into a tmux session
$ tmux new
$ echo $TERM
screen-256color
```

Key bindings
-----------
So `~/.tmux.conf` overrides default key bindings for many actions, to make them more reasonable, easy to recall and comfortable to type.

| tmux key | Description |
|----------|-------------|
| `C-f` | Toggle L1 on/off (pass keys to inner sessions). See [Nested sessions](#nested-tmux-sessions). |
| `C-g` | Toggle L2 on/off (switch between L2 and L3). Only active on L2. |
| `C-t` | New window (auto-triples in ultrawide mode) |
| `C-h/j/k/l` | Vim-style pane selection |
| `C-n` / `C-p` | Next/previous window |
| `<prefix> C-e` | Open ~/.tmux.conf file in your $EDITOR |
| `<prefix> C-r` | Reload tmux configuration from ~/.tmux.conf file |
| `<prefix> r` | Rename current window |
| `<prefix> R` | Rename current session |
| `<prefix> _` | Split new pane horizontally |
| `<prefix> \|` | Split new pane vertically |
| `<prefix> [` / `]` | Select previous/next pane |
| `<prefix> H/J/K/L` | Resize pane (5 cells) |
| `<prefix> Tab` | Switch to most recently used window |
| `<prefix> \\` | Swap current pane with first pane |
| `<prefix> C-o` | Swap current active pane with next one |
| `<prefix> +` | Toggle zoom for current pane |
| `<prefix> x` | Kill current window |
| `<prefix> C-x` | Kill other windows (with confirmation) |
| `<prefix> Q` | Kill current session (with confirmation) |
| `<prefix> 3` | Triple column layout (see [Ultrawide](#ultrawide-layout-system)) |
| `<prefix> u` | Toggle ultrawide mode on/off |
| `<prefix> t` | Rearrange into agent team layout (see [Agent team layout](#agent-team-layout)) |
| `<prefix> y` | Restore standard triple layout, kill agent panes; also converts a lone full-screen pane into a triple layout |
| `<prefix> =` | Rebalance all panes (tiled fallback) |
| `<prefix> C-u` | Merge current session with another |
| `<prefix> d` | Detach from session |
| `<prefix> D` | Detach other clients from session |
| `<prefix> C-s` | Toggle status bar visibility |
| `<prefix> F5` | Save tmux session (resurrect) |
| `<prefix> F6` | Restore tmux session (resurrect) |
| `<prefix> m` | Monitor current window for activity |
| `<prefix> M` | Monitor current window for silence |


Status line
-----------

The status line is kept dense and informative.

**Left part**: Level indicator (L1/L2/L3).

**Right part** (left to right):
- prefix highlight indicator `[^B]`
- keys off indicator `OFF` (when nesting toggle is active)
- zoom indicator `[Z]`
- ultrawide mode indicator `UW`
- Claude Code usage `Claude: S 12% W 47% Δ 9%` (see [Claude Code usage widget](#claude-code-usage-widget))
- CPU, memory usage, system load average (via [tmux-plugin-sysstat](https://github.com/samoshkin/tmux-plugin-sysstat))
- username and hostname
- date and time, battery (L1 only)
- online/offline indicator

On L3 (compute node), a color-coded remaining SLURM job time widget replaces date/time and battery. The color indicates urgency: green above 3.5 days, yellow from 1 to 3.5 days, red below 1 day.

Window tabs use Powerline arrow glyphs, so you need to install a Powerline-enabled font. See [Powerline docs](https://powerline.readthedocs.io/en/latest/installation.html#fonts-installation) for instructions and here is the [collection of patched fonts for powerline users](https://github.com/powerline/fonts).

You might want to hide status bar using `<prefix> C-s` keybinding.


Claude Code usage widget
------------------------

`tmux/claude_usage.sh` shows live [Claude Code](https://claude.com/claude-code) quota consumption in the status line, so you can see how much runway is left without breaking flow to run `/usage`:

```
Claude: S 12% W 47% Δ 9%
```

| Field | Meaning |
|-------|---------|
| `S` | 5-hour session window utilization |
| `W` | 7-day (weekly) window utilization |
| `Δ` | share of the weekly quota burned *today*, where the day starts at 05:00 local time |

`S` and `W` are colored by absolute level: green below 50%, yellow from 50 to 79%, red at 80% and above.

### Pacing (the Δ field)

`Δ` tracks how fast the weekly quota is going. Its color compares today's *projected* full-day burn, a linear extrapolation of the burn so far over a working day running from 05:00 to midnight, against the sustainable daily share: the weekly percentage remaining at the start of the day, spread evenly over the days left until the weekly reset.

- **green**: projected burn sits at or under the sustainable share
- **yellow**: up to 15% over
- **red**: beyond that, meaning the week runs dry early at this pace

Because it is a projection, `Δ` reads pessimistically early in the day and settles as hours accumulate (elapsed time is clamped to a 2 hour minimum, so a single burst right after the 05:00 cutoff stays within a reasonable projection).

Burn is computed from a rolling sample history in `~/.cache/tmux-claude-usage/`. A weekly reset shows up as a sharp drop in utilization and restarts the accumulator; a changed `resets_at` restarts it as well, so switching between accounts begins a fresh window with its own quota.

### How it refreshes

The script queries the same OAuth endpoint as Claude Code's `/usage` command, reusing the credentials at `~/.claude/.credentials.json`. It runs as a background daemon (started from `tmux.conf` and re-ensured on `client-attached`, kept a singleton via `flock`) that refreshes every 60 seconds and writes the result into the `@claude_usage` user option, then forces attached clients to redraw.

The user option is what the status line reads. tmux caches `#()` command output and re-runs it only on its own `status-interval` timer, which stalls while L1 is disabled or keys are passed through to a nested session. A user option is re-expanded on every redraw, so the widget keeps updating even when buried under a nested session.

A dim trailing `~` means the value is stale (older than 30 minutes). In practice the OAuth token expired while Claude Code was idle. Token refresh is left to Claude Code: the refresh token is single-use, and rotating it from here races Claude Code and risks logging you out. The marker clears on its own once Claude Code refreshes the token and a query succeeds.

### Requirements

- Claude Code installed and logged in (`~/.claude/.credentials.json` present); the widget shows `Claude: --` until then
- `python3`, `curl`, and `flock` on `PATH`

The refresh interval stays at 60 seconds or above, since the endpoint rate-limits aggressive callers.


Nested tmux sessions
--------------------

This config supports **3-level nesting** for workflows like:

```
laptop (L1)  →  dev node (L2)  →  compute node (L3)
   SSH              SSH
```

### How it works

Two independent toggle keys control which level is active:

- **`C-f`**: Toggle L1 on/off. When L1 is off, keys pass through to L2 (and L3 if L2 is also off).
- **`C-g`**: Toggle L2 on/off. When L2 is off, keys pass through to L3. Only active on L2 (bound in `tmux.remote.conf`).

### Navigation

| From | To L1 | To L2 | To L3 |
|------|-------|-------|-------|
| L1 | n/a | `C-f` | `C-f`, `C-g` |
| L2 | `C-f` | n/a | `C-g` |
| L3 | `C-g`, `C-f` | `C-g` | n/a |

### Visual differentiation

Each level has distinct visual cues so you always know where you are:

| Level | Status position | Accent color | Level indicator |
|-------|----------------|--------------|-----------------|
| L1 (laptop) | top | orange | L1 |
| L2 (dev node) | bottom | orange | L2 |
| L3 (compute) | bottom | blue | L3 |

When a level is in "off" mode, its status bar turns grey and shows an `OFF` indicator.

### Level detection

Levels are detected automatically:

- **L1** (default): No `$SSH_CLIENT` variable set.
- **L2**: Detected via `$SSH_CLIENT` environment variable. Sources `tmux.remote.conf`.
- **L3**: Detected via `TMUX_NEST_LEVEL` environment variable. Use an alias like `alias ctmux='TMUX_NEST_LEVEL=3 tmux'` to start L3 sessions. Sources `tmux.compute.conf`.

### Configuration files

| File | Purpose |
|------|---------|
| `tmux.conf` | Base config (L1). C-f toggle, all shared settings. |
| `tmux.remote.conf` | L2 overrides. Status bar at bottom, C-g toggle. |
| `tmux.compute.conf` | L3 overrides. Blue accent, SLURM widget, unbinds all nesting keys. |
| `slurm_info.sh` | Helper script displaying color-coded remaining SLURM job time in L3 status bar. |


Session save/restore
--------------------

[tmux-resurrect](https://github.com/tmux-plugins/tmux-resurrect) provides manual session save and restore. Press `<prefix> F5` to snapshot the current session (windows, panes, working directories, and simple programs like `htop` and `watch`), and `<prefix> F6` to restore from the most recent snapshot. Saving and restoring happen only when you trigger them.

**What restores**: windows, panes, working directories, `htop`, `watch` (with original arguments), pane contents.

**What needs manual restart**: SSH connections, running scripts (Python, Snakemake), conda activations.


Ultrawide layout system
------------------------

For large/ultrawide monitors where a single full-width pane is uncomfortably wide.

### Triple column layout

Press `<prefix> 3` or open a new window (`C-t`) in ultrawide mode to get a three-column layout:

```
┌──────────┬────────────────┬──────────┐
│          │                │          │
│   side   │     center     │   side   │
│   pane   │   (120 cols)   │   pane   │
│          │                │          │
└──────────┴────────────────┴──────────┘
```

- The **center pane** has a fixed width (default: 120 columns, configurable via `@center_width`).
- **Side panes** share the remaining width equally and start with a blank (black) screen until activated by pressing any key, which is friendly for OLED displays.
- The center pane is automatically focused.

### Ultrawide mode toggle

`<prefix> u` toggles ultrawide mode on/off. When the `UW` indicator is visible in the status bar, ultrawide mode is active:

- **On** (default): New windows auto-triple. `<prefix> 3` creates a triple layout.
- **Off** (laptop mode): New windows open full-width. `<prefix> 3` does a standard 50/50 horizontal split.

### Retrofitting a full-screen pane

`<prefix> 3` expects a fresh window. For a window you have already been working in that ended up as a single full-screen pane, press `<prefix> y`: it adopts the current pane as the center, keeping its shell and scrollback, and builds the two side panes around it. The result matches what `<prefix> 3` would have produced.

This is the same key that restores the layout after an agent team session, so `<prefix> y` is the general "put this window back into triple layout" key. It applies whenever exactly one pane is present and nothing is tagged yet. With several untagged panes it leaves the window alone and says so, which keeps it from destroying panes it knows nothing about.

### Smart fallback

If the terminal is narrower than the configured center width, triple layout gracefully falls back to equal splits or stays single-pane.


Agent team layout
------------------

For multi-agent workflows (e.g., Claude Code agentic teams) where multiple agent panes need to coexist with your main working pane on an ultrawide monitor.

### The problem

Tools like Claude Code spawn agent teammates as vertical splits to the right of the lead pane. On ultrawide monitors this wastes space and makes agent output unreadable. You also lose your side panes (spacers) in the process.

### Team layout

Press `<prefix> t` after all agents have spawned to rearrange into a 3-column layout:

```
┌─────────┬──────┬──────┬─────────┐
│         │ term │ term │         │
│ agent 1 ├──────┴──────┤ agent 3 │
│         │             │         │
├─────────┤    lead     ├─────────┤
│         │  (120 cols) │         │
│ agent 2 │             │ agent 4 │
└─────────┴─────────────┴─────────┘
```

- **Lead** (center pane) gets 75% of the center column height.
- **Term** panes (your original side terminals) are tucked above the lead, taking 25%.
- **Agents** are distributed evenly across left and right columns.
- Accent colors are restored (Claude Code overrides them).

### Solo layout (lead plus one agent)

`<prefix> t` counts the agents and picks the layout for you. With exactly one agent, a single tall side column would waste most of its height, so the agent moves into the center column and shares it with the lead:

```
┌─────────┬─────────────┬─────────┐
│         │    agent    │         │
│  term   ├─────────────┤  term   │
│         │             │         │
│         │    lead     │         │
│         │  (120 cols) │         │
│         │             │         │
└─────────┴─────────────┴─────────┘
```

- The **agent** sits above the lead, taking 50% of the center column height by default (`@team_solo_split`).
- The **term** panes stay in the side columns at full height, matching the standard triple layout.

Everything else works the same: `<prefix> y` restores, and the layout switches back to side columns on its own once a second agent appears and you press `<prefix> t` again.

### Auto-focus

When navigating between panes with `C-h/j/k/l`:

- **Agent pane focused**: expands vertically to 60% of its column, siblings shrink.
- **Term pane focused**: expands horizontally (other term pane shrinks to ~4 cols), row grows to 50%.
- **Lead focused**: all panes reset to default sizes (agents equalize, term row shrinks to 25%).

In the solo layout the term panes are ordinary side columns, so focus only trades height inside the center column: the agent grows to 60% when focused and returns to `@team_solo_split` when the lead is focused. Focusing a term pane leaves the sizes alone.

This is triggered from `select_pane.sh`, which avoids conflicts with Claude Code's own pane management.

### Restoring

Press `<prefix> y` to kill all agent panes, move spacers back to their original side positions, and restore the standard triple layout with correct accent colors.

On a window with a single untagged pane, `<prefix> y` adopts that pane as the center and builds fresh side panes around it. See [Retrofitting a full-screen pane](#retrofitting-a-full-screen-pane).

### Configuration

| Option | Default | Description |
|--------|---------|-------------|
| `@team_spacer_split` | `h` | Spacer arrangement: `h` = side by side, `v` = stacked |
| `@team_solo_split` | `50` | Percentage of the center column given to the agent in the solo layout |
| `@center_width` | `120` | Center column width (shared with triple layout) |

### Important notes

- **Manual invocation**: `after-split-window` and `pane-focus-in` hooks conflict with Claude Code's tmux management, so the team layout is rearranged by hand.
- The workflow is: let agents spawn → wait for them to settle → `<prefix> t` to rearrange → work → `<prefix> y` to restore.


Copy mode
----------------------
There are some tweaks to copy mode and scrolling behavior, you should be aware of.

There is a root keybinding to enter Copy mode: `C-u`. Once in copy mode, you have several scroll controls:

- scroll by line: `M-Up`, `M-down`
- scroll by half screen: `M-PageUp`, `M-PageDown`
- scroll by whole screen: `PageUp`, `PageDown`
- scroll by mouse wheel, scroll step is changed from `5` lines to `2`

`Space` starts selection, `Enter` copies selection and exits copy mode. List all items in copy buffer using `prefix C-p`, and paste most recent item from buffer using `prefix p`.

`y` just copies selected text and is equivalent to `Enter`,  `Y` copies whole line, and `D` copies by the end of line.

Also, note, that when text is copied any trailing new lines are stripped. So, when you paste buffer in a command prompt, it will not be immediately executed.

You can also select text using mouse. Default behavior is to copy text and immediately cancel copy mode on `MouseDragEnd` event. This is annoying, because sometimes I select text just to highlight it, but tmux drops me out of copy mode and reset scroll by the end. I've changed this behavior, so `MouseDragEnd` does not execute `copy-selection-and-cancel` action. Text is copied, but copy mode is not cancelled and selection is not cleared. You can then reset selection by mouse click.

![copy and scroll](https://user-images.githubusercontent.com/768858/33231146-e390afc8-d1f8-11e7-80ad-6977fc3a5df7.gif)

Clipboard integration
----------------------

When you copy text inside tmux, it's stored in private tmux buffer, and not shared with system clipboard. Same is true when you SSH onto remote machine, and attach to tmux session there. Copied text will be stored in remote's session buffer, and not shared/transported to your local system clipboard. And sure, if you start local tmux session, then jump into nested remote session, copied text will not land in your system clipboard either.

This is one of the major limitations of tmux, that you might just decide to give up using it. Let's explore possible solutions:

- share text with OSX clipboard using **"pbcopy"**
- share text with OSX clipboard using [reattach-to-user-namespace](https://github.com/ChrisJohnsen/tmux-MacOSX-pasteboard) wrapper to access "pbcopy" from tmux environment (seems on OSX 10.11.5 ElCapitan this is not needed, since I can still access pbcopy without this wrapper).
- share text with X selection using **"xclip"** or **"xsel"** (store text in primary and clipboard selections). Works on Linux when DISPLAY variable is set.

All solutions above are suitable for sharing tmux buffer with system clipboard for local machine scenario. They still do not address remote session scenarios. What we need is some way to transport buffer from remote machine to the clipboard on the local machine, bypassing remote system clipboard.

There are 2 workarounds to address remote scenarios.

Use **[ANSI OSC 52](https://en.wikipedia.org/wiki/ANSI_escape_code#Escape_sequences)** escape [sequence](https://blog.vucica.net/2017/07/what-are-osc-terminal-control-sequences-escape-codes.html) to talk to controlling/parent terminal and pass buffer on local machine. Terminal should properly understand and handle OSC 52. Currently, only iTerm2 and XTerm support it. OSX Terminal, Gnome Terminal, Terminator do not.

Second workaround is really involved and consists of [local network listener and SSH remote tunneling](https://apple.stackexchange.com/a/258168):

- SSH onto target machine with remote tunneling on
    ```
    ssh -R 2222:localhost:3333  user@192.168.33.100
    ```
- When text is copied inside tmux (by mouse, by keyboard by whatever configured shortcut), pipe text to network socket on remote machine
    ```
    echo "buffer" | nc localhost 2222
    ```
- Buffer will be sent thru SSH remote tunnel from port `2222` on remote machine to port `3333` on local machine.
- Setup a service on local machine (systemd service unit with socket activation), which listens on network socket on port `3333`, and pipes any input to `pbcopy` command (or `xsel`, `xclip`).

This tmux-config does its best to integrate with system clipboard, trying all solutions above in order, and falling back to OSC 52 ANSI escape sequences in case of failure.

On OSX you might need to install `reattach-to-user-namespace` wrapper: `brew install reattach-to-user-namespace`, and make sure OSC 52 sequence handling is turned on in iTerm. (Preferences -> General -> Applications in Terminal may access clipboard).

On Linux, make sure `xclip` or `xsel` is installed. For remote scenarios, you would still need to setup network listener and use SSH remote tunneling, unless your terminal emulator supports OSC 52 sequences.


Themes and customization
------------------------

All colors related to theme are declared as variables. You can change them in `~/.tmux.conf`.

```
# This is a theme CONTRACT, you are required to define variables below
# Change values, but not remove/rename variables itself
color_dark="$color_black"
color_light="$color_white"
color_session_text="$color_blue"
color_status_text="colour245"
color_main="$color_orange"
color_secondary="$color_purple"
color_level_ok="$color_green"
color_level_warn="$color_yellow"
color_level_stress="$color_red"
color_window_off_indicator="colour088"
color_window_off_status_bg="colour238"
color_window_off_status_current_bg="colour254"
```

Note, that variables are not extracted to dedicated file, as it should be, because for some reasons, tmux does not see variable values after sourcing `theme.conf` file. Don't know why.
