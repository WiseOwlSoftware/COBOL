      *>--- conformance-case
      *> id: GR-8_3_3_6_4-10
      *> rules: [GR-8.3.3.6.4-10, GR-8.3.2.2.29-p1, GR-12.3.1-p1,
      *>    GR-8.3.3.6.1-p1, 2014-GR-8.3.1.2.5.3-9, GR-8.1.4-p1,
      *>    2014-GR-8.3.1.1.1.28-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.4 GR10 (Figurative constant values). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYMFIG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS "Q" "R" "S"
           SYMBOLIC CHARACTERS MY-R IS 2 IN MY-ALPHA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(3) VALUE SPACES.
       01 WS-Y PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE MY-R TO WS-X
           DISPLAY WS-X
           MOVE MY-R TO WS-Y
           DISPLAY WS-Y
           IF WS-Y = MY-R
               DISPLAY "ALL-R"
           ELSE
               DISPLAY "NOT-ALL-R"
           END-IF
           STOP RUN.
