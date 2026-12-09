# PB6680: the cause — one message id in two inboxes, and `find()` takes the operator's copy

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

**Cause (verified 2026-12-02 04:43, account 1).** `plan_wave.py` `release()` (scripts/orchestrator/plan_wave.py, the
`for lane in mailbox.PARTIES` loop) sends ONE RELEASED info to EACH lane. Both copies are written in the same second,
so they carry the same id. `mailbox.find(cdir, mid)` walks `PARTIES = ("operator", "mythos")` and returns the first
hit, which is the to-operator copy. So the mythos session's `mailbox.py done <id>` moved account 2's copy to done/ and
left its own copy in to-mythos. The unlink did not fail: it removed a different file.

**Evidence.** For id 20261202-044305-loop-info-released-w20262269a-w20262269b, `done` wrote
`done/<id>.json` with `result.at 04:43:23`. The to-mythos copy stayed with its send time, 04:43:05.27. to-operator then
held no RELEASED message, and a direct `os.unlink` of the to-mythos copy succeeded at once. The same thing happened to
6 ids on 2026-12-01/02 (w20262259a, w20262260a, w20262262a, w20262263a, w20262264a, w20262269a/b). Account 2 never saw
its copies of them, and the operator was told by mailbox (20261202-044408). The earlier hypothesis in the note, a race
with a starting watcher, is wrong: the 5-minute watch after a solo `done` saw nothing only because by then the
operator's copy was already gone, so `find` reached the mythos copy.

**Root fix shape.** `find`/`done`/`take` resolve an id in the CALLER's inbox, `lane()` of the session. An id present
in more than one inbox is refused loudly when no inbox is named. Sibling sweep: every other caller of `find()`
(`take`) and every multi-lane `send` loop (plan_wave release; any `for lane in PARTIES`) needs the same treatment,
or `send` must give each lane's copy a distinct id. The self-test needs one case with the same id in both inboxes.
