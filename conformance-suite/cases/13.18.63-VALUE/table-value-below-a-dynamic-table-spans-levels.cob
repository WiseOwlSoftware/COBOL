      *>--- conformance-case
      *> id: table-value-below-a-dynamic-table-spans-levels
      *> rules: [SR-13.18.63.3-23, 2014-SR-13.18.63.2-20]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: table-value-below-a-dynamic-table-spans-levels-ok
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR23: "If the TO phrase is specified and an
      *> OCCURS clause with a DYNAMIC phrase but no TO phrase is
      *> specified in the same entry or in any superordinate entry, the
      *> values of subscript-1 and subscript-2 corresponding to all
      *> levels higher than that of the OCCURS clause, if applicable,
      *> shall be equal" (§2014:13.18.63.2 SR20 likewise). The clause
      *> with the DYNAMIC phrase is in the entry of T, superordinate to
      *> the entry of X; for G, the level above T, subscript-1 is 1 and
      *> subscript-2 is 2. Fails if the program is accepted with no
      *> diagnostic at the marked entry, as by a compiler that looks
      *> for the phrase in the entry of X alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNSPANF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GG.
          05 G OCCURS 2.
             10 T OCCURS DYNAMIC CAPACITY IN C1.
<<              15 X PIC X VALUE "A" FROM (1 1) TO (2 3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X (1 1)
           STOP RUN.
