      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_7-2
      *> rules: [2002-GR-8.8.4.1.1.7-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.7 GR2 (Relation conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-SHORT PIC 1(2) VALUE B"10".
       01 B-LONG  PIC 1(4) VALUE B"1000".
       01 B-LONG2 PIC 1(4) VALUE B"1001".
       PROCEDURE DIVISION.
           IF B-SHORT = B-LONG
               DISPLAY "EQUAL-1"
           ELSE
               DISPLAY "UNEQUAL-1"
           END-IF
           IF B-SHORT = B-LONG2
               DISPLAY "EQUAL-2"
           ELSE
               DISPLAY "UNEQUAL-2"
           END-IF
           IF B-LONG2 = B-SHORT
               DISPLAY "EQUAL-3"
           ELSE
               DISPLAY "UNEQUAL-3"
           END-IF
           STOP RUN.
