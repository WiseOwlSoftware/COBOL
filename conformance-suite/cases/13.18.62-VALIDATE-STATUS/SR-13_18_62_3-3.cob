      *>--- conformance-case
      *> id: SR-13_18_62_3-3
      *> rules: [SR-13.18.62.3-3, 2014-SR-13.18.62.2-3, DOC-A.4.14-6,
      *>    2014-DOC-A.4.13-6]
      *> accept: {from: 2014}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR3 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.62.4 GR3b) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 AMT PIC 9(3).
       01 STATS.
          05 N PIC 9 VALUE 2.
          05 STAT-OK PIC X
             VALIDATE-STATUS IS "Y" WHEN NO ERROR ON FORMAT FOR AMT.
          05 T PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE "123" TO REC
           MOVE "-" TO STAT-OK
           VALIDATE REC
           DISPLAY "OK " STAT-OK
           STOP RUN.
