      *>--- conformance-case
      *> id: content-entry-group-and-subordinate
      *> rules: [SR-13.18.63.3-36]
      *> flag: {kind: syntax, at: {from: 2023},
      *>    why: "the VALUE clauses of the group and of the item below it are written in the record"}
      *> control: content-entry-group-and-subordinate-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR36, for format 5: "Syntax rules 10, 11, 13,
      *> 17, 26, 27, 28, 29, 30, and 31 above apply." SR13: "If the VALUE
      *> clause is specified at the group level, literal-1 shall be of the
      *> same category as the group item or shall be a figurative constant
      *> that is permitted in a MOVE statement to a receiving item of that
      *> category. The VALUE clause shall not be specified at subordinate
      *> levels within this group." SR24, for format 3, does not list SR13.
      *> The group G has a content-validation entry, and the marked entry
      *> below X is another one, at a subordinate level. Every literal is
      *> of the category of its item. Fails if a compiler applies the
      *> second sentence of SR13 to an initial value only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CEVGSB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           88  VALUE "ABCD" IS INVALID.
           05  X PIC X(2) VALUE "CD".
<<             88  VALUE "AB" IS INVALID.
           05  Y PIC X(2) VALUE "EF".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X "/" Y
           STOP RUN.
