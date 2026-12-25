      *>--- conformance-case
      *> id: read-into-numeric-record-beside-alphanumeric
      *> rules: [2002-SR-14.8.29.2-1, 2014-SR-14.9.29.2-1,
      *>    SR-14.9.30.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: read-into-numeric-record-beside-alphanumeric-control
      *>---
      *> The leg of §2002:14.8.29.2 SR1, §2014:14.9.29.2 SR1,
      *> §2023:14.9.30.3 SR1: b) identifier-1 is alphanumeric, one of
      *> the two record-names is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDRNM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdrnm.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       01  S PIC 9(4).
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO W AT END CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
