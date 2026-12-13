# PB7076 — the birth witness read the scheduler's state of a suspended thread, and a busy host turned the gate red

**What happened.** The first gate of the branch that lands the observer tree with the rest of the landing-pipeline
build (`acct1-pipeline-1` at `df2b86f2d4`, run `000001-20261213T201343Z`) ended `=== BUILD-LOCAL GATE: RED — Unit RED`.
One of 46,307 Unit cases failed, and every other leg ran whole and passed. The case is this note's own new witness,
`ProcessObservationDriftTests.AChildThatMakesAJobOfItsOwnAtItsStart_IsInItsTreeFromBirth_AndSoIsWhatItStarts`:

```
Assert.All() Failure: 1 out of 1 items in the collection did not pass.
[0]: Item:  "thread 208848: Ready"
     Error: Assert.EndsWith() Failure: String end does not match
            Expected end: ": Wait, Suspended"
```

**The cause.** The witness proves that a root is put in its tree's job before it runs an instruction. It does so by
reading, between the root's start and its assignment (`ChildTree.AtBirth`), that every thread of the root is
suspended. It read that as the scheduler's state of the thread: `ProcessThread.ThreadState` `Wait` with `WaitReason`
`Suspended`. A thread created suspended does not hold that state from its creation. The kernel counts the suspension
at once and queues it to the thread, and the thread takes it on its first turn on a processor; until that turn it
reads `Ready`. The gate ran beside self-test batches on a host 97 % busy, the root's first thread had not had a turn
when the birth was read, and the witness called a suspended root not suspended. The birth itself
(`tests/_shared/ChildTree.cs`, `BornInJob`) was right and is unchanged.

**The fix.** The witness reads the suspension itself, the thread's suspend count, as the count a `SuspendThread` of its
own finds there (its `ResumeThread` takes it back before it returns). A thread created suspended holds 1 from its
creation, whatever the scheduler has done with it. The same case now also reads 0 for the same thread once the tree
has resumed it and it has spoken, so every run shows that the reading tells a suspended thread from a running one.

**The replay.** A script confines every process of a run of the one case to one processor, puts the test host in the
High priority class (so the root it starts is Normal) and keeps the processor busy with a Normal spinner. The host
preempts the spinner whenever it wants the processor, which puts the spinner back at the head of its ready queue,
ahead of the root's first thread, so the root has not had its first turn when its birth is read.

| The witness | Result of 4 runs |
|---|---|
| as gated at `df2b86f2d4` | 0 passed, 4 failed, each `[0]: Item:  "thread <id>: Ready"` |
| reading the suspend count | 4 passed, 0 failed |

The whole class, unconfined: `Passed! - Failed: 0, Passed: 53`.

Two looser replays did not reproduce it, which is how the mechanism was narrowed: one processor alone (4 of 4
passed), and one processor shared with two spinners of the host's own priority class (4 of 4 passed). With every
thread at one priority the root's first thread gets its turn while its starter waits for the new process to be
registered, so the state is reached only when something of the root's own priority or above holds every processor
the root may use while its starter still runs. That is what a 97 % busy host of 32 processors gave the gate.

**Siblings.** `git grep -n "ThreadState\|WaitReason"` over `tests/` and `src/` finds no other reading of the
scheduler's state.

**What kind of witness this was.** One that reads a state the scheduler reaches later: it passes on a host with a
processor free and fails on one without. The reading is now of a fact that holds from the thread's creation.
