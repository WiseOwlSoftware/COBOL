      *>--- conformance-case
      *> id: table-value-dynamic-second-higher-level
      *> rules: [SR-13.18.63.3-23, 2014-SR-13.18.63.2-20]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: table-value-dynamic-second-higher-level-ok
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR23 and §2014:13.18.63.2 SR20: "If the TO
      *> phrase is specified and an OCCURS clause with a DYNAMIC phrase
      *> but no TO phrase is specified in the same entry or in any
      *> superordinate entry, the values of subscript-1 and subscript-2
      *> corresponding to all levels higher than that of the OCCURS
      *> clause, if applicable, shall be equal".
      *> The outermost subscripts are equal, 1 and 1; those of the
      *> second level are 1 and 2. A compiler that compares the
      *> outermost level only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VH1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  H1 OCCURS 2.
               10  R1 OCCURS 2.
<<     15 T1 PIC X OCCURS DYNAMIC VALUE "A" FROM (1 1 1) TO (1 2 3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T1 (1 1 1) T1 (1 1 3).
           STOP RUN.
