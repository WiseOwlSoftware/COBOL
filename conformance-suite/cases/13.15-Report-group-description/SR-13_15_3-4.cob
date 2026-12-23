      *>--- conformance-case
      *> id: SR-13_15_3-4
      *> rules: [SR-13.15.3-4, 2014-FMT-13.18.53.1, 2014-SR-13.15.2-4]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR4 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text, §2023:13.15.3
      *> SR4) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLVL1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RDLVL1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC X(5) SOURCE IS WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "RD FOLLOWED BY 01 OK"
           STOP RUN.
