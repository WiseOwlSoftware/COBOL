## Entry 4563 — 2026-12-09 02:09 PST — PB6955: a train that replays a chain link no longer holds the link's own overflow

Wave 20262406 planned nothing. 21 notes, most of them the overflow of the CLEAN chain link
`worktree-wf_4bbfdd19-d75-1`, waited on `train-20261208T121621Z`. That train merged the link, so it holds
every one of the link's commits under merge commits of its own. The partition's `lands_through` followed
only ancestry carriers. The train is no ancestor of the link, so the partition read it as running work,
and the link and its overflow each waited for the other. `lands_through` now also follows `branch_replays`,
and each in-flight owner fully replayed by another is read as that owner. A new planner case is RED
before the fix and GREEN after. A dry run shows the next hold behind it: account 1's SPLIT branch
`worktree-wf_05bb8d55-c0a-2` holds the same member, which is correct. The wave stays empty until that
account finishes the branch.

