      *>--- conformance-case
      *> id: renames-dynamic-length-item-alone
      *> rules: [SR-13.18.45.3-8, 2014-SR-13.18.45.2-8]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: renames-dynamic-length-item-alone-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR8: "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified," shall be
      *> "a variable-length data item" (§2014:13.18.45.2 SR8 says the
      *> same). The entry has no THROUGH phrase, and data-name-2 itself
      *> is an item of dynamic length. Fails if the compiler checks
      *> only a range written with THROUGH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10RDL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(2) VALUE "AB".
           05  D PIC X DYNAMIC LENGTH.
<<     66  X1 RENAMES D.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A
           STOP RUN.
