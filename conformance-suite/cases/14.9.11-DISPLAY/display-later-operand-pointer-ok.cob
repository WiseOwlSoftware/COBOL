      *>--- conformance-case
      *> id: display-later-operand-pointer-ok
      *> rules: [SR-14.9.11.3-1, 2014-SR-14.9.10.2-1,
      *>    2002-SR-14.8.10.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of display-later-operand-pointer: both operands
      *> are alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISLOP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X(3) VALUE "ABC".
       01 Y PIC X(3) VALUE "DEF".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X Y
           STOP RUN.
