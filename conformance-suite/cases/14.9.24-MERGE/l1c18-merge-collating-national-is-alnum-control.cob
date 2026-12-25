      *>--- conformance-case
      *> id: l1c18-merge-collating-national-is-alnum-control
      *> rules: [SR-14.9.24.3-6, 2014-SR-14.9.23.2-6,
      *>    2002-SR-14.8.23.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c18-merge-collating-national-is-alnum:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C18E-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS NATIVE
           ALPHABET AB FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1c18e1.dat".
           SELECT F2 ASSIGN TO "l1c18e2.dat".
           SELECT FO ASSIGN TO "l1c18eo.dat".
           SELECT SM ASSIGN TO "l1c18es.tmp".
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
               COLLATING SEQUENCE IS AA AB
               USING F1 F2 GIVING FO.
           DISPLAY "OK"
           STOP RUN.
