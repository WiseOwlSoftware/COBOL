      *>--- conformance-case
      *> id: r02_terminate_container_report_file_global
      *> rules: [2002-SR-14.8.42.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.42.2 SR2: "If report-name-1 is defined in a
      *> containing program, the file description entry associated with
      *> report-name-1 shall contain a GLOBAL clause."
      *> The legal form: both the report and the file description entry
      *> are GLOBAL, and the contained program terminates the report
      *> the containing program initiated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02TB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "own02tb".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF IS GLOBAL
           REPORT IS R.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 7.
       REPORT SECTION.
       RD  R IS GLOBAL.
       01  D TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 9 SOURCE N.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT RPF.
           INITIATE R.
           GENERATE D.
           CALL "OWN02TB1".
           CLOSE RPF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02TB1.
       PROCEDURE DIVISION.
       M.
           TERMINATE R.
           DISPLAY "TERMINATED".
           EXIT PROGRAM.
       END PROGRAM OWN02TB1.
       END PROGRAM OWN02TB.
