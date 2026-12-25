      *>--- conformance-case
      *> id: 2002-RV-15_51_3-2
      *> rules: [2002-RV-15.51.3-2, 2014-RV-15.59.3-2, RV-15.63.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.51.3 RV2 (MIN function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINTIE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(3) VALUE "B  ".
       01 W-B PIC X(1) VALUE "B".
       PROCEDURE DIVISION.
           DISPLAY "[" FUNCTION MIN(W-A W-B) "]"
           DISPLAY "[" FUNCTION MIN(W-B W-A) "]"
           STOP RUN.
