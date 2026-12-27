- **D-INTEGER-CARRIERS — Integer operands and host carriers (§2023:4.5 / §2023:4.6 — the limits of an implementation)**:
  an integer data item or literal holds up to 31 digits (§2023:13.18.40.3 SR14, §2023:8.3.3.3.2), and every rule that
  consumes one asks about its VALUE. The .NET integers that hold such a value set two limits:
  **(1) an integer-n that the compiler itself has to work with** — a table size, a record or block size, a LINAGE or
  PAGE line count, a report LINE or COLUMN, an ordinal — is limited to **2,147,483,647**; a larger literal is
  `COBOL2427` (§2023:4.5: "Translation may be unsuccessful due to factors other than lack of conformance", whose
  NOTE names "the limits of an implementation"). The same
  limit applies to an integer-n that is not written as a literal of the clause itself — an integer constant-name substituted for integer-n
  (§2023:13.10.4 GR1: OCCURS K where K is 77777777777) and a reference-modification literal of a CONTROL, TYPE CF or
  SUM … RESET ON operand (§2023:13.18.16.3 SR4; the prior control is laid out as the slice, §2023:13.18.16.4 GR3) — and the
  message says that the integer is beyond the limit. <!-- maintainers: The written literal is screened once for every `integerLiteral` by
  `Validation/IntegerOperandPass` and read by the binder only through `IntegerOperandRules.HostValue`; the others through the one text reader
  `HostIntegers.TryHostValue`, which reports "integer literal, saturated" rather than "not an integer literal", and the one sentence `BeyondLimit`. -->
  Exempt,
  because their value is carried at full width: PERFORM integer-1 TIMES, WRITE ADVANCING integer-1 LINES, and
  the DYNAMIC LENGTH LIMIT (clamped as A.1 item 62 says). **(2) a run-time integer value that a 32-bit or 64-bit integer of .NET takes** — a GO TO … DEPENDING selector, a reference-modifier position or length, a PERFORM TIMES
  count, a RETRY amount, a STRING / UNSTRING pointer, a RELATIVE KEY, a boolean shift
  count, an OCCURS DEPENDING current count, an ADVANCING or LINAGE line count, a termination status — is
  **saturated**, never wrapped: a value beyond the range is taken as the end of the range nearest to it. So is a CONTINUE AFTER period. <!-- maintainers: `CobolNum.Position` / `Position32`, built only by `NumNodes.HostInt64` /
  `HostInt32`; a CONTINUE AFTER period is saturated inside `CobolTiming.ContinueAfter`, which reads the interval on its own carrier through `CobolNum.PositionOf`. -->
  A wrap maps an out-of-range value back into range; saturation keeps every rule's out-of-range
  answer, because every range those rules test lies strictly inside the range of that .NET integer: `GO TO … DEPENDING ON` a
  selector of 4,294,967,297 falls through (§2023:14.9.17.4 GR2), a reference-modifier start of 4,294,967,297 raises
  EC-BOUND-REF-MOD (§2023:8.4.3.3.4 GR5c), a STRING pointer of 2^64 + 3 overflows and stays unchanged (§2023:14.9.43.4 GR6,
  GR8). A saturated subscript or OCCURS DEPENDING count is still outside every table, and the diagnostic
  names the value the program holds, not the saturated one; so it is for a reference-modifier's leftmost position or length, and
  for an integer literal past 64 bits. <!-- maintainers: `CobolPosition<PositionUse.Subscript>.Read` returns an `Occurrence`; `CobolPosition<PositionUse.RefMod>.Read`. --> A repeat count saturates at 2^63 − 1, which no terminating run can tell from a larger one; the
  limits a program can observe are an **ADVANCING line count** above 2,147,483,647 (≈ 4 GiB of line terminators),
  which advances 2,147,483,647 lines, and the termination status (A.1 item 192 in §7). An UNSTRING TALLYING count is
  summed exactly, never narrowed. <!-- maintainers: `semgrep` rules `wiseowl-cobol-integer-value-cast-narrowed` and
  `wiseowl-cobol-integer-n-parsed-outside-host-value` hold both rules to their one place. -->
