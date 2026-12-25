      *>--- conformance-case
      *> id: open-extend-with-linage-on-the-second-file-control
      *> rules: [2002-SR-14.8.26.2-2, 2014-SR-14.9.26.2-2,
      *>    SR-14.9.27.3-2, 1985-SR-VII.4.3.3-3]
      *> accept: {from: 85}
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> The control of open-extend-with-linage-on-the-second-file: F2
      *> has no LINAGE clause (§1985:VII.4.3.3 SR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609OEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m609oec1.dat".
           SELECT F2 ASSIGN TO "m609oec2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           OPEN EXTEND F1 F2.
           CLOSE F1 F2.
           DISPLAY "DONE".
           STOP RUN.
