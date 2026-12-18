      *>--- conformance-case
      *> id: 2002-GR-10-p1
      *> rules: [2002-GR-10-p1]
      *> accept: [2002]
      *> files: [SCGDATA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10 p1 (Structured compilation group). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCGTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY SCGDATA.
       PROCEDURE DIVISION.
       MAIN-PARA.
       REPLACE ==MSG-TOKEN== BY =="REPLACED"==.
           DISPLAY MSG-TOKEN.
       REPLACE OFF.
           DISPLAY WS-ITEM.
           STOP RUN.
