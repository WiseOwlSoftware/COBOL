      *>--- conformance-case
      *> id: 2002-SR-8_7_5_2-3
      *> rules: [2002-SR-8.7.5.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.5.2 SR3 (Relational operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 5.
       01  P1 USAGE POINTER.
       01  P2 USAGE POINTER.
       01  P3 USAGE POINTER.
       PROCEDURE DIVISION.
           SET P1 TO NULL
           SET P2 TO ADDRESS OF X
           SET P3 TO ADDRESS OF X
           IF P1 = NULL
               DISPLAY "P1 NULL"
           ELSE
               DISPLAY "P1 NOT NULL"
           END-IF
           IF P2 IS NOT EQUAL TO NULL
               DISPLAY "P2 NOT NULL"
           ELSE
               DISPLAY "P2 NULL"
           END-IF
           IF P2 IS EQUAL TO P3
               DISPLAY "P2 EQ P3"
           ELSE
               DISPLAY "P2 NE P3"
           END-IF
           STOP RUN.
