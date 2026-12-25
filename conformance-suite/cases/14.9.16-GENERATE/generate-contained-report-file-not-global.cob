      *>--- conformance-case
      *> id: generate-contained-report-file-not-global
      *> rules: [2002-SR-14.8.15.2-4, 2014-SR-14.9.15.2-4,
      *>    SR-14.9.16.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: generate-contained-report-file-not-global-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.16.3 (§2014:14.9.15.2, §2002:14.8.15.2) SR4: where
      *> report-name-1 is defined in a containing program, the file
      *> description entry shall contain a GLOBAL clause. The control
      *> writes it. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENCRN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "GENCRN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1 IS GLOBAL CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R-1
           CALL "GENCRNIN"
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENCRNIN.
       PROCEDURE DIVISION.
       INNER-P.
<<         GENERATE R-1.
       END PROGRAM GENCRNIN.
       END PROGRAM GENCRN.
