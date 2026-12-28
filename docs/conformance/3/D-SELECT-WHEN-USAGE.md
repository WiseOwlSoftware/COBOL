- **D-SELECT-WHEN-USAGE — when two conditional variables of SELECT WHEN clauses have "the same usage" and "the same size"
  (§2023:13.18.51.3 SR4; §2014:13.18.51.2 SR4; §2002:13.16.49.2 SR4)**: the rule compares three things of the conditional variables of
  one file's condition-names: the position in the record, the usage and the size. It does not name class, category, sign, scale, or
  whether the item is a group. **Position** is the byte of the record, and for an item of usage bit the bit as well. **Usage**: a group
  has one: an alphanumeric group "is treated as though it had a usage of display" (§2023:8.5.2.1), a national group is an item of usage
  national and a bit group an item of usage bit (§2023:13.18.29.4 GR1b, GR2b). The rule does not say whether two USAGE phrases that one
  implementation represents alike are one usage, so Wise Owl COBOL decides: **COMPUTATIONAL and BINARY are two usages** (they are two
  phrases of the USAGE clause, and which representation COMPUTATIONAL has is the implementor's choice, A.1), so a pair of them is
  refused (COBOL7343); **BINARY-LONG SIGNED and BINARY-LONG UNSIGNED are one usage**, since SIGNED and UNSIGNED are phrases within it,
  so a pair of them is accepted. The same holds for BINARY-CHAR, BINARY-SHORT and BINARY-DOUBLE. **Size** is the number of bits of an
  item of usage bit and the storage the item occupies for every other usage, a separate sign included, so `PIC 9(3) COMP` and
  `PIC 9(4) COMP` (two bytes each) are of one size. <!-- maintainers: Implemented at `ResolveRecordFormatPass.cs#ShapeOf`, pinned by
  `conformance:wiseowl/cases/13.18.51-SELECT-WHEN-clause/pb7870_select_when_usage_determination` and
  `conformance:wiseowl/cases/13.18.51-SELECT-WHEN-clause/pb7870-select-when-comp-binary`. -->
