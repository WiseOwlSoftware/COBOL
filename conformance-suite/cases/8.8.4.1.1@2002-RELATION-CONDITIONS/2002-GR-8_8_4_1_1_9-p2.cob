      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_9-p2
      *> rules: [2002-GR-8.8.4.1.1.9-p2, 2014-GR-8.8.4.1.1.9-p2,
      *>    2014-GR-8.8.4.1.1.9-p1, 2002-GR-8.8.4.1.1.9-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The program collating sequence is STANDARD-1, so the order of the
      *> characters is not the implementor's.
      *> §2002:8.8.4.1.1.9 p2 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELSTRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES. ALPHABET ASCII-ORDER IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF STRONG.
          05 N PIC S9 SIGN LEADING SEPARATE.
          05 C PIC X.
       01 G1 TYPE T-REC.
       01 G2 TYPE T-REC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -5 TO N OF G1
           MOVE "Z" TO C OF G1
           MOVE 3 TO N OF G2
           MOVE "A" TO C OF G2
           IF G2 > G1
               DISPLAY "G2 GREATER"
           ELSE
               DISPLAY "G2 NOT GREATER"
           END-IF
           MOVE -5 TO N OF G2
           MOVE "Z" TO C OF G2
           IF G1 = G2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE "B" TO C OF G1
           MOVE "A" TO C OF G2
           IF G1 > G2
               DISPLAY "G1 GREATER"
           ELSE
               DISPLAY "G1 NOT GREATER"
           END-IF
           STOP RUN.
