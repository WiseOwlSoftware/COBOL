      *>--- conformance-case
      *> id: sum-upon-second-operand-not-a-detail
      *> rules: [2002-SR-13.16.52.2-6,
      *>    2014-SR-13.18.54.2-7, SR-13.18.54.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sum-upon-two-details
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR7: "Data-name-2 shall be the name of a detail."
      *> DET-A, the first operand of UPON, is a detail; CFT, the second, is
      *> a control footing. Fails if only the first operand is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMUPCF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SUMUPCF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 11.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01  DET-A TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "D=".
       01  DET-B TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "E=".
       01  CFT TYPE CF FINAL LINE PLUS 1.
<<         03  COLUMN 7 PIC 9(4) SUM WS-A UPON DET-A CFT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
