      *>--- conformance-case
      *> id: GR-13_18_1_4-3
      *> rules: [GR-13.18.1.4-3, GR-8.5.1.6.3-p1, 2014-GR-13.18.1.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.1.4 GR3 (ALIGNED clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.5.1.6.3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A  PIC 1(3) USAGE BIT VALUE B"101".
           05  B  PIC 1(5) USAGE BIT VALUE B"01101".
           05  C  PIC 1(2) USAGE BIT VALUE B"10".
       01  G2 REDEFINES G.
           05  ALL10 PIC 1(10) USAGE BIT.
       PROCEDURE DIVISION.
           IF ALL10 = B"1010110110"
               DISPLAY "PACKED"
           ELSE
               DISPLAY "NOT PACKED"
           END-IF
           MOVE B"11111" TO B
           IF ALL10 = B"1011111110"
               DISPLAY "PACKED"
           ELSE
               DISPLAY "NOT PACKED"
           END-IF
           STOP RUN.
