# The proof of the keyed store

Relative and indexed files, held against the clauses of ISO/IEC 1989:2023: what each statement answers, what a file holds after a death, a refusal or a
power failure, and what a statement asks of the host. The tests of this folder run a small part with fixed seeds at every merge. The same code is a program for
the long runs.

| File | What it is |
|---|---|
| `ReferenceFile.cs`, `ReferenceConnector.cs` | A file as a list of records and a file connector as a few fields, written from the general rules and not from the runtime. |
| `Scenario.cs`, `ScenarioGenerator.cs` | A file, its connectors and random statements, from a seed. `ReferenceSide.Judges` names what the clauses do not decide, which the comparison leaves out. |
| `EngineSide.cs` | The runtime's side: the one file that names its statement interface. |
| `KeyedComparison.cs` | Both sides, statement by statement, and the audit of the file at the end. A difference is cut to the shortest scenario that shows it. |
| `FaultProof.cs` | Random statements over the fault medium (`../MemoryPageMedium.cs`): death, power failure, a refused write, a refused sync, a full medium. |
| `SeveralFilesProof.cs` | COMMITs over a sequential, an indexed and relative files on one disk that stays full: each program is killed or refused, and the next one goes on with what it left. One writer, or up to three whose statements alternate. |
| `KillProof.cs` | Real processes on a real file, killed while they write and while they recover. |
| `CostProof.cs` | The pages, calls and syncs of each phase of a file's life. |
| `ProofProgram.cs` | The program. |

## The program

Build the Unit tests, then run their assembly. `DOTNET_gcServer=0` keeps it small; it uses four threads or four processes at most.

```
dotnet build tests/WiseOwl.Cobol.Tests.Unit
dotnet tests/WiseOwl.Cobol.Tests.Unit/bin/Debug/net11.0/WiseOwl.Cobol.Tests.Unit.dll proof <command>
```

| Command | What it does |
|---|---|
| `compare <kind\|all> <first seed> <seeds> [steps] [synced]` | The comparison. It lists the differences by kind, the shortest of each whole. `synced` makes the store's syncs. |
| `faults <kind\|all> <first seed> <seeds> [steps] [trace]` | The faults, each over one connector alone and one under commit control. |
| `several <first seed> <seeds> [rounds] [trace]` | The COMMITs over several files on a full disk. |
| `kill <kind\|all> <first seed> <seeds> [rounds] [writers] [trace]` | The kills. With two to four writers, each has records of its own and some are killed while the others go on. |
| `cost [records]...` | The table of costs. |

The kinds of `compare` and `kill` are `Alone`, `TwoConnectors`, `TwoRunUnits`, `Transactions` and `TransactionsShared` (several writers: `Alone` and `Transactions`);
those of `faults` are `Death`, `PowerFailure`, `RefusedWrite`, `RefusedSync`, `FullMedium` and `PowerFailureWhenFull`. A message names the seed and the kind: the command with that seed and
a count of 1 repeats the scenario. A kill is the exception: the statements are the same, the moment the process dies is not.

`WISEOWL_COBOL_STORE_LOG=WRITTEN` makes the store write its log where it would map it: `compare` and `kill` are to be run both ways. In `faults` an even seed
has a mapped log and an odd one a written log.

Long runs that found something or were enough to trust a change:

```
proof compare all 1 6000 120
proof compare all 1 60 3000
proof faults all 1 1000 200
proof several 1 1000 40
proof kill all 1 100 10
proof kill all 1 30 10 3
```

The 10 000 kills that the design asks for, on each system with each form of the log, are made in slices of about ten minutes that add up, on a quiet machine:

```
python scripts/keyed_store_kills.py run --tests tests/WiseOwl.Cobol.Tests.Unit/bin/Debug/net11.0 --results <directory> --log mapped
python scripts/keyed_store_kills.py run --tests tests/WiseOwl.Cobol.Tests.Unit/bin/Debug/net11.0 --results <directory> --log written
python scripts/keyed_store_kills.py total --results <directory>
```

On Linux the kills are to be run once more while programs read `/proc/<pid>/smaps_rollup` and `/proc/<pid>/environ` of the processes: a killed process keeps its mappings for as long as somebody reads them (kb/Work PB11881).

On Linux the file has to be on a file system of Linux, not on a mounted Windows drive: copy the output directory there and set `TMPDIR` if `/tmp` is in memory.

## A change of the store

- Another statement interface: `EngineSide.cs` alone.
- Another page medium: the wrappers `UnsyncedMedium`, `ProofMedium` and `CountingMedium`.
