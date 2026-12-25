      *>--- conformance-case
      *> id: c13d-vstat-identifier-not-a-sending-operand-control
      *> rules: [SR-13.18.62.3-1, 2014-SR-13.18.62.2-1,
      *>     2002-SR-13.16.60.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13d-vstat-identifier-not-a-sending-operand:
      *> the same program with the violation removed. It compiles and
      *> prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D486C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
       01  N PIC 9 VALUE 1.
       01  Y PIC A VALUE "E".
       01  M PIC A VALIDATE-STATUS
               Y WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
