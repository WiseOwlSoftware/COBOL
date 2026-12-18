      *>--- conformance-case
      *> id: 2002-GR-7-p1
      *> rules: [2002-GR-7-p1]
      *> accept: [2002]
      *> files: [CDFREC.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 p1 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CDFREC REPLACING ==WS-OLD== BY ==WS-ITEM==.
       PROCEDURE DIVISION.
       REPLACE ==MSG-A== BY =="COPIED"==.
           MOVE MSG-A TO WS-ITEM
           DISPLAY WS-ITEM
       REPLACE OFF.
       >>DEFINE CDFVAL AS 2
       >>IF CDFVAL = 2
           DISPLAY "IF-TRUE"
       >>ELSE
           DISPLAY "IF-FALSE"
       >>END-IF
           STOP RUN.
