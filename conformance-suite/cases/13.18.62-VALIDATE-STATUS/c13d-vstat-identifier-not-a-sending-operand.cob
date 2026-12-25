      *>--- conformance-case
      *> id: c13d-vstat-identifier-not-a-sending-operand
      *> rules: [SR-13.18.62.3-1, 2014-SR-13.18.62.2-1,
      *>     2002-SR-13.16.60.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-identifier-not-a-sending-operand-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR1: the item of identifier-1 shall be valid
      *> as a sending operand of a MOVE to the subject. N is numeric
      *> and the subject alphabetic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D486.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
       01  N PIC 9 VALUE 1.
       01  Y PIC A VALUE "E".
       01  M PIC A VALIDATE-STATUS
<<             N WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
