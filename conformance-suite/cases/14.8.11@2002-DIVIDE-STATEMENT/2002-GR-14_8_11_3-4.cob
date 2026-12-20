      *>--- conformance-case
      *> id: 2002-GR-14_8_11_3-4
      *> rules: [2002-GR-14.8.11.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.11.3 GR4 (DIVIDE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 4.
       01 TBL-V PIC X(8) VALUE "10203040".
       01 TBL REDEFINES TBL-V.
          05 A PIC 99 OCCURS 4 TIMES.
       01  I-E PIC X.
       01  A-E1 PIC Z9.
       01  A-E2 PIC Z9.
       PROCEDURE DIVISION.
           DIVIDE 2 INTO I A(I).
           MOVE I TO I-E
           DISPLAY I-E.
           MOVE A (2) TO A-E1
           DISPLAY A-E1.
           MOVE A (4) TO A-E2
           DISPLAY A-E2.
           STOP RUN.
