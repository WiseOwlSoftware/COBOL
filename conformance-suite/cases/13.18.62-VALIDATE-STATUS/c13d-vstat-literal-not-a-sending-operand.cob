      *>--- conformance-case
      *> id: c13d-vstat-literal-not-a-sending-operand
      *> rules: [SR-13.18.62.3-1, 2014-SR-13.18.62.2-1,
      *>     2002-SR-13.16.60.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-literal-not-a-sending-operand-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR1: literal-1 shall be valid as a sending
      *> operand of a MOVE to the subject. A numeric literal does not
      *> move to an alphabetic item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D485.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
       01  M PIC A VALIDATE-STATUS
<<             1 WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
