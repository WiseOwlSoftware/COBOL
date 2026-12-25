      *>--- conformance-case
      *> id: pb5577-invalid-pointer-subject-ok
      *> rules: [2002-SR-13.16.29.2-1, 2014-SR-13.18.31.2-1,
      *>    SR-13.18.31.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of pb5577-invalid-pointer-subject:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577IP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       01 WS-P PIC X INVALID WHEN WS-FLAG = "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "UNREACHABLE".
           STOP RUN.
