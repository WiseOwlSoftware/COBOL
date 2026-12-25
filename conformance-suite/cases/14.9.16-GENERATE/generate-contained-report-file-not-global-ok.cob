      *>--- conformance-case
      *> id: generate-contained-report-file-not-global-ok
      *> rules: [2002-SR-14.8.15.2-4, 2014-SR-14.9.15.2-4,
      *>    SR-14.9.16.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of generate-contained-report-file-not-global:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENCRN-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "GENCRN-C.TXT".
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
           CALL "GENCRNIN-C"
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENCRNIN-C.
       PROCEDURE DIVISION.
       INNER-P.
           GENERATE R-1.
       END PROGRAM GENCRNIN-C.
       END PROGRAM GENCRN-C.
