## Entry 4483 — 2026-12-07 07:20 PST — A construct the edition gate refuses is not also judged by the repetition rule; The implementor's action after a critical I-O status is no portable expectation; the usage lint reads every edition's USAGE format

### A construct the edition gate refuses is not also judged by the repetition rule

PB6881 (found by the round-1 review of train-20261207T130042Z, lead R1-4). At `--std 85`, `PROGRAM-ID. P IS RECURSIVE RECURSIVE.`
drew the gate's COBOL0885 and a COBOL2104 from `ChoiceIndicators.AtMostOnce` about a phrase the edition lacks. The re-probe on this
tree reproduced it for RECURSIVE, GOBACK RAISING, the GOBACK status phrase and FOR ALPHANUMERIC at 85, and PREFIXED at 2002
(OPTIONS INITIALIZE at 2014 has the same shape, found by the sweep of callers).

Fix at the one reader: the count overload of `AtMostOnce` takes the construct row the gate reports the alternative under and is
silent when `ConstructRegistry.GateErrorCodeAt` returns an error code at the edition in force. That is the gate's own verdict, so a
permissive edition (gate only warns) still gets COBOL2104. The array overload, `ForPhrasePair` and `AlphabetPair` pass the row
through. The parameter is required, never defaulted; INITIAL, COMMON and the ClosedFormatPass rows pass `null` (in force at every
edition). Ten call sites updated.

Tests: `ChoiceIndicatorsEditionGateTests` (12 cases): below the introducing edition each construct draws its gate code and no
COBOL2104; at 2023 the same program still draws COBOL2104. Unit filter (this class, ForPhrasePairDriftTests,
ClauseCardinalityDriftTests): 23 passed. TwoArmCite ratchet: 7 passed. semgrep verify: PASS.

Finisher, after train-20261207T140618Z went red on this branch (three failures). The construct parameter is the registry's typed
row, `ConstructDialectStatus`, not a string: a new `ConstructRegistry.Row(id)` resolves a `Constructs.X` id and throws on an
unregistered one (`IsAvailable` and `VerdictAt` now share it). NameTableOwnershipDriftTests rule (3) had flagged the string
parameter as a new string-taking member that gives a binder symbol; the two `string-parameter-members.json` entries are reclassified
under the new signatures, with the same reason. PB6444's two 85 tests in `GobackGeneralFormatTests` pinned the COBOL2104 this change
removes. They now pin PB6881's rule: RECURSIVE RECURSIVE at 85 draws COBOL0885 alone; a repeated status phrase draws its COBOL0900
(beside GOBACK's own COBOL0880) and no COBOL2104; INITIAL INITIAL at 85 keeps COBOL2104 citing §1985:X.3.1.2.

### The implementor's action after a critical I-O status is no portable expectation; the usage lint reads every edition's USAGE format

PB6880, the four leads of the review of PR #2504. (1) `pb6767-critical-using-open-terminates-85` pinned what the run unit does after a
critical status '35' on a SORT USING OPEN. §1985:IX.1.3.4 leaves that action to the implementor ("the implementor determines what
action is taken after the execution of any applicable USE AFTER STANDARD EXCEPTION procedure", Annex C item 43), it is no enumerated
A.1 value, so no `implementor-defined` section can hold it and the test is `portable: unverified`; so is
`pb6755-merge-giving-failed-write-closes-85` (its own CLOSE answers '42' and the program goes on). The sweep matched each portable
85 test's DISPLAYs of a FILE STATUS item against its expected output and restored 129 tests in all (the pb5924 witnesses, the
g85_f15/f16/f20 status tables, the USE-procedure tests); 25 whose USE procedure ends the run unit itself stay, since the implementor's
action has nothing to decide there. The suite is 2272 tests over all editions (was 2401) and the 85 rows term reads 928 (was 784): those
rows' only cleared witnesses pinned the implementor's action. A portable witness needs the USE-and-STOP-RUN shape, one critical status per run.
(2, 3) `cobol_source.USAGE_FORMATS` is now the one table of the four editions' USAGE formats (§1985:VI.5.14.2, §2002:13.16.58,
§2014:13.18.60.1, §2023:13.18.60.2), `usage_issues` holds a test to the format of every edition it is accepted at, and the message
cites the format and names the oldest accepted edition lacking the word; three self-test cases cover each edition's must-refuse and
must-accept usages; the sweep over `cases/` found no accepted test below its edition's format. (4) The 13 tests with no GnuCOBOL verdict
were run (cobc 3.2.0, `-std=cobol85`, WSL): 2 PASS, 11 FAIL, each with a gnucobol-nonconformance cause and citation (§1985:IV.4.3.8.1,
§1985:X.4.6.4 GR2, §1985:XI.4.4.4 GR9); the second-compiler term is 0. Addendum `kb/Work/PB6880/2026-12-07-implementor-action-after-critical-status.md`.
Targeted checks: `generate.py --check` GREEN, `generate.py --self-test` ALL GREEN, `self_tests.py --only .../test_cobol_source.py` GREEN (34 cases).

