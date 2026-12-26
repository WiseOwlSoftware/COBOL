      *>--- conformance-case
      *> id: before-reporting-alters-other-control-85-control
      *> rules: [1985-SR-XIII.4.9.3-4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> before-reporting-alters-other-control-85: the
      *> procedure stores in WS-X, which controls no report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UBR85C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "UBR85C.rpt".
           SELECT RP2 ASSIGN TO "UBR85C2.rpt".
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
       RD R-2 CONTROL IS WS-OTH.
       01 DET-C TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       DECLARATIVES.
       B1 SECTION.
           USE BEFORE REPORTING DET-A.
       B1P.
           CONTINUE.
           MOVE 2 TO WS-X.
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
