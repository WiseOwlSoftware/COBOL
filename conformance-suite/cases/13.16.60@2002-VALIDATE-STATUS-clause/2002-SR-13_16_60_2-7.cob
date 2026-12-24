      *>--- conformance-case
      *> id: 2002-SR-13_16_60_2-7
      *> rules: [2002-SR-13.16.60.2-7, 2014-SR-13.18.62.2-8]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.2 SR7 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSGLOB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC GLOBAL.
          05 IN-DATA PIC 9(3).
       01 STAT-REC GLOBAL.
          05 ST PIC X VALIDATE-STATUS IS "E" WHEN ERROR
                FOR IN-DATA.
       PROCEDURE DIVISION.
           MOVE "ABC" TO REC (1:3)
           MOVE "N" TO ST
           VALIDATE REC
           DISPLAY ST
           STOP RUN.
       END PROGRAM VSGLOB.
