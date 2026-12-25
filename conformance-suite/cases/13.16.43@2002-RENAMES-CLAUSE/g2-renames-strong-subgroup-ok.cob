      *>--- conformance-case
      *> id: g2-renames-strong-subgroup-ok
      *> rules: [2002-SR-13.16.43.2-7, 2014-SR-13.18.45.2-8,
      *>    2014-SR-13.18.57.2-3, SR-13.18.45.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-renames-strong-subgroup: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2812500A7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF.
           05 S1 PIC X(4).
           05 S2 PIC X(4).
       01  ST2 TYPEDEF.
           05 W1 PIC X(2).
           05 SG TYPE ST.
           05 W2 PIC X(2).
       01  R TYPE ST2.
       66  X1 RENAMES SG OF R THRU W2 OF R.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
