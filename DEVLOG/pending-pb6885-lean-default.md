## The lean dispatch prompt becomes the default for emit-tree conversion rows (kb/Work PB6885)

Five rows of the emit-tree campaign were each implemented twice, in pairs: once from the prescribed brief and once from a prompt of about 230 words that states the goal and what done means. The rows were SET, numeric MOVE, group MOVE, DISPLAY and termination. Each branch got a blind review from one brief and one whole gate. The three criteria were recorded before runs 4 and 5 (kb/Work/PB6885/2026-12-07-run-2.md), and all three held:

- **Weighted blocking findings:** lean 9, prescribed 20.
- **First-gate GREEN rate:** lean 3/5, prescribed 2/5.
- **Median wall-clock:** lean 38.9 min, prescribed 52.1 min.

kb/Work/PB6885/2026-12-07-runs-4-5.md records runs 4 and 5, the tally and the caveats.

The prompt is now a template, `.claude/skills/workstream/templates/dispatch-lean-conversion.md`. Two lines were added after the measurement, each for a finding class the reviews kept finding: check the existing builders before calling a shape unconvertible, and commit nothing unintended. The template's header records both. The loop's rendered dispatch specs (`make_dispatch_specs.py`) are unchanged: the experiment measured only hand-dispatched conversion rows.
