# Waiting with the script

Use this when the host has no pull-request watch, or the watch refuses. Run:

```
python3 "<skill-path>/scripts/watch_pr.py" [--pr URL_OR_NUMBER] --interval <minutes> [--since <checked_at>]
```

Use the user's interval, otherwise 2 minutes. Pass the `checked_at` of the previous check or watch, so feedback and check results you have already handled do not count again. A comment edited since then counts as new activity, so reread edited comments rather than only new ones. The watcher ignores comments from the authenticated account, which includes your own replies and reviews; if the user says they commented, run a round anyway.

Run the watcher as a background command if your host wakes you when it exits. Otherwise run it in the foreground with a shell timeout longer than `--timeout` (30 minutes by default), and lower `--timeout` if the shell limit requires it. Act on the `reason` in the JSON it returns. The sections named are in `SKILL.md`:

| `reason`          | What happened                                       | Do                                                   |
| ----------------- | --------------------------------------------------- | ---------------------------------------------------- |
| `new-activity`    | Someone commented, reviewed, or replied in a thread | Run a round                                          |
| `check-failed`    | A check on the head failed                          | Run a round without waiting for the other checks     |
| `checks-finished` | Every check on the head has finished                | Check the state as under **Start** and act on it     |
| `conflict`        | The PR conflicts with its base branch               | Ask under **Conflict**                               |
| `timeout`         | Nothing happened                                    | Wait again, until the limit under **No convergence** |
| `closed`          | The PR was merged or closed                         | Finish under **Finish**                              |
