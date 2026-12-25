      *>--- conformance-case
      *> id: read-into-numeric-record-beside-alphanumeric-control
      *> rules: [2002-SR-14.8.29.2-1, 2014-SR-14.9.29.2-1,
      *>    SR-14.9.30.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> read-into-numeric-record-beside-alphanumeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDRNM-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdrnm.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       01  S PIC X(4).
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F INTO W AT END CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
