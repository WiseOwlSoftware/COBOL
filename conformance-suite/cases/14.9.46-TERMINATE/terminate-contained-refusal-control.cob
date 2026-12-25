      *>--- conformance-case
      *> id: terminate-contained-refusal-control
      *> rules: [SR-14.9.46.3-2, 2014-SR-14.9.42.2-2,
      *>     2002-SR-14.8.42.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The legal twin of a contained TERMINATE of a report whose file
      *> is not global: here the file description entry of the report
      *> contains a GLOBAL clause (ISO 14.9.46.3 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4TRGOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "C4TRGOK.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF IS GLOBAL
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
           CALL "C4TRGOKI".
           CLOSE RPF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4TRGOKI.
       PROCEDURE DIVISION.
       M.
           TERMINATE R.
           DISPLAY "TERMINATED".
           EXIT PROGRAM.
       END PROGRAM C4TRGOKI.
       END PROGRAM C4TRGOK.
