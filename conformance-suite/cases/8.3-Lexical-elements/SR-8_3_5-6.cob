      *>--- conformance-case
      *> id: SR-8_3_5-6
      *> rules: [SR-8.3.5-6, 2014-SR-8.3.2-5, 2014-SR-8.3.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.5 SR6 (Lexical elements). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTDELIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 99 VALUE 0.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       REPLACE ==MSG-ONE== BY =="REPLACED"==;
               ==LIT-NUM== BY ==42==.
           DISPLAY MSG-ONE
           MOVE LIT-NUM TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
