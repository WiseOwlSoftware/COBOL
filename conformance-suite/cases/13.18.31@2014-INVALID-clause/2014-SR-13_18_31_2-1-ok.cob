      *>--- conformance-case
      *> id: 2014-SR-13_18_31_2-1-ok
      *> rules: [2002-SR-13.16.29.2-1, 2014-SR-13.18.31.2-1,
      *>    SR-13.18.31.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_31_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
<<     01 A PIC 9 INVALID WHEN WS-FLAG = "Y".
       PROCEDURE DIVISION.
           STOP RUN.
