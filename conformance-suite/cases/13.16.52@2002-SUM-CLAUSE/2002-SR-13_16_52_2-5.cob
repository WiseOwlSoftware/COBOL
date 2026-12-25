      *>--- conformance-case
      *> id: 2002-SR-13_16_52_2-5
      *> rules: [2002-SR-13.16.52.2-5, 2014-SR-13.18.54.2-6,
      *>    SR-13.18.54.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_16_52_2-5-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.2 SR5: "If the addend is
      *> arithmetic-expression-1, any identifiers it contains may
      *> reference entries in any section of the data division other
      *> than the report section" (§2014:13.18.54.2 SR6 and
      *> §2023:13.18.54.3 SR6 likewise). The expression names DET-A, an
      *> entry of the report section. Fails if the program is accepted
      *> with no diagnostic at the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMEXPF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMEXPF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9(3) VALUE 5.
       01  WS-B PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  DET-A COLUMN 1 PIC 9(3) SOURCE WS-A.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
<<         05  COLUMN 1 PIC 9(5) SUM WS-A + DET-A.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "OK"
           STOP RUN.
