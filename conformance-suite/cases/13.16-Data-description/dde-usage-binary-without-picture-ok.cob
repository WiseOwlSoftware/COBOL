      *>--- conformance-case
      *> id: dde-usage-binary-without-picture-ok
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of dde-usage-binary-without-picture: the same
      *> program, and the entry of X has a PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEUBNOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9(4) USAGE BINARY.
       01  Y PIC Z(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1234 TO X
           MOVE X TO Y
           DISPLAY Y
           STOP RUN.
