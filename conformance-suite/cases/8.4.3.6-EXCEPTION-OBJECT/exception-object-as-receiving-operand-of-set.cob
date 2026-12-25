      *>--- conformance-case
      *> id: exception-object-as-receiving-operand-of-set
      *> rules: [2002-SR-8.4.2.6.2-1, 2014-SR-8.4.2.6.2-1,
      *>    SR-8.4.3.6.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exception-object-as-receiving-operand-of-set-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
<<         SET EXCEPTION-OBJECT TO U
           DISPLAY "OK"
           STOP RUN.
