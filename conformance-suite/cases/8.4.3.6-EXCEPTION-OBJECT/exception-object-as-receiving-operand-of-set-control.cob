      *>--- conformance-case
      *> id: exception-object-as-receiving-operand-of-set-control
      *> rules: [2002-SR-8.4.2.6.2-1, 2014-SR-8.4.2.6.2-1,
      *>    SR-8.4.3.6.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> exception-object-as-receiving-operand-of-set:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOSET-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET U TO EXCEPTION-OBJECT
           DISPLAY "OK"
           STOP RUN.
