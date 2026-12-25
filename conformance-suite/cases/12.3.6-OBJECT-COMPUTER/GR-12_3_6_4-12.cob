      *>--- conformance-case
      *> id: GR-12_3_6_4-12
      *> rules: [GR-12.3.6.4-12, GR-8.8.4.2.7-p1, GR-8.8.4.2.7-p2,
      *>    GR-8.8.4.2.7-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:12.3.6.4 GR12 (OBJECT-COMPUTER paragraph). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS MYSEQ.
       SPECIAL-NAMES.
           ALPHABET MYSEQ IS "Z" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1 PIC X VALUE "Z".
       01 X2 PIC X VALUE "A".
       01 X3 PIC X VALUE "M".
       PROCEDURE DIVISION.
           IF X1 < X2
               DISPLAY "Z<A"
           ELSE
               DISPLAY "Z>=A"
           END-IF
           IF X2 < X3
               DISPLAY "A<M"
           ELSE
               DISPLAY "A>=M"
           END-IF
           IF X1 < X3
               DISPLAY "Z<M"
           ELSE
               DISPLAY "Z>=M"
           END-IF
           STOP RUN.
