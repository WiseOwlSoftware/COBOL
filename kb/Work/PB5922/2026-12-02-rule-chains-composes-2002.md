# PB5922: rule_chains.py must compose 1985->2002->2023 once 2002 is linked into the lineage

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

Source: `E:/COBOL-coord/scratch/reports/w20262265b-PB6385-report.md` (L2), the PB6385 landing branch `worktree-wf_bcff6b2b-23b-2`.

PB6385 added `scripts/spec/rule_chains.py` (`--write` generates `RuleChains.g.cs`, `--check` is the RULE CHAINS audit): it derives a
1985 citation for a 2023 rule from the lineage, 1985 to 2023 only. PB5922's 2002 and 2014 directions depend on PB5256, which holds 2002 and
has not linked it into the lineage. When 2002 is linked, `rule_chains.py` must compose 1985->2002->2023 and emit 2002 and 2014 columns;
its `--check` is built to go red naming the linked edition, to force that change. Whoever fixes this note finds the audit red at the link,
not silently green. (PB5256 is landed, so it takes no addendum.)
