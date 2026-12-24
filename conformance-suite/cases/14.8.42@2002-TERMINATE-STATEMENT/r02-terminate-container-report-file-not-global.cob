      *>--- conformance-case
      *> id: r02-terminate-container-report-file-not-global
      *> rules: [2002-SR-14.8.42.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.42.2 SR2: "If report-name-1 is defined in a
      *> containing program, the file description entry associated with
      *> report-name-1 shall contain a GLOBAL clause."
      *> R is GLOBAL and the file description entry of its file is not.
      *> TERMINATE is the only report statement of the contained
      *> program, so the refusal is this statement's own. The legal
      *> control is r02_terminate_container_report_file_global.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02TA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "own02ta".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF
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
           CALL "OWN02TA1".
           CLOSE RPF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02TA1.
       PROCEDURE DIVISION.
       M.
           TERMINATE R.
           DISPLAY "TERMINATED".
           EXIT PROGRAM.
       END PROGRAM OWN02TA1.
       END PROGRAM OWN02TA.
