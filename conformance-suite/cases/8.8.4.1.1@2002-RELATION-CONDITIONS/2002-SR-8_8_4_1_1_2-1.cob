      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1_2-1
      *> rules: [2002-SR-8.8.4.1.1.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The program collating sequence is STANDARD-1, so the order of the
      *> characters is not the implementor's.
      *> §2002:8.8.4.1.1.2 SR1 (Relation conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELSTG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES. ALPHABET ASCII-ORDER IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT TYPEDEF STRONG.
          05 PX PIC X(3).
          05 PN PIC 9(2).
       01 A TYPE PT.
       01 B TYPE PT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO PX OF A
           MOVE 1 TO PN OF A
           MOVE "ABC" TO PX OF B
           MOVE 1 TO PN OF B
           IF A = B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE "ABD" TO PX OF B
           IF A < B
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           IF A NOT = B
               DISPLAY "UNEQUAL"
           ELSE
               DISPLAY "SAME"
           END-IF
           MOVE A TO B
           IF B = A
               DISPLAY "EQUAL AGAIN"
           ELSE
               DISPLAY "NOT EQUAL AGAIN"
           END-IF
           STOP RUN.
