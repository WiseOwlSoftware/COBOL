      *>--- conformance-case
      *> id: alnum-hex-literal-non-hex-digit
      *> rules: [2002-SR-8.3.1.2.1.2-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: alnum-hex-literal-non-hex-digit-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXBAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2).
       PROCEDURE DIVISION.
<<         MOVE X"4G" TO W
           DISPLAY "OK"
           STOP RUN.
