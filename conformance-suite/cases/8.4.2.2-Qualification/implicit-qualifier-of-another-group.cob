      *>--- conformance-case
      *> id: implicit-qualifier-of-another-group
      *> rules: [SR-8.4.2.2.1-5, 2014-SR-8.4.1.1-5, 2002-SR-8.4.1.1-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: implicit-qualifier-of-another-group-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.1 SR5 (§2014:8.4.1.1 SR5, §2002:8.4.1.1 SR5)
      *> admits an unqualified data-name in a clause "whose subject is
      *> subordinate to the same group item as that data-name". T is
      *> subordinate to G3, which has no CNT; the two items of that name
      *> stand in G1 and G2. So the rule gives no implicit qualifier,
      *> and the reference is not unique.
      *> Fails if the marked entry is accepted: a compiler that takes
      *> the first or the nearest CNT for a name in a data description
      *> entry clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103QUA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 CNT PIC 9 VALUE 1.
       01 G2.
          05 CNT PIC 9 VALUE 2.
       01 G3.
<<        05 T PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       01 L PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (G3) TO L
           IF L = 2 DISPLAY "CNT OF G2" ELSE DISPLAY "WRONG" END-IF
           STOP RUN.
