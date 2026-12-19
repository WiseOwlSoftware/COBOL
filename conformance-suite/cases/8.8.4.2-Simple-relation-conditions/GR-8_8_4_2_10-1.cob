      *>--- conformance-case
      *> id: GR-8_8_4_2_10-1
      *> rules: [GR-8.8.4.2.10-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.10 GR1 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC N(2).
       01 WB PIC N(2).
       01 WC PIC N(2).
       01 WD PIC N(2).
       01 WE PIC N(2).
       01 F1 PIC X.
       01 F2 PIC X.
       01 F3 PIC X.
       01 F4 PIC X.
       PROCEDURE DIVISION.
           MOVE N"PQ" TO WA
           MOVE N"QP" TO WB
           MOVE N"PP" TO WC
           MOVE N"QQ" TO WD
           MOVE N"PQ" TO WE
           IF WA > WB
              MOVE "Y" TO F1
           ELSE
              MOVE "N" TO F1
           END-IF
           IF WC > WD
              MOVE "Y" TO F2
           ELSE
              MOVE "N" TO F2
           END-IF
           IF WA > WD
              MOVE "Y" TO F3
           ELSE
              MOVE "N" TO F3
           END-IF
           IF WB > WC
              MOVE "Y" TO F4
           ELSE
              MOVE "N" TO F4
           END-IF
           IF F1 = F2 AND F1 = F3
              DISPLAY "R1 SAME"
           ELSE
              DISPLAY "R1 DIFFERENT"
           END-IF
           IF F4 NOT = F1
              DISPLAY "R2 OPPOSITE"
           ELSE
              DISPLAY "R2 NOT OPPOSITE"
           END-IF
           IF WA = WE
              DISPLAY "R3 EQUAL"
           ELSE
              DISPLAY "R3 NOT EQUAL"
           END-IF
           IF WA NOT = WB
              DISPLAY "R4 UNEQUAL"
           ELSE
              DISPLAY "R4 EQUAL"
           END-IF
           STOP RUN.
