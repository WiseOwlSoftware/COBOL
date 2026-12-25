      *>--- conformance-case
      *> id: compute-later-receiver-alphanumeric-ok
      *> rules: [SR-14.9.8.3-1, 2014-SR-14.9.7.2-1,
      *>    2002-SR-14.8.7.2-1, 1985-SR-VI.6.8.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of compute-later-receiver-alphanumeric: both
      *> receivers are numeric, and each gets the value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPLRA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "0000".
       01 N PIC 9(4) VALUE 0.
       01 M PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N M = 2 + 3
           IF N = 5 AND M = 0 DISPLAY "N ONLY" END-IF
           IF N = 5 AND M = 5 DISPLAY "BOTH" END-IF
           STOP RUN.
