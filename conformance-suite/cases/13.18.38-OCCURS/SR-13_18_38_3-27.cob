      *>--- conformance-case
      *> id: SR-13_18_38_3-27
      *> rules: [SR-13.18.38.3-27, 2014-FMT-13.18.38.1,
      *>    2014-SR-13.18.38.2-27, 2002-SR-13.16.36.2-24]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR27 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.38.3 SR27) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODORPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "ODORPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N   PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "ABC".
           05 OCCURS 1 TO 3 TIMES DEPENDING ON WS-N.
              10 COLUMN PLUS 2 PIC X VALUE "*".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           MOVE 2 TO WS-N
           GENERATE DL
           MOVE 3 TO WS-N
           GENERATE DL
           TERMINATE RPT
           CLOSE RFILE
           DISPLAY "DONE"
           STOP RUN.
