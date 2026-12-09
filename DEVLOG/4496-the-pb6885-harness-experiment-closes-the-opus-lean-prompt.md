## Entry 4496 — 2026-12-07 15:17 PST — The PB6885 harness experiment closes: the Opus lean-prompt bundle becomes the default for hand-dispatched conversion rows, confounded by model (kb/Work PB6885)

Five rows of the emit-tree campaign were each implemented twice: SET, numeric MOVE, group MOVE, DISPLAY and termination. One arm got the prescribed brief, the other a prompt of about 230 words stating the goal and what done means. Each branch got one blind review brief and one whole gate.

All three criteria recorded before runs 4 and 5 held:

- **Weighted blocking findings:** 9 against 20.
- **First-gate GREEN rate:** 3/5 against 2/5, or 2/5 against 2/5 if t9's host-exhausted first gate is counted strictly.
- **Median wall-clock:** 38.9 against 52.1 min.

Review of this landing found that the arms also differed in model. The prescribed arm ran as `cobol-implementer`, pinned to Sonnet at medium effort, and the lean arm ran as `general-purpose` on the session's Opus. The subagent transcripts confirm it, and the run-1 note's claim that the model was unchanged was wrong. The result therefore belongs to the bundle, not to the prompt.

The bundle becomes the default for a hand-dispatched emit-tree conversion row: `.claude/skills/workstream/templates/dispatch-lean-conversion.md`, which names the agent type. Which half helped, and the cost per row, stay unmeasured. kb/Work/PB6885/2026-12-07-runs-4-5.md has the runs, the tally, the correction and the caveats. The loop's rendered dispatch is unchanged.

