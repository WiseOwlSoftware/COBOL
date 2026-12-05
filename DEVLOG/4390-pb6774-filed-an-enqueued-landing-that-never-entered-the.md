## Entry 4390 — 2026-12-04 22:45 PST — PB6774 filed: an ENQUEUED landing that never entered the merge queue

`enqueue.py land` printed ENQUEUED for #2402 after `gh pr merge --auto`, but the pull request never entered the merge
queue: it sat 3.5 h with auto-merge armed and `mergeQueueEntry` null until a rerun queued it. Filed as kb/Work PB6774
(tooling, silent) with the fix: read the queue entry back, fall back to `enqueuePullRequest`, and exit non-zero otherwise.

