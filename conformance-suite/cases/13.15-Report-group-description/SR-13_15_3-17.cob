      *>--- conformance-case
      *> id: SR-13_15_3-17
      *> rules: [SR-13.15.3-17, 2014-SR-13.15.2-17, 2002-SR-13.13.2-17]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR17 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text, §2023:13.15.3
      *> SR17) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPIND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO 'GRPIND.TXT'.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC X(3) VALUE 'AAA'.
       01  WS-N    PIC 9 VALUE 0.
       01  WS-FLAG PIC X VALUE 'Y'.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1
               PRESENT WHEN WS-FLAG = 'Y'.
           02 COLUMN 1 PIC X(3) SOURCE WS-KEY GROUP INDICATE.
           02 COLUMN 5 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 3
               GENERATE DET
           END-PERFORM
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY 'DONE'
           STOP RUN.
