      *>--- conformance-case
      *> id: fd-format-clause-with-fixed-records-ok
      *> rules: [2002-SR-13.3.4.2-5, 2014-SR-13.4.4.2-5, SR-13.4.5.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of fd-format-clause-with-fixed-records:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDFMTF-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FDFMTF-C.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F FORMAT CHARACTER DATA
           RECORD IS VARYING FROM 1 TO 10 CHARACTERS.
       01  R PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
