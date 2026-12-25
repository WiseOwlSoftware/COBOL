      *>--- conformance-case
      *> id: 2002-SR-8_4_1_2_2-4
      *> rules: [2002-SR-8.4.1.2.2-4, 2014-SR-8.4.1.2.2-4,
      *>    SR-8.4.2.3.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_1_2_2-4-control
      *>---
      *> §2002:8.4.1.2.2 SR4 (Subscripts). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1961 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAB-A.
          05 ELEM-A PIC X OCCURS 3 TIMES INDEXED BY IX-A.
       01 TAB-B.
          05 ELEM-B PIC X OCCURS 3 TIMES INDEXED BY IX-B.
       PROCEDURE DIVISION.
           SET IX-A TO 1
           SET IX-B TO 1
<<         MOVE "X" TO ELEM-A (IX-B)
           DISPLAY ELEM-A (IX-A)
           STOP RUN.
