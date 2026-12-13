## Discharged (2026-12-13): designed as DESIGN-architecture-review §8.3 (22), carried by PB7107, PB7108, PB7109

Source: the decision note PB7106 and the entry it records.

This note asked for a DESIGN-architecture-review §8.3 entry for `ArithmeticEmitter` and its Extract note. The entry is (22), read from every member at
origin/main 622b2a89e5, and its three steps are notes of their own, in order:

- PB7107: the numeric store (`StoreArith`, `Narrow`, `NarrowingOf`, `LongDigits`, `BwzFlag`, `ScaleOf`) leaves for
  `NumericStoreEmitter`; the nine emitters that took the arithmetic emitter only to store take the store.
- PB7108: the size-error scope (both `EmitArith`, `WriteSizeCatches`, `GuardedStore`, `ReceiverStore`,
  `KeepsOnProhibitedInexact`, `EmitProhibitedInexactKeep`, `TakenBy`, and the gated REMAINDER store) leaves for
  `SizeErrorScope`.
- PB7109: DIVIDE REMAINDER and its subsidiary quotient leave for `DivideRemainderEmitter`.

The three targets are the three this note proposed. What the entry adds: the order, the seams, each step's callers, and the
stored 1985 code reads each step owes a re-read for. `SetRcv` and `RcvFor`, which this note placed in the scope, stay with
the statements and ask the scope's `TakenBy`. Nothing is left for this note to do, so it is retired.
