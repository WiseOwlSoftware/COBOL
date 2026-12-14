## PB7125: the baseline, the measurement and the status reads are one file per test, and one tool converts and carries them

Every 1985 slice that adds a test writes three records: gnucobol's baseline, its measurement and WiseOwl's status
reads. Each held every test's entry in one file. Plain git met them in 9 of 414 merges in three days, and every one
was resolved by hand as a union of disjoint keys. Design section 8 answered such a conflict by re-recording, which
means a GnuCOBOL run.

**The shape.** Each record is now a directory per edition holding one `<test id>.json` per test:
`baselines/gnucobol/85/<id>.json` holds `{"verdict": ...}`, `measurements/gnucobol/85/<id>.json` holds the verdict with
its bucket, cause and citation, and `wiseowl/status-reads/85/<id>.json` holds the inputs, the reading, the verdict and
why. What was a file-wide field went into the entries, or into one small file that changes only with what it holds:
- each status read names the reading that made it, so a merge that mixes two readings is red, by test;
- the measurement's version line and its complete editions are `measurements/gnucobol/record.json`, which `record`
  rewrites only when either changes;
- the compiler is the directory's name.

**One reader, one writer.** `conformance-suite/harness/config.py` holds the rule that names a file, the reader and the
writer, for these three records and for the refusals, options and points. The generator's copy of the reader is
gone. The writer leaves a file alone when it already holds its entry. The reader takes each name's kind from the one
listing (`os.scandir`), because on this host a `stat` per file cost more than half as much as reading the file. The generator reads each
record once: the readers on its path take 300 ms, against 8 ms for the three single files. The same listing change
takes the 5,767 refusals from 424 ms to 224 ms.

**The conversion is the resolver's other half.** `scripts/carry_retired_registers.py --split` wrote the records-only
commit, and the files read back equal to the single files, value for value: 3,062 baseline verdicts, 2,342 measured
tests with 597 failures, and 1,390 status reads. A branch that still writes a single file meets a modify/delete
conflict at its merge of main. In the conflicted worktree the same tool, run without `--split`:
- writes each entry the branch added as that entry's own file;
- carries a changed or removed entry when main left it as the merge base had it;
- reports a test both sides changed, with the branch's entry and main's file;
- prints the counts, and re-records nothing.
Its self-test replays the two recorded merges with neutral ids: the single files conflict in all three records, and the
per-test files merge clean with both sides' entries. `RegistryShapeDriftTests` holds the shape, and its census refuses
any suite JSON file that holds two tests' entries.
