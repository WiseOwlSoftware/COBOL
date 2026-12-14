## Entry 4768 — 2026-12-14 12:39 PST — A lane alert about a branch is mailed to the branch's owner

The 2026-12-14 incident: `integration-pipeline-6`, account 1's, read BOUNCED for 61 minutes and the review lane's stall
alert went to `operator`, account 2's inbox (kb/Work PB7174).

Two causes. `land_lane.notify_account` addressed every alert to `mailbox.recipient(TO_ACCOUNT)`, the account the process
runs under, which no longer names a branch's owner now that one driver ticks both accounts' lanes; and a hand
integration, having no report, read with no owner and no foreign mark, so account 2's review lane took it as its own.

`owner.alert_lane` now decides the addressee: the owning lane, else the running account's with a said fallback and the
remedy. `notify_account` takes a required `owner_lane`; every caller names it (survey row `owner` for the stall and
holds, the job's `account` for a parked job, the train's account, `owner.mine` for alerts about the lane itself).
`prune_worktrees.assign_integration_owners` owns an integration by the one account whose branches it carries; the other
account reads it OTHER ACCOUNT. Design: DESIGN-landing-pipeline.md 6.2 and 9.4.

Replay: `test_owner.py` cases 090-110. On the old code case 090 reads `{mythos: [], operator: [both stalls]}` and 110 reads
owner `''`; on the new code both pass, with the operator-owned control. Re-probes of the other callers: none was wrong in
a one-account process; they now name their owner explicitly.

