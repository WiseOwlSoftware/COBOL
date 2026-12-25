      *>--- conformance-case
      *> id: GR-8_8_4_2_10-2
      *> rules: [GR-8.8.4.2.10-2, 2014-GR-8.8.4.1.1.8.1-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.10 GR2 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SHORT PIC N(2) VALUE N"AB".
       01 WS-LONG  PIC N(5) VALUE N"AB".
       01 WS-DIFF  PIC N(5) VALUE N"ABC".
       PROCEDURE DIVISION.
           IF WS-SHORT = WS-LONG
              DISPLAY "EQUAL-1"
           ELSE
              DISPLAY "NOT-EQUAL-1"
           END-IF
           IF WS-SHORT = WS-DIFF
              DISPLAY "EQUAL-2"
           ELSE
              DISPLAY "NOT-EQUAL-2"
           END-IF
           IF N"AB" = WS-LONG
              DISPLAY "EQUAL-3"
           ELSE
              DISPLAY "NOT-EQUAL-3"
           END-IF
      *> The shorter operand on the right of the relation. A compiler
      *> that extends the left one alone, or cuts it, fails.
           IF WS-LONG = WS-SHORT
              DISPLAY "EQUAL-4"
           ELSE
              DISPLAY "NOT-EQUAL-4"
           END-IF
           IF WS-DIFF = WS-SHORT
              DISPLAY "EQUAL-5"
           ELSE
              DISPLAY "NOT-EQUAL-5"
           END-IF
           STOP RUN.
