- **D-STR1 — STRING runs in place: a SENDING operand is read when its transfer begins.** §2023:14.9.43.4 GR10, and §2014:14.9.39.3 GR10 in the same words — *"If identifier-1, or identifier-2, occupies the same storage area as
  identifier-3, or identifier-4, or if identifier-3 and identifier-4 occupy the same storage area, the result of the
  execution of this statement is undefined, even if they are defined by the same data description entry"* — and Annex A.2 item 60 leave the case open; §2023:4.4 GR2 makes a run unit that allows it conforming, and GR10
  widens §2023:14.6.10 GR2 so the overlap is undefined even for one data description entry. **Wise Owl COBOL moves the
  characters into identifier-3 as the statement runs and reads each sending operand when its own transfer begins:**
  the image the earlier transfers built is stored into identifier-3 first, so a sender that shares storage with
  identifier-3 (the same record, a REDEFINES view, a level-66 alias, a table element, a group that contains it, a LINKAGE
  item passed twice by reference or a BASED item) reads what those transfers wrote. GR6 words the transfer as though the
  characters "were moved one at a time from the source into the character positions of the data item referenced by
  identifier-3", which is the in-place reading. This is libcob `cob_string_append`, which moves with `memcpy`
  into `string_dst->data` and reads `src->data` (and the delimiter's storage, D-STR2) on every call. Measured (cobc 3.2.0 and Wise Owl COBOL agree): `STRING "XY" R1(1:2) R1(3:2) INTO R1` over `R1 = "ABCDEFGHIJKL"` gives `XYXYXYGHIJKL` (reading every sender once, before the first character moved, would give `XYABCDGHIJKL`), a table element sender `T(1)` after `"123"` filled `T(1)` gives `123123ZZZ`, a
  numeric DISPLAY item as its own sender (`"99"` then `N` over 123456) gives `999934` with the overflow of GR8, a group
  sender that contains its receiver (`"ab"` then `G` into `G`'s first four bytes) gives `ababBBBB`. **A data item to
  the left of a user-defined function's reference** has its value taken before that function runs (§2023:14.6.4 GR7), into an item of its
  own that no transfer reaches, so it is not read again; a sending operand that may share storage with identifier-3 is read when its transfer begins there too, so one rule gives its value whatever stands to its right and whatever
  checking of exceptions is on. **Not an overlap effect:** ONE sender whose own transfer overlaps the positions it writes (`STRING R(1:6) INTO R WITH
  POINTER 3`): libcob calls `memcpy` over overlapping storage, which the C standard leaves undefined, and glibc moves
  the sender as it stood when that transfer began (`ABABCDEFIJKL`; a character-at-a-time smear, GR6 read literally,
  would give `ABABABABIJKL`). Wise Owl COBOL does the same, because a transfer copies the sender's image in one step, and it is the platform's behavior, not a rule. The compiler decides from the declarations whether a transfer can reach an operand; an operand that only may share the storage is read again too, which changes nothing where it does not share it. A STRING whose operands are provably disjoint, or whose only reachable operand is its first sending, reads each operand once and stores identifier-3 once. <!-- maintainers: `OperandOrder.Sequence`, `StringTransfer`, `StorageOverlap.MayShareStorage` asked by `StringEmitter.ReadsStorageOf`. Pinned by
  `conformance:cases/14.9.43-STRING/pb1908_string_overlap_sender` (S1 to S5) and
  `conformance:cases/14.9.43-STRING/pb1908_string_overlap_linkage` (K1, by-reference aliasing), a function to the right by
  `conformance:wiseowl/cases/14.9.43-STRING/string-shared-sender-function-right`, and held by
  `unit:StringLiveReadDriftTests`. -->
