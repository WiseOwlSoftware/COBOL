      *>--- conformance-case
      *> id: read-into-strong-group-from-other-record
      *> rules: [2002-SR-14.8.29.2-3, 2014-SR-14.9.29.2-2,
      *>    SR-14.9.30.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: read-into-strong-group-from-other-record-control
      *>---
      *> The leg of §2002:14.8.29.2 SR3, §2014:14.9.29.2 SR2,
      *> §2023:14.9.30.3 SR2: the one record area is no strongly-typed
      *> group of the type of identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdstr.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF STRONG.
          05 A1 PIC X(4).
       01 W TYPE T1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO W AT END CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
