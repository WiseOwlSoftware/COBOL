      *>--- conformance-case
      *> id: before-reporting-adds-to-control
      *> rules: [SR-14.9.49.3-11, 2014-SR-14.9.45.2-11,
      *>     2002-SR-14.8.45.2-11, 1985-SR-XIII.4.9.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: use-before-reporting-refusal-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR11 (§1985:XIII.4.9.3 SR4): "A USE BEFORE
      *> REPORTING procedure shall not alter the value of any control
      *> data item." The marked ADD statement stores its sum in
      *> WS-GRP, the control data item of R-1. Fails if only the
      *> receiving operand of a MOVE statement is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UBRADD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "UBRADD.rpt".
           SELECT RP2 ASSIGN TO "UBRADD2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       FD RP2 REPORT IS R-2.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          02 WS-GRP PIC 9 VALUE 1.
          02 WS-OTH PIC 9 VALUE 0.
       01 WS-RED REDEFINES WS-REC PIC X(2).
       01 WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-1 CONTROL IS WS-GRP PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE IS WS-X.
       01 DET-B TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE IS WS-X.
       RD R-2.
       01 DET-C TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       DECLARATIVES.
       B1 SECTION.
           USE BEFORE REPORTING DET-A.
       B1P.
           CONTINUE.
<<         ADD 1 TO WS-GRP.
       B2 SECTION. USE BEFORE REPORTING DET-B.
       B2P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT RP2.
           INITIATE R-1 R-2.
           GENERATE DET-A.
           GENERATE DET-B.
           GENERATE DET-C.
           TERMINATE R-1 R-2.
           CLOSE RPT RP2.
           DISPLAY "OK".
           STOP RUN.
