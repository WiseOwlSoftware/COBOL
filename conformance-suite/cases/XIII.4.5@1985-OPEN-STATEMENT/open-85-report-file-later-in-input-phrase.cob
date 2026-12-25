      *>--- conformance-case
      *> id: open-85-report-file-later-in-input-phrase
      *> rules: [1985-SR-XIII.4.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: open-85-report-file-later-in-input-phrase-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.5.3 SR1: "The OPEN statement for a report file
      *> must contain only the OUTPUT phrase or the EXTEND phrase." The
      *> report file is the second file of the second phrase, INPUT;
      *> the ordinary files F1 and F2 before it may be opened so. A
      *> compiler that checks the first file of the statement or of
      *> each phrase, or the first phrase only, accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610O1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M610O1A.DAT".
           SELECT F2 ASSIGN TO "M610O1B.DAT".
           SELECT RPT-FILE ASSIGN TO "M610O1R.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       FD  F2.
       01  F2-REC PIC X(4).
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F2.
           CLOSE F2.
<<         OPEN OUTPUT F1 INPUT F2 RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE F1 F2 RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
