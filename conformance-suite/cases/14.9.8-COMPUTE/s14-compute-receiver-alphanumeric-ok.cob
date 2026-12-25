      *>--- conformance-case
      *> id: s14-compute-receiver-alphanumeric-ok
      *> rules: [2002-SR-14.8.7.2-1, 2014-SR-14.9.7.2-1, SR-14.9.8.3-1,
      *>    1985-SR-VI.6.8.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of s14-compute-receiver-alphanumeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CRALPH-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "0000".
       01 G.
          05 GN PIC 9(4) VALUE 0.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = 2 + 3
           IF N = 5 DISPLAY "FIVE" END-IF
           STOP RUN.
