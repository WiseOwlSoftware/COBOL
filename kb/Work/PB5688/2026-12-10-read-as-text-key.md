## A script read as text no longer widens the key; the slow run is host load, not one step

**Question 2 of the note: why the PASS is keyed on `content:scripts/selftests`.** `Deriver.static` followed, for a bash
or PowerShell self-test, the closure over EVERY script its code mentions, as if each were run. `scripts/guard-verify.sh`
mentions `scripts/guard-fast.sh` only as an operand of the awk that checks the guard scripts for a process substitution;
guard-fast.sh runs the self-tests and names `scripts/selftests`, and the follower took that directory as
guard-verify's input. Recurrence: the gate of `acct1-pb6998-train-per-account` on 2026-12-10
(`E:/COBOL-coord/scratch/acct1-pre/gate-pb6998fix.log` line 1599: "HANG in 3862.4s — re-run: 1 input(s) changed since
the newest PASS — content:scripts/selftests"), a branch that edited two Python self-tests.

**Decision (recorded in the module docstring of `scripts/self_test_inputs.py`, READ AS TEXT).** Whether a mention is
run or read is DECLARED, not guessed: `# SELF-TEST-TEXT: <script> …` on a header line of the mentioning script. A
declared script is an input as itself (its content) and its own mentions are not followed. The declaration is CHECKED
against the script's code each time the inputs are derived (`Deriver.text_only`): it must name a tracked PowerShell or
bash script the code mentions, and every simple command that mentions it (logical lines split at pipes, separators,
groupings and command substitutions, also inside double quotes) must be a TEXT_COMMANDS command holding it as an
operand, with no `system(`, `getline` or sed `e`. A sourced, executed, assigned or invoked mention raises, and the
runner records no PASS. An undeclared mention stays followed. A heuristic run-or-read classifier was rejected: a
misclassified run is a silent wrong GREEN, and only a declaration the code must bear out keeps the narrowing sound.

**A soundness hole found on the way, fixed in the same change.** The tokenizer kept `$ROOT/scripts/x.sh` as the token
`ROOT/scripts/x.sh`, which resolves to nothing, so every `$VAR/`-led mention was invisible: guard-verify's own
`. "$ROOT/scripts/guard-compiler.sh"` reached the key only through the awk line and guard-fast.sh, and
`scripts/guard-population.sh`'s self-test was not keyed on `tests/nist/corpus.tsv`, which it reads. Variable names are
now dropped before tokens are taken (`_without_names`: a reference, an assignment's target, a declaration's names), so
`local arch` no longer names the directory `scripts/arch`.

**Keys before and after, all 22 untraced self-tests** (`Deriver.static` on this tree, before and after the change):
- `scripts/guard-verify.sh`: directories `scripts/selftests` → none; files lose `scripts/guard-nist-audit.sh` (named
  only in its comments; reached only through guard-fast.sh's mentions). Its 18 static files remain: the scripts it
  sources or runs (guard-compiler.sh, guard-run-group.sh, guard-verdict.sh, guard-baselines.sh, python-resolve.sh and
  guard-population.sh through guard-run-group.sh), the ones it reads as text (guard-fast.sh, and setup-wsl.sh named in
  python-resolve.sh's message), the NIST tables it copies or reads (corpus.tsv, run-environment.tsv,
  normalization-cases.json), toolchain.env, Directory.Build.props and the CLI csproj (guard-compiler.sh's selection),
  and the runner.
- `scripts/guard-population.sh`: gains `tests/nist/corpus.tsv`. `scripts/linux-gate.sh`: gains external_corpus.py,
  guard-compile.sh, install-tool.sh, test_population.py. `scripts/test_fuzz_night.ps1`: gains install-tool.sh,
  toolchain.py. `scripts/install-tool.sh`: loses the false directory `scripts/arch`. Every other key is unchanged.
- Declarations added: `scripts/guard-verify.sh` (`scripts/guard-fast.sh`), `scripts/python-resolve.sh`
  (`scripts/wsl/setup-wsl.sh`, named in its no-Python message).

**Question 1: which step takes the time.** Measured alone on this host, 2026-12-10, with a timestamp per output line
(`E:/COBOL-coord/scratch/acct1-pb5688/guard-verify-timed.log`): `=== DONE rc=0 after 242s`. The compiler watchdog
self-test under 1 s; about 90 evidence-rule witnesses 1 s to 210 s, 2 s each on average, the longest single gap 10 s; the
parity table 210 s to 242 s (32 s for 26 cases). No step dominates: each witness drives the real group runner in a
fresh Git Bash process tree, and the cost is process creation spread evenly over the cases.

**Question 3: hang or slow run.** A slow run. In the 2026-12-10 gate the last line it printed before the stop was "a
declared termination whose closed data file equals its golden is TERMINATES", which the timed run reaches at 169 s of
242 s: it was about 70 % through at 3,600 s, a slowdown of about 21×. The whole self-test phase of that gate was
slowed alike: its 56 GREEN self-tests took 1,681 s on average, orchestrator PowerShell self-tests 3,254–3,339 s each.
The 2,219 s of 2026-11-15 sits in the same band.

**What is left (bounded).** The run time under a loaded gate is the self-test runner's host-wide contention, not this
self-test: measure the gate's self-test phase (places in use, processors busy, per-test wall time against its alone
time) on one loaded gate and decide its concurrency from that. With the key narrowed, a branch that edits only
Python self-tests no longer re-runs guard-verify.sh at all. The hang limit stays as it is.
