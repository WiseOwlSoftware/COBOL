      *>--- conformance-case
      *> id: inspect-numeric-literal-places-control
      *> rules: [1985-SR-VI.6.18.3-3, 2002-SR-14.8.21.2-3,
      *>    2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of the tests inspect-numeric-literal-replacing-...
      *> and inspect-numeric-literal-converting-...: the same program
      *> with literals that are not numeric.
      *> Y is 1212 before each statement. Each 1 becomes 2, then each 1
      *> becomes 3, then each 1 becomes 4, then each 1 becomes 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSNLP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y PIC X(4) VALUE "1212".
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT Y REPLACING ALL "1" BY "2".
           DISPLAY Y.
           MOVE "1212" TO Y.
           INSPECT Y REPLACING ALL "1" BY "3".
           DISPLAY Y.
           MOVE "1212" TO Y.
           INSPECT Y CONVERTING "1" TO "4".
           DISPLAY Y.
           MOVE "1212" TO Y.
           INSPECT Y CONVERTING "1" TO "5".
           DISPLAY Y.
           STOP RUN.
