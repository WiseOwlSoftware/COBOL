      *>--- conformance-case
      *> id: GR-14_9_12_4-4
      *> rules: [GR-14.9.12.4-4, 2014-FMT-14.9.11.1,
      *>    2014-GR-14.9.11.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.12.4 GR4 (DIVIDE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 4.
       01 B PIC 99 VALUE 20.
       01 I PIC 9 VALUE 4.
       01 D PIC 9 VALUE 2.
       01 TB.
          05 T PIC 99 OCCURS 4 TIMES.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       01  I-E PIC X.
       01  T-E1 PIC Z9.
       01  T-E2 PIC Z9.
       PROCEDURE DIVISION.
           MOVE 10 TO T(1)
           MOVE 40 TO T(2)
           MOVE 30 TO T(3)
           MOVE 80 TO T(4)
           DIVIDE A INTO A B
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY "A=" A-E " B=" B-E
           DIVIDE D INTO I T(I)
           MOVE I TO I-E
           MOVE T (2) TO T-E1
           MOVE T (4) TO T-E2
           DISPLAY "I=" I-E " T2=" T-E1 " T4=" T-E2
           STOP RUN.
