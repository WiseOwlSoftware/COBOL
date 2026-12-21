      *>--- conformance-case
      *> id: 2002-GR-8_5_2-T3_3-2
      *> rules: [2002-GR-8.5.2-T3.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 Table 3 row 3 (Data description and
      *> representation). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1010".
       01 B PIC 1(4) USAGE BIT VALUE B"1010".
       01 C PIC 1(2) USAGE BIT VALUE B"10".
       01 D PIC 1(4) USAGE BIT VALUE B"1000".
       PROCEDURE DIVISION.
           IF A = B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           IF C = D
               DISPLAY "PADDED EQUAL"
           ELSE
               DISPLAY "PADDED UNEQUAL"
           END-IF
           STOP RUN.
