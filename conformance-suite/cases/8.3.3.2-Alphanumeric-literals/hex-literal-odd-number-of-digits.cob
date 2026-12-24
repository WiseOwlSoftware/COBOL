      *>--- conformance-case
      *> id: hex-literal-odd-number-of-digits
      *> rules: [2002-SR-8.3.1.2.1.2-6, 2014-SR-8.3.1.2.1.2-6,
      *>    SR-8.3.3.2.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: hex-literal-odd-number-of-digits-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXODD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2).
       PROCEDURE DIVISION.
<<         MOVE X"414" TO W
           DISPLAY "OK"
           STOP RUN.
