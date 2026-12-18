      *>--- conformance-case
      *> id: 2002-GR-13_16_29_3-2
      *> rules: [2002-GR-13.16.29.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.29.3 GR2 (INVALID clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 AMT PIC 99 INVALID WHEN AMT > 50.
       01 STAT.
          05 ST-ERR PIC X VALIDATE-STATUS IS "E"
                WHEN ERROR ON CONTENT FOR AMT.
          05 ST-OK PIC X VALIDATE-STATUS IS "N"
                WHEN NO ERROR ON CONTENT FOR AMT.
       PROCEDURE DIVISION.
           MOVE 75 TO AMT
           MOVE "-" TO ST-ERR ST-OK
           VALIDATE REC
           DISPLAY ST-ERR
           MOVE 20 TO AMT
           MOVE "-" TO ST-ERR ST-OK
           VALIDATE REC
           DISPLAY ST-OK
           STOP RUN.
