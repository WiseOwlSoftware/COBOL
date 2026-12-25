      *>--- conformance-case
      *> id: inspect-numeric-literal-later-operand-control
      *> rules: [2002-SR-14.8.21.2-3, 2014-SR-14.9.21.2-3,
      *>    SR-14.9.22.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of inspect-numeric-literal-later-tallied and
      *> inspect-numeric-literal-later-replaced: every literal is
      *> alphanumeric. 1213 has two 1s and one 2, so the tally is 3, and
      *> the replacement gives 7873.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031INC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y PIC X(4) VALUE "1213".
       01  T PIC 99 VALUE 0.
       01  T-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT Y TALLYING T FOR ALL "1" ALL "2".
           MOVE T TO T-E.
           DISPLAY T-E.
           INSPECT Y REPLACING ALL "1" BY "7" ALL "2" BY "8".
           DISPLAY Y.
           STOP RUN.
