      *>--- conformance-case
      *> id: GR-8_8_4_2_12-p3
      *> rules: [GR-8.8.4.2.12-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The program collating sequence is STANDARD-1, so the order of the
      *> characters is not the implementor's.
      *> §2023:8.8.4.2.12. Strongly-typed groups compare element by element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRFIRST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES. ALPHABET ASCII-ORDER IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 A PIC X(2).
          05 B PIC S9(3).
          05 C PIC X.
       01 G1 TYPE T.
       01 G2 TYPE T.
       PROCEDURE DIVISION.
           MOVE "AA" TO A OF G1 A OF G2
           MOVE -5 TO B OF G1
           MOVE 3 TO B OF G2
           MOVE "Z" TO C OF G1
           MOVE "A" TO C OF G2
           IF G1 < G2 DISPLAY "1 LESS" ELSE DISPLAY "1 NOT LESS".
           IF G1 > G2 DISPLAY "2 GREATER" ELSE DISPLAY "2 NOT GREATER".
           IF G2 >= G1 DISPLAY "3 GE" ELSE DISPLAY "3 LT".
           MOVE -5 TO B OF G2
           IF G1 > G2 DISPLAY "4 GREATER" ELSE DISPLAY "4 NOT GREATER".
           MOVE "Z" TO C OF G2
           IF G1 = G2 DISPLAY "5 EQUAL" ELSE DISPLAY "5 NOT EQUAL".
           IF G1 < G2 OR G1 > G2 DISPLAY "6 ORDERED"
              ELSE DISPLAY "6 NEITHER".
           STOP RUN.
