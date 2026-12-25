      *>--- conformance-case
      *> id: suppress-refusal-control
      *> rules: [SR-14.9.45.3-1, 2014-SR-14.9.41.2-1,
      *>     2002-SR-14.8.41.2-1, 1985-SR-XIII.4.6.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The legal twin of a SUPPRESS statement outside a USE BEFORE
      *> REPORTING procedure (ISO 14.9.45.3 SR1): the one SUPPRESS
      *> stands in the BEFORE REPORTING procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SUPOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "C4SUPOK.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-S.
       REPORT SECTION.
       RD R-S.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR SECTION.
           USE BEFORE REPORTING DET.
       BR-P.
           SUPPRESS PRINTING.
       ER SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT.
       ER-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT.
           INITIATE R-S.
           CONTINUE.
           GENERATE DET.
           TERMINATE R-S.
           CLOSE RPT.
           DISPLAY "OK".
           STOP RUN.
