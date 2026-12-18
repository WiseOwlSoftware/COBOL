      *>--- conformance-case
      *> id: 2002-SR-8_8_4_2_4_2-3-legal
      *> rules: [2002-SR-8.8.4.2.4.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.2.4.2 SR3 (Abbreviated combined relation
      *> conditions). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABBRNOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           IF A = 1 OR NOT > 5
               DISPLAY "T1"
           ELSE
               DISPLAY "F1"
           END-IF
           IF A > 1 AND IS NOT = 3
               DISPLAY "T2"
           ELSE
               DISPLAY "F2"
           END-IF
           MOVE 7 TO A
           IF A = 1 OR NOT > 5
               DISPLAY "T3"
           ELSE
               DISPLAY "F3"
           END-IF
           IF A > 1 AND IS NOT = 3
               DISPLAY "T4"
           ELSE
               DISPLAY "F4"
           END-IF
           STOP RUN.
