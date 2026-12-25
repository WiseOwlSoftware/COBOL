      *>--- conformance-case
      *> id: g2-sd-open-ok
      *> rules: [2002-SR-13.3.5.2-3, 2014-SR-13.4.5.2-3, SR-13.4.6.3-3,
      *>    SR-9.1.19-p2, 2014-SR-9.1.16-p2, 2014-SR-9.1.17-p2,
      *>    1985-SR-XI.3.2.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of g2-sd-open:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SD02-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "G2SD02-C.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC.
           05 S-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2SD02-C.
