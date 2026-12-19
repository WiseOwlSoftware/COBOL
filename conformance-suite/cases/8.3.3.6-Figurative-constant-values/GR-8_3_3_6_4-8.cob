      *>--- conformance-case
      *> id: GR-8_3_3_6_4-8
      *> rules: [GR-8.3.3.6.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.6.4 GR8 (Figurative constant values). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3).
       01 V PIC X(3).
       PROCEDURE DIVISION.
           MOVE QUOTES TO W
           DISPLAY W
           DISPLAY "A" QUOTE "B"
           MOVE "A" TO V
           MOVE QUOTE TO V(2:1)
           MOVE "B" TO V(3:1)
           IF V = "A""B"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
