      *>--- conformance-case
      *> id: l1c31-suppress-outside-use-before-reporting
      *> rules: [SR-14.9.45.3-1, 2014-SR-14.9.41.2-1,
      *>     2002-SR-14.8.41.2-1, 1985-SR-XIII.4.6.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: suppress-refusal-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 14.9.45.3 SR1: "The SUPPRESS statement may appear only in
      *> a USE BEFORE REPORTING procedure." The marked line breaks it:
      *> it stands in a nondeclarative procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C31C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "L1C31C.RPT".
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
<<         SUPPRESS PRINTING.
           GENERATE DET.
           TERMINATE R-S.
           CLOSE RPT.
           DISPLAY "OK".
           STOP RUN.
