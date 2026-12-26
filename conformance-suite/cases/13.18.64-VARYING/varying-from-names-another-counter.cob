      *>--- conformance-case
      *> id: varying-from-names-another-counter
      *> rules: [2002-SR-13.16.62.2-3, 2014-SR-13.18.64.2-3,
      *>    SR-13.18.64.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: varying-from-names-another-counter-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR3 (§2014:13.18.64.2 SR3, §2002:13.16.62.2
      *> SR3): "Data-name-1 shall not be referenced in
      *> arithmetic-expression-1 of the same VARYING clause, but may be
      *> referenced in arithmetic-expression-2 of the same VARYING
      *> clause".
      *> K and J are the two data-names of one clause, and the FROM
      *> phrase of J names K. Fails if a compiler compares a FROM
      *> phrase only with the data-name written before it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310VF.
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
<<                 VARYING K J FROM K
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
