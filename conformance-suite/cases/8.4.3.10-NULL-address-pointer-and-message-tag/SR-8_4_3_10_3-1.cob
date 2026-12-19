      *>--- conformance-case
      *> id: SR-8_4_3_10_3-1
      *> rules: [SR-8.4.3.10.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.10.3 SR1 (NULL address pointer and message tag
      *> content). An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF X
           IF P = NULL
              DISPLAY "NULL1"
           ELSE
              DISPLAY "NOT NULL1"
           END-IF
           SET P TO NULL
           IF P = NULL
              DISPLAY "NULL2"
           ELSE
              DISPLAY "NOT NULL2"
           END-IF
           IF NULL NOT = P
              DISPLAY "NOT NULL3"
           ELSE
              DISPLAY "NULL3"
           END-IF
           STOP RUN.
