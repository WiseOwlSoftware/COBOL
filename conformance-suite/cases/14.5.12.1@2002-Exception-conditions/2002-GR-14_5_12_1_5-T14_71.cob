      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_71
      *> rules: [2002-GR-14.5.12.1.5-T14.71, 2014-GR-14.6.12.1.5-T14.82]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 71 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE 'N'.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RANGE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE.
       RANGE-PARA.
           MOVE 'Y' TO WS-FLAG.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           DISPLAY 'OK'.
           DISPLAY WS-FLAG.
           STOP RUN.
