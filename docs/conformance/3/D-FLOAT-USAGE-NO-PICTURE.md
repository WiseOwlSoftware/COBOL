- **D-FLOAT-USAGE-NO-PICTURE — FLOAT-BINARY and FLOAT-DECIMAL items have no PICTURE clause.** This entry speaks for COBOL-2014
  and COBOL-2023. §2023:13.16.3 SR8 lists the usages that take no PICTURE clause and requires the clause for every other
  elementary item. FLOAT-BINARY-32, FLOAT-BINARY-64, FLOAT-BINARY-128, FLOAT-DECIMAL-16 and FLOAT-DECIMAL-34 are not in the
  list, so by the letter they need one, but no rule says what a picture would mean for them, and §2023:8.5.2.12 makes an item
  numeric by one of these usages alone. Wise Owl COBOL treats them as FLOAT-SHORT and FLOAT-LONG, which are in the list: an
  item is described by its usage alone, and a PICTURE clause beside it is refused (COBOL1521). Section 2 says which of the
  five usages are supported.
  <!--maintainers: Pinned by `conformance:wiseowl/cases/13.16-Data-description/picture-on-float-binary` and the accepted items
  of   `conformance:cases/11.9.8-FLOAT-BINARY`. -->
