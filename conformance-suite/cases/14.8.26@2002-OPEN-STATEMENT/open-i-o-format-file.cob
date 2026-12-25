      *>--- conformance-case
      *> id: open-i-o-format-file
      *> rules: [2002-SR-14.8.26.2-7, 2014-SR-14.9.26.2-7,
      *>    SR-14.9.27.3-9]
      *> requires: [A.3-32, A.4.8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: open-i-o-format-file-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPFMT.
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
<<         OPEN I-O F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
