      *>--- conformance-case
      *> id: program-address-identifier-numeric-operand
      *> rules: [2002-SR-8.4.2.12.2-1, SR-8.4.3.13.3-1,
      *>    2014-SR-8.4.2.13.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: program-address-identifier-numeric-operand-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAIDNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 N PIC 9(8) VALUE 1.
       PROCEDURE DIVISION.
<<         SET PP TO ADDRESS OF PROGRAM N
           DISPLAY "OK"
           STOP RUN.
