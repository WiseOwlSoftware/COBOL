## The differential fuzzer judges two back ends against each other (PB6847, W1-7)

`scripts/differential_fuzz.py` gained a pair mode (`scripts/fuzz_pair.py`): `--pair wiseowl:csharp,wiseowl:cecil` runs both sides
through `conformance-suite/adapters/wiseowl.json` with `--backend NAME` appended to the compile and flag commands (the adapter file
is untouched), with no GnuCOBOL and no adjudication. Side A is `we`, side B is `they` in the existing `classify` classes; pair mode
adds `THEY_CRASH`, and reads an output or exit difference that A does not reproduce on a second run as `UNDEFINED_RESULT`
(CURRENT-DATE and the like), so a lead is a difference between the back ends and not noise. A THEY_REJECT whose error codes are all `CIL`
is the back end saying it does not compile the program yet; the report counts those apart, by reason, from the disagreements.

`--replay DIR...` re-judges stored programs with no model call, one judgement per distinct program text (SHA-256, LF line ends),
skipping a correction round's `.rN.cob` and programs their run recorded as refused by both compilers; `--limit N --seed S` takes a
seeded sample and a rerun over the same `--out` judges only what is missing. Generation stays on the local Ollama writer
(`--writer claude` and `files` are refused). `--families F` reads `cobol --emit-tree` (W1-2); the compiler today answers "Unrecognized
command or argument", so the flag stops the run naming W1-2 instead of keeping every program. `DIAG_CODE` now reads `CIL` codes too, and
`Fuzz` takes the judge through one hook (`Settings.pair`).

Re-probe: `cobol --backend cecil` compiles and runs an ADD/DISPLAY program identically to csharp; on a 500-program replay sample the
verdict counts are in the report of PB6847. Tests: `python scripts/selftests/fuzz_pair/test_pair.py` (pair parsing against BackendNames, side commands,
verdict classes, replay dedupe and resume over stubs, the generation path through `Fuzz._one`, the families refusal, the flag refusals)
and `python scripts/differential_fuzz.py --self-test`.
