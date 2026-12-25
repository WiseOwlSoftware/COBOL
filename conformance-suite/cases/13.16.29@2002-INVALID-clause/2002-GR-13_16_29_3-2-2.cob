      *>--- conformance-case
      *> id: 2002-GR-13_16_29_3-2-2
      *> rules: [2002-GR-13.16.29.3-2, 2014-GR-13.18.31.3-2,
      *>    2002-GR-14.8.46.3-4, 2002-GR-14.8.46.3-6]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.29.3 GR2 (INVALID clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVGR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG PIC X VALUE "Y".
       01 REC.
          05 AMT PIC 99 INVALID WHEN FLAG = "Y".
          05 AMT-X REDEFINES AMT PIC XX.
       01 STAT.
          05 ST-REL PIC X VALIDATE-STATUS IS "R"
                WHEN ERROR ON RELATION FOR AMT.
          05 ST-FMT PIC X VALIDATE-STATUS IS "F"
                WHEN ERROR ON FORMAT FOR AMT.
       PROCEDURE DIVISION.
           MOVE 75 TO AMT
           MOVE "-" TO ST-REL ST-FMT
           VALIDATE REC
           DISPLAY "1[" ST-REL "][" ST-FMT "]"
           MOVE "AB" TO AMT-X
           MOVE "-" TO ST-REL ST-FMT
           VALIDATE REC
           DISPLAY "2[" ST-REL "][" ST-FMT "]"
           STOP RUN.
