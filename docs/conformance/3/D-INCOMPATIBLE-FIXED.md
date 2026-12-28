- **D-INCOMPATIBLE-FIXED — Incompatible data in a fixed-point numeric sending operand (§2023:14.6.13.2 GR2).** The standard makes the
  RESULT OF THE REFERENCE undefined — "the result of the reference is undefined and an EC-DATA-INCOMPATIBLE
  exception condition is set to exist" — so what happens to the value is an implementor determination.
  Wise Owl COBOL: **under EC-DATA-INCOMPATIBLE checking the exception is fatal at the SENDING READ** (a USE declarative
  may RESUME, in which case the raising statement is abandoned and every receiver it had not yet stored is
  unchanged); **with checking off the content decodes DETERMINISTICALLY** — a zoned position that is not a digit
  contributes no digit and an all-non-digit image is zero, a packed nibble above 9 contributes none, a binary
  window is read as its two's-complement value — never arbitrary content and never a trap. **One reference is not
  undefined: identifier-1 of a GO TO … DEPENDING.** §2023:14.9.17.4 GR2 (§2002:14.8.16.3 GR2 and §2014:14.9.16.3 GR2 the
  same) says of content that is not numeric "If checking for EC-DATA-INCOMPATIBLE is not enabled … then no transfer
  occurs and control passes to the next statement", so `1 `, ` 1`, `1A` and `-1` in a PIC 9(2) selector select no
  procedure-name, whatever digits they hold. §1985:VI.6.15.4 GR3 has no such sentence and §1985:VI.6.4.7 leaves the result
  undefined; Wise Owl COBOL takes the later editions' result there too. <!-- maintainers: Pinned by `pb8100_go_to_depending_not_numeric`
  and `pb8100_go_to_depending_not_numeric_85`. --> Only an elementary numeric item
  whose storage is characters (a REDEFINES view, or an item under a group used as a whole operand —
  §2023:14.9.25.4 GR4 fills such a group "without consideration for the individual elementary or group items") can hold such
  content at all; an item held as a native .NET number can only hold digits, so `IS NUMERIC` on one is the constant true
  (§2023:8.8.4.4.4 GR3n.1). The test itself is the standard's own — "would evaluate to false in a numeric class
  condition" — evaluated over the item's byte representation: n)1.a's digits-plus-declared-sign for DISPLAY,
  n)1.c's "valid representation for the usage" for packed (decimal nibbles, and a sign nibble where the usage
  reserves one), and n)1.c's picture-range half for binary, where a `COMP-5` / `BINARY-*` item's range is its
  CONTAINER rather than a picture (§2023:13.18.60.4 GR12 — "the implementor may allow a wider range" — for `BINARY-*`, A.1 item 208 for `COMP-5`). For a
  CORRESPONDING statement the condition is deferred and set once after every implied statement completes, as
  §2023:14.7.6's last paragraph requires. <!-- maintainers: Pinned by `conformance:cases/14.6.13.2-Incompatible-data/pb230_incompatible_sending_sweep`,
  `conformance:cases/14.9.2-ADD/pb230_incompatible_corresponding` and `conformance:cases/_unassigned/pb230_class_numeric_image`. -->
