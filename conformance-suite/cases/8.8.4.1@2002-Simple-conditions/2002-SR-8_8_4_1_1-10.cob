      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1-10
      *> rules: [2002-SR-8.8.4.1.1-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1 SR10 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
           SET P1 TO NULL
           SET P2 TO NULL
           IF P1 = P2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           SET P1 TO ADDRESS OF X
           IF P1 NOT = P2
               DISPLAY "DIFFERENT"
           ELSE
               DISPLAY "SAME"
           END-IF
           STOP RUN.
