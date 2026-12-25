      *>--- conformance-case
      *> id: r02-use-before-reporting-group-twice
      *> rules: [SR-14.9.49.3-9, 2014-SR-14.9.45.2-9,
      *>     2002-SR-14.8.45.2-9, 1985-SR-XIII.4.9.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: use-before-reporting-refusal-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR9: "Identifier-1 shall reference a report
      *> group. The same identifier-1 shall not appear in more than one
      *> USE BEFORE REPORTING statement within the same procedure
      *> division." The marked line breaks it: DET-A is named by a
      *> second USE BEFORE REPORTING statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02UB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "OWN02UB.rpt".
           SELECT RP2 ASSIGN TO "OWN02UB2.rpt".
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
<<     B2 SECTION. USE BEFORE REPORTING DET-A.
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
