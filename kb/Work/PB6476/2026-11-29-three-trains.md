# PB6476, 2026-11-29: the thirteen steps run as three trains, not thirteen waves

This file stands beside the decision note (CLAUDE.md rule 8); the note's body is unchanged.

**The owner's judgement.** The decision's step table (`## The steps`) and the step notes say "Each step is one wave". The owner
judged that inefficient: "One wave per step seem inefficient". So the thirteen steps run as THREE TRAINS. Each train has one
implementer, one gate and one landing:

| Train | Steps | Notes |
|---|---|---|
| A | 1 to 4 | PB6258, PB6291, PB6274, PB6275 |
| B | 5 to 8 | PB6477, PB6478, PB6479, PB6480 |
| C | 9 to 13 | PB6481, PB6482, PB6483, PB6484, PB6485 |

**What stays.**
- The step order and each step's pinning test.
- One commit per step, with `python scripts/arch/compare_oracle.py` IDENTICAL after each. The oracle is the per-step proof
  inside a train, and the train's gate is the one gate.
- Every caller changes in the step that moves its subject.

**What changes.**
- A train's branch carries its steps' commits in order.
- Train B is stacked on train A's READY head (its branch starts from A's head, not from main), so B never waits for A's
  landing to start.
- C follows B the same way.
- Each train lands its notes together, with one DEVLOG entry covering its steps.

**Train A.** It runs on branch `worktree-agent-aa162a7d62be7ae73` (wave 20262204, group A). Its report names what train B must
know.
