      *>--- conformance-case
      *> id: alnum-hex-literal-non-hex-digit-control
      *> rules: [2002-SR-8.3.1.2.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> alnum-hex-literal-non-hex-digit:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXBAD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2).
       PROCEDURE DIVISION.
           MOVE X"41" TO W
           DISPLAY "OK"
           STOP RUN.
