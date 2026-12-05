## Entry 4424 — 2026-12-05 10:11 PST — PB6787: one COBOL-85 status-class rule for both readers of a TERMINATES report

PB6783 made an 85 abnormal-end report name the I-O status and file and no EC- exception, since COBOL-85 has none. Its two
readers then disagreed in opposite directions. `CorpusManifest.AssertAbnormalEndNames` checked only that the 85 report
said `I-O status ` and no `EC-`, so NC401M and ST146A no longer pinned which fatal status ended the run. Meanwhile the Linux
NIST guard (`guard-verdict.sh#guard_termination_verdict`) still demanded the declared EC- name, so account 1's hand
`linux-gate.sh --legs guard` failed both programs. CI's merge group does not run that leg.

**The rule, once.** At 85 a declared condition is pinned by its status class. The class is the first digit §2023:9.1.13.1
corresponds to the condition (`ExceptionCatalog.IoEcOfStatus`), among 1985's critical classes 3, 4 and 9 (§1985:VII.1.3.5
p3). Class 3 is 1985's permanent error (GRL2.3) and class 4 its logic error (GRL2.4). So NC401M's EC-I-O-PERMANENT-ERROR is
a 3x and ST146A's EC-I-O-LOGIC-ERROR a 4x. The rule is `CorpusManifest.Cobol85StatusClass`. The guard reads its tabulation
`GUARD_TERMINATES_CLASS_85` in `guard-population.sh`, and the new drift test
`CorpusManifestTests.Cobol85StatusClassTable_IsTheCSharpRule` holds the table equal to the rule and `guard-compile.sh`
free of `--std`.

**Both arms.** The C# 85 arm now matches `I-O status <class>[0-9]` and still refuses `EC-`. The 2002-and-later arm is
unchanged. The guard matches the same phrase, refuses an `EC-` in an 85 report, and reds a condition with no 1985 class.
The manifest test now refuses a TERMINATES row with no 1985 class too.

**Evidence.** The NC401M and ST146A golden runs at 85 passed. With NC401M's row mutated to the 4x condition, the test failed
on `Regex: "I-O status 4[0-9](?![0-9])"`. Account 1's captured Linux stderr scored `match` through the new guard arm, and
`regression` with the conditions swapped. `guard-verify.sh --self-test` reported ALL GREEN with six new termination
witnesses, and `guard-population.sh --self-test` passed 26 checks. The Linux guard leg itself was not run from this
Windows host.

