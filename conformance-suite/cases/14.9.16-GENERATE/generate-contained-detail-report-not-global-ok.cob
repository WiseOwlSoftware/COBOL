      *>--- conformance-case
      *> id: generate-contained-detail-report-not-global-ok
      *> rules: [2002-SR-14.8.15.2-3, 2014-SR-14.9.15.2-3,
      *>    SR-14.9.16.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of generate-contained-detail-report-not-global:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENCRD-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "GENCRD-C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT IS GLOBAL REPORT IS R-1.
       REPORT SECTION.
       RD  R-1 IS GLOBAL CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R-1
           CALL "GENCRDIN-C"
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENCRDIN-C.
       PROCEDURE DIVISION.
       INNER-P.
           GENERATE DET-1.
       END PROGRAM GENCRDIN-C.
       END PROGRAM GENCRD-C.
