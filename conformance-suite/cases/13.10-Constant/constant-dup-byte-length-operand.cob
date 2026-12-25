      *>--- conformance-case
      *> id: constant-dup-byte-length-operand
      *> rules: [2002-SR-13.9.2-9, 2014-SR-13.10.2-9, SR-13.10.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: constant-dup-byte-length-operand-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR9: duplicated constant-names shall have the same
      *> specification. These two name different data items in BYTE-LENGTH OF.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDUPBY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3).
       01  B PIC X(3).
       01  K CONSTANT AS BYTE-LENGTH OF A.
<<     01  K CONSTANT AS BYTE-LENGTH OF B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
