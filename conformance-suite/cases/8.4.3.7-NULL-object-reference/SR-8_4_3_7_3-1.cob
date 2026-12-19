      *>--- conformance-case
      *> id: SR-8_4_3_7_3-1
      *> rules: [SR-8.4.3.7.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.7.3 SR1 (NULL object reference). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF X
           IF P NOT = NULL
               DISPLAY "NOT NULL"
           ELSE
               DISPLAY "WRONG 1"
           END-IF
           SET P TO NULL
           IF P = NULL
               DISPLAY "IS NULL"
           ELSE
               DISPLAY "WRONG 2"
           END-IF
           STOP RUN.
