      *>--- conformance-case
      *> id: open-85-report-file-i-o
      *> rules: [1985-SR-XIII.4.5.3-1, 1985-SR-XIII.3.2.3-5,
      *>    1985-SR-XIII.3.3.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: open-85-report-file-i-o-ok
      *> requires: [A.3-32, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.5.3 SR1: the OPEN statement for a report file
      *> shall contain only the OUTPUT or the EXTEND phrase. This one
      *> writes I-O. The control writes OUTPUT. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWOPIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWOPIO.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X VALUE "X".
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
<<         OPEN I-O RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
