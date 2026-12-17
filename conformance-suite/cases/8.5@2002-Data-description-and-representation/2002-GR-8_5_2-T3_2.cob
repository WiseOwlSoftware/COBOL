      *>--- conformance-case
      *> id: 2002-GR-8_5_2-T3_2
      *> rules: [2002-GR-8.5.2-T3.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 Table 3 row 2 (Data description and
      *> representation). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9 USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE 5 TO E
           IF E = "  5   "
               DISPLAY "ALNUM"
           ELSE
               DISPLAY "OTHER"
           END-IF
           STOP RUN.
