      *>--- conformance-case
      *> id: l1c18-merge-collating-alnum-is-national-control
      *> rules: [SR-14.9.24.3-5, 2014-SR-14.9.23.2-5,
      *>    2002-SR-14.8.23.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c18-merge-collating-alnum-is-national:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C18D-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NN IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1c18d1.dat".
           SELECT F2 ASSIGN TO "l1c18d2.dat".
           SELECT FO ASSIGN TO "l1c18do.dat".
           SELECT SM ASSIGN TO "l1c18ds.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC        PIC X(5).
       FD  F2.
       01  F2-REC        PIC X(5).
       FD  FO.
       01  FO-REC        PIC X(5).
       SD  SM.
       01  SM-REC        PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SM ON ASCENDING KEY SM-REC
               COLLATING SEQUENCE IS NN
               USING F1 F2 GIVING FO.
           DISPLAY "OK"
           STOP RUN.
