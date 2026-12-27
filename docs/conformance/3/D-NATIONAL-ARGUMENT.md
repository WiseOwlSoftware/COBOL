- **D-NATIONAL-ARGUMENT — a national item and an alphanumeric item opposite each other in a CALL without a prototype (§2023:14.8.2.3.2 GR1, §2023:14.2.3 GR8)**: for a
  program called without a program-specifier and without NESTED, the two elementary items "shall be of the same length", and the standard names no unit for that length. **The length of an elementary item is
  counted in its own character positions**, as FUNCTION LENGTH counts it (§2023:15.50.4 RV2, RV3) and as §2023:14.8.2.3.2 GR2 c) matches a national item, so `PIC N(4)` is as long as `PIC X(4)`
  and not as `PIC X(8)`. The formal parameter then has the argument's positions one for one: a `PIC X(4)` parameter reads the four characters of a `PIC N(4)` argument, and
  a store into it changes the characters at those positions. A pair of other lengths does not conform: EC-PROGRAM-ARG-MISMATCH where it is checked, and unchecked the parameter shares the
  positions both have. Where either item is a group, §2023:14.8.2.2 SR1 counts bytes, a national character is two of them (UTF-16, high byte first), and the parameter lies over the bytes. **A program that passes a national
  item as a byte buffer describes the parameter, or the argument, as a group.** GnuCOBOL and IBM lay every parameter over the bytes, so a program from there with a `PIC X(8)` parameter for a
  `PIC N(4)` argument needs that change. With a program-specifier or NESTED the pair is refused at compile time, because the USAGE clauses differ (§2023:14.8.2.3.2 GR2). <!-- maintainers: Witness:
  `conformance:wiseowl/cases/14.8.2.3.2-Elementary-items-passed-by-reference/pb9854_national_argument_positions`. -->
