## Entry 4641 — 2026-12-10 15:34 PST — PB5688: a script a self-test only reads no longer widens its key; the NIST guard self-test is not keyed on scripts/selftests

**The defect.** `scripts/self_test_inputs.py` keys a bash or PowerShell self-test's PASS on the closure of every script
its code mentions, as if each were run. `scripts/guard-verify.sh` mentions `scripts/guard-fast.sh` only as an operand of
the awk that looks for a process substitution in the guard scripts; guard-fast.sh names `scripts/selftests`, so
guard-verify's PASS was keyed on `content:scripts/selftests` and re-ran on every branch that touched any self-test. On
2026-12-10 it did so on `acct1-pb6998-train-per-account` (two Python self-tests edited) and was stopped as a HANG at
3,862 s, turning the gate RED.

**The re-probe.** `python scripts/self_test_inputs.py scripts/guard-verify.sh` on origin/main: 19 static files, 1
directory, `scripts/selftests/ (90 files)`; the only script in the closure that mentions it is guard-fast.sh.

**The fix.** A mention is followed unless the mentioning script declares it text, `# SELF-TEST-TEXT: <script> …` on a
header line, and the declaration is checked against the code each time the inputs are derived (`Deriver.text_only`):
every simple command that mentions the declared script must be a TEXT_COMMANDS reader (awk, grep, sed, cat, echo,
Get-Content …) holding it as an operand, on a line whose every other command is one too (so `cat x.sh | bash` and
`eval "$(cat x.sh)"` are refused), with no `system(`, `getline`, awk `print |`, sed `e` or redirection into a script; a sourced, executed, assigned or
invoked mention raises and the runner records no PASS. The declared script stays an input as itself. guard-verify.sh
declares guard-fast.sh; python-resolve.sh declares `scripts/wsl/setup-wsl.sh`, which it names only in a message.
A run-or-read heuristic was rejected: a misread run is a silent wrong GREEN.

**Found on the way.** The tokenizer read `$ROOT/scripts/x.sh` as `ROOT/scripts/x.sh`, which resolves to nothing, so
every variable-led mention was invisible (guard-population.sh's self-test was not keyed on `tests/nist/corpus.tsv`,
which it reads). Variable names are now dropped first (`_without_names`: references, assignment targets, the names of
a `local`/`declare`/`export`, up to its separator, so `local x=1; bash y.sh` and `local f="$ROOT/y.sh"` still
mention y.sh), which also stops `local arch` keying `scripts/arch`.

**Keys after.** guard-verify.sh: 18 files, no directory (`scripts/selftests` and `scripts/guard-nist-audit.sh` gone).
Of the 22 untraced self-tests, guard-population.sh, linux-gate.sh and test_fuzz_night.ps1 gain only files they reach
through `$VAR/` mentions; install-tool.sh loses the false `scripts/arch`; the rest are unchanged.

**The slow step.** Run alone with a timestamp per line: 242 s, rc 0; about 90 witnesses at about 2 s each (the longest
10 s) and the parity table 32 s. No step dominates. In the red gate it was about 70 % through at 3,600 s, as slow as
every other self-test there (56 GREEN self-tests at 1,681 s on average): host load, not a hang. PB5688 goes `half`;
its finding `kb/Work/PB5688/2026-12-10-read-as-text-key.md` names the bounded next step on the self-test phase's
concurrency. The hang limit is unchanged.

**Tests.** `python scripts/self_test_inputs.py --self-test`: ALL GREEN, with ten new arms (read as text versus run,
run through another script, eleven refused declarations, a declaration that keeps its values and the commands
after it, variable names); each of the two mechanisms, reverted alone,
turns its arms RED (7 and 1 FAILED). The design doc (DESIGN-test-build-ci.md §3.14.10) describes the rule.

