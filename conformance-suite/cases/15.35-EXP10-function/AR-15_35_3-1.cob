      *>--- conformance-case
      *> id: AR-15_35_3-1
      *> rules: [AR-15.35.3-1, RV-15.35.1-p1, RV-15.6-T21.29,
      *>    2014-AR-15.32.2-1, 2014-RV-15.32.3-1, RV-15.35.4-1,
      *>    2014-RV-15.32-p1, 2014-RV-15.6-T22.26]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.35.3 AR1 (EXP10 function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG1 PIC 9 VALUE 3.
       01 RES  PIC 9(4).
       01  RES-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE RES ROUNDED = FUNCTION EXP10(ARG1)
           MOVE RES TO RES-E
           DISPLAY RES-E
           COMPUTE RES ROUNDED = FUNCTION EXP10(2)
           MOVE RES TO RES-E
           DISPLAY RES-E
           STOP RUN.
