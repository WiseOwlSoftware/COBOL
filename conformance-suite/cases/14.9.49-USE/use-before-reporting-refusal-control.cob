      *>--- conformance-case
      *> id: use-before-reporting-refusal-control
      *> rules: [SR-14.9.49.3-9, 2014-SR-14.9.45.2-9,
      *>     2002-SR-14.8.45.2-9, SR-14.9.49.3-10, 2014-SR-14.9.45.2-10,
      *>     2002-SR-14.8.45.2-10, SR-14.9.49.3-11,
      *>     2014-SR-14.9.45.2-11, 2002-SR-14.8.45.2-11,
      *>     1985-SR-XIII.4.9.3-3, 1985-SR-XIII.4.9.3-4,
      *>     1985-SR-XIII.4.9.3-2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused forms of ISO 14.9.49.3 SR9, SR10
      *> and SR11: two USE BEFORE REPORTING statements name two report
      *> groups, and their procedures execute no report statement and
      *> alter no control data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4UBROK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "C4UBROK.rpt".
           SELECT RP2 ASSIGN TO "C4UBROK2.rpt".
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
