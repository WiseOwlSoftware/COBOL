      *>--- conformance-case
      *> id: open-i-o-format-file-control
      *> rules: [2002-SR-14.8.26.2-7, 2014-SR-14.9.26.2-7,
      *>    SR-14.9.27.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of
      *> open-i-o-format-file:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPFMT-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opfmt.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F FORMAT CHARACTER DATA
           RECORD IS VARYING IN SIZE FROM 1 TO 4 CHARACTERS.
       01  R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
