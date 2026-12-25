      *>--- conformance-case
      *> id: read-into-strong-group-of-another-type
      *> rules: [2002-SR-14.8.29.2-3, 2014-SR-14.9.29.2-2,
      *>    SR-14.9.30.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: read-into-strong-group-from-other-record-control
      *>---
      *> §2023:14.9.30.3 SR2 (§2002:14.8.29.2 SR3, §2014:14.9.29.2
      *> SR2): the record area "shall be a strongly-typed group item of
      *> the same type as identifier-1." R is strongly typed by T2, W
      *> by T1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSTT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdstr.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R TYPE T2.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF STRONG.
          05 A1 PIC X(4).
       01 T2 IS TYPEDEF STRONG.
          05 A2 PIC X(4).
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
