      *>--- conformance-case
      *> id: 2002-GR-7_1-p6
      *> rules: [2002-GR-7.1-p6]
      *> accept: [2002]
      *> files: [TMDATA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1 p6 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMWIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY TMDATA.
       PROCEDURE DIVISION.
           REPLACE ==MSG-TEXT== BY ==WS-MSG==.
           DISPLAY MSG-TEXT.
           STOP RUN.
