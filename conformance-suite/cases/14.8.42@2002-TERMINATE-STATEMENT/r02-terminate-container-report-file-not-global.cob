      *>--- conformance-case
      *> id: r02-terminate-container-report-file-not-global
      *> rules: [SR-14.9.46.3-2, 2014-SR-14.9.42.2-2,
      *>     2002-SR-14.8.42.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: terminate-contained-refusal-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 14.9.46.3 SR2: "If report-name-1 is defined in a
      *> containing program, the file description entry associated with
      *> report-name-1 shall contain a GLOBAL clause." The FD here
      *> contains none, and the marked TERMINATE of the contained
      *> program names its report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02TA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "OWN02TA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF
           REPORT IS R.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 7.
       REPORT SECTION.
       RD R IS GLOBAL.
       01 D TYPE DETAIL LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE N.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT RPF.
           INITIATE R.
           GENERATE D.
           CALL "OWN02TAI".
           CLOSE RPF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02TAI.
       PROCEDURE DIVISION.
       M.
<<         TERMINATE R.
           DISPLAY "TERMINATED".
           EXIT PROGRAM.
       END PROGRAM OWN02TAI.
       END PROGRAM OWN02TA.
