      *>--- conformance-case
      *> id: 2002-GR-7_1_1_1-p1
      *> rules: [2002-GR-7.1.1.1-p1]
      *> accept: [2002]
      *> files: [WSREC.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.1.1 p1 (Text manipulation elements). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMCOPY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY WSREC.
       PROCEDURE DIVISION.
       REPLACE ==MSG-ONE== BY =="REPLACED"==.
       MAIN-PARA.
           DISPLAY MSG-ONE
           DISPLAY WS-TEXT
           STOP RUN.
       END PROGRAM TMCOPY.
