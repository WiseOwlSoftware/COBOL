      *>--- conformance-case
      *> id: c13d-vstat-identifier-not-a-sending-operand
      *> rules: [2014-SR-13.18.62.2-1, 2002-SR-13.16.60.2-1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: c13d-vstat-identifier-not-a-sending-operand-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.62.2 SR1: the data item referenced by
      *> identifier-1 shall be valid as a sending operand of a MOVE
      *> whose receiving operand is the subject of the entry. A
      *> numeric item cannot be moved to an alphabetic item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D486.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
       01  N PIC 9 VALUE 1.
       01  Y PIC A VALUE "E".
       01  M PIC A
<<             VALIDATE-STATUS N WHEN ERROR FOR A.
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
