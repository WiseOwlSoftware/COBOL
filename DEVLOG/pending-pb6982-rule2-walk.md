## PB6982: every open workflow-tooling note states its loss in the four flow numbers, or is retired

Process rule 2 of the tooling review is applied once. It covered the 574 open, blocked or half notes whose area is tooling,
process, orchestrator or tests/harness (not tooling/upstream).

One reader per 25 notes read each note, its addenda and the current code. It kept the note with the flow number it moves
and an estimate of the loss, or proposed retiring it with the evidence: fixed or superseded in the current code, a
duplicate, a deleted mechanism, or no measurable loss. A second, adversarial reader then tried to overturn each proposed
retirement. It overturned 22, which stay open. One retirement went unchallenged and stays open as well.

The result is 434 notes retired and 140 kept. `kb/Work/PB6982/2026-12-10-rule2-walk.md` lists every kept note with its
loss and every retired note with its evidence. A retired note carries `status: retired`, RETIRED in its heading, and a
`closes_rows_reason` that names the walk. A retired note comes back only through a new note that states its loss.
