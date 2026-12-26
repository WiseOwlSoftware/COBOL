      *>--- conformance-case
      *> id: varying-from-names-another-counter-control
      *> rules: [2002-SR-13.16.62.2-3, 2014-SR-13.18.64.2-3,
      *>    SR-13.18.64.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of varying-from-names-another-counter: K stands in
      *> the BY phrase of J, which the rule allows. J is not printed,
      *> so the order of the additions does not show.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310VFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "m1310vf.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 STEP 3
                   VARYING K J BY K
                   SOURCE K.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE DET-A
           TERMINATE R1
           CLOSE RPT
           DISPLAY "GENERATED"
           STOP RUN.
