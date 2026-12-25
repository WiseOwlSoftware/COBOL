      *>--- conformance-case
      *> id: function-address-as-receiving-operand-of-initialize
      *> rules: [2002-SR-8.4.2.12.2-4, SR-8.4.3.12.3-3,
      *>    2014-SR-8.4.2.12.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: function-address-as-receiving-operand-of-initialize-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNADRCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X(8) VALUE "FNADRF".
       PROCEDURE DIVISION.
<<         INITIALIZE ADDRESS OF FUNCTION N
           DISPLAY "OK"
           STOP RUN.
