      *>--- conformance-case
      *> id: s14-compute-receiver-alphanumeric
      *> rules: [2002-SR-14.8.7.2-1, 2014-SR-14.9.7.2-1, SR-14.9.8.3-1,
      *>    1985-SR-VI.6.8.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: s14-compute-receiver-alphanumeric-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.8.3 SR1: identifier-1 is an elementary numeric or
      *> numeric-edited item. X on the marked line is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CRALPH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "0000".
       01 G.
          05 GN PIC 9(4) VALUE 0.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE X = 2 + 3
           IF N = 5 DISPLAY "FIVE" END-IF
           STOP RUN.
