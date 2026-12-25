      *>--- conformance-case
      *> id: pb5079-reset-own-control
      *> rules: [SR-13.18.54.3-8, 2014-SR-13.18.54.2-8,
      *>    2002-SR-13.16.52.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5079-reset-higher-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR8: "Data-name-3 may be qualified and
      *> reference-modified. Data-name-3 or FINAL shall be an operand of
      *> the CONTROL clause of the current report description. If
      *> data-name-3 is reference-modified, leftmost-position and length
      *> shall be integer literals. If the current report group is a
      *> control footing, its level of control shall be a lower level than
      *> that of data-name-3." (§2002:13.16.52.2 SR7 and §2014:13.18.54.2
      *> SR8 say the same.)
      *> This leg: the RESET operand is the level of control of the footing
      *> that holds the SUM clause, so the footing is not at a lower level.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079OR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079OR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A   PIC X VALUE "A".
       01  WS-B   PIC X VALUE "B".
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL WS-A WS-B.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-A LINE NUMBER IS PLUS 1.
<<         05  COLUMN NUMBER IS 1 PIC 9(5) SUM WS-AMT RESET ON WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
