# herdr-park

Park a [herdr](https://herdr.dev) pane to free its memory, and bring it back later on a timer or by hand.

Parking saves what herdr's own restart recovery restores, then closes the pane:

- the pane's folder
- its screen contents (shell panes)
- its agent session (Claude panes resume with `claude --resume`, keeping flags like `--setting-sources`)
- its place in the tab: the neighbor it was split from, the direction and the ratio

On wake the pane splits back next to its old neighbor. If the neighbor is gone it joins the old tab, and if the tab is gone the tab is recreated with its old name. A wake prompt is sent to a resumed agent, so a parked session can come back and ask you something.

## Use

```sh
herdr-park park                                   # park this pane, wake by hand
herdr-park park --pane wH:p7W --at 'thu 9am' --prompt 'Ask me whether the package arrived'
herdr-park park --at +2h --when-idle              # from inside an agent: close once its turn ends
herdr-park ls
herdr-park wake <name or number>                  # no argument: the only parked pane, or pick one
herdr-park rm <name or number>
herdr-park wake-due                               # run this every few minutes from a timer
```

Completions: zsh gets `_herdr-park` from `share/zsh/site-functions`; nushell loads `use <pkg>/share/herdr-park/herdr-park-completions.nu *`. Both complete parked names for `wake` and `rm`.

Wake times take `+30m`, `+2h`, `+3d`, ISO times, or anything `date -d` understands.

Plugin actions: `xav-ie.herdr-park.park` opens a small form for the focused pane, `xav-ie.herdr-park.list` opens a picker to wake or forget parked panes. herdr plugins have no scheduler, so a timer has to call `herdr-park wake-due` (a systemd user timer or launchd agent every 5 minutes).

State lives in `$XDG_STATE_HOME/herdr-park` (one JSON record per parked pane, plus the saved screen for shells).

## Limits

- Shell panes come back as fresh shells: running commands, environment changes and background jobs are gone, as after a herdr restart.
- Only Claude sessions are resumed. Other agents come back as a shell in the same folder.
- herdr has to be running when a pane is due; if it is not, the record stays and is retried on the next tick.
