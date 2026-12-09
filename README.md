# foxremind

A nudge, not a daemon.

One Python file and a systemd timer. You say when, it writes a line to an
inbox and taps the desktop. Nothing is left running between checks. It will
not watch a website, start a session, or keep asking.

```
foxremind in 2 hours check the backups
foxremind at 21:30 stretch
foxremind tomorrow 09:00 read the log
foxremind 2026-12-10 09:00 water the mint
foxremind list
foxremind cancel 3f1a9c
```

Times are local. A bare `21:30` means the next time the clock says that.
`check` is what the timer calls: it delivers anything due, once, and forgets it.

## install

Needs Python 3.8 or newer, and `notify-send` if you want the toast. The inbox
is the record either way. A missed toast is still a line.

```sh
install -m 755 foxremind ~/.local/bin/foxremind
mkdir -p ~/.config/systemd/user
cp systemd/foxremind.service systemd/foxremind.timer ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now foxremind.timer
```

Nudges only survive a logout if linger is on: `loginctl enable-linger`.

## where things land

| | |
|---|---|
| `$FOXREMIND_HOME` | pending reminders. default `~/.local/share/foxremind` |
| `$FOXREMIND_INBOX` | delivered lines, append-only, trimmed to 200. default `$FOXREMIND_HOME/inbox.md` |
| `FOXREMIND_NOTIFY=0` | skip the desktop toast |

The inbox line looks like `- **Wed 10 Dec 09:00** read the log (#3f1a9c)`.

## what it will not do

It fires once. It does not retry, escalate, or turn into a watcher because
you were away from the keyboard. If you were away, the line is in the inbox
when you get back.
