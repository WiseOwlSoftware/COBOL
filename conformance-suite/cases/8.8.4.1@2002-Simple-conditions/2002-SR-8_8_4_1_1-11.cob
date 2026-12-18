      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1-11
      *> rules: [2002-SR-8.8.4.1.1-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1 SR11 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MONEY-T TYPEDEF STRONG.
           05  AMT PIC 9(5).
       01  A TYPE MONEY-T.
       01  B TYPE MONEY-T.
       PROCEDURE DIVISION.
           MOVE 123 TO AMT OF A
           MOVE 123 TO AMT OF B
           IF A = B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE 124 TO AMT OF B
           IF A < B
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           IF A NOT = B
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
