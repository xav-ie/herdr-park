# herdr-park

Park a [herdr](https://herdr.dev) tab (or a single pane) to free its memory, and bring it back later on a timer or by hand.

Parking saves what herdr's own restart recovery restores for every pane in the tab, plus the tab's split layout, then closes the tab:

- the pane's folder
- its screen contents (shell panes)
- its agent session (Claude panes resume with `claude --resume`, keeping flags like `--setting-sources`)
- the tab's splits: directions, ratios and nesting

On wake the tab is rebuilt with its old name and layout. A wake prompt goes to the focused agent pane, so a parked session can come back and ask you something. With `--single`, only one pane is parked; it wakes split next to its old neighbor, or in its old tab, or in a recreated tab.

## Use

```sh
herdr-park park                                   # park this tab, wake by hand
herdr-park park --single                          # park only this pane
herdr-park park --tab wH:t1X --at 'thu 9am' --prompt 'Ask me whether the package arrived'
herdr-park park --at +2h --when-idle              # from inside an agent: close once its turn ends
herdr-park ls                                     # soonest wake first, tabs woken by hand last
herdr-park wake <name or number>                  # no argument: the only parked pane, or pick one
herdr-park rm <name or number>
herdr-park wake-due                               # run this every few minutes from a timer
```

## Export and import

```sh
herdr-park export review-api --portable > review-api.json   # screens inline, paths relative to $HOME
herdr-park import --wake < review-api.json                  # park it here and wake it now
herdr-park park --json                                      # {"name", "panes", "closing": "done"|"later"}
```

`export` and `import` move a parked record between hosts or into a backup; [herdr-send](https://github.com/xav-ie/herdr-send) builds on them. The JSON is versioned: `{"format": 1, "record": {...}}`, and `import` refuses a format it doesn't know, so two hosts running different herdr-park versions fail loudly instead of waking something half right.

The fields other tools may read or rewrite between export and import, stable within a format version:

- `record.name`, `record.wake_at`, `record.prompt`, `record.tab`, `record.workspace`
- `record.panes[].cwd`: the folder a pane wakes in (`~/...` after `--portable`; `import` expands it, and falls back to the nearest existing parent)
- `record.panes[].agent`, `record.panes[].agent_session`: `claude` and its session id when the pane resumes an agent

Everything else is herdr-park's own and may change with the format.

Completions: zsh gets `_herdr-park` from `share/zsh/site-functions`; nushell loads `use <pkg>/share/herdr-park/herdr-park-completions.nu *`. Both complete parked names for `wake` and `rm`.

Wake times take `+30m`, `+2h`, `+3d`, ISO times, or anything `date -d` understands.

Plugin actions: `xav-ie.herdr-park.park` opens a small form to park the focused tab, `xav-ie.herdr-park.list` opens a picker to wake or forget parked panes. In the picker, `/` searches names, tabs, folders, agents and prompts (every word has to match), and ←/→ cycle the order: wake time, newest parked, oldest parked, name. herdr plugins have no scheduler, so a timer has to call `herdr-park wake-due` (a systemd user timer or launchd agent every 5 minutes).

State lives in `$XDG_STATE_HOME/herdr-park` (one JSON record per parked pane, plus the saved screen for shells).

## Limits

- Shell panes come back as fresh shells: running commands, environment changes and background jobs are gone, as after a herdr restart.
- Only Claude sessions are resumed. Other agents come back as a shell in the same folder.
- herdr has to be running when a pane is due; if it is not, the record stays and is retried on the next tick.
