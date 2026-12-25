      *>--- conformance-case
      *> id: function-address-as-receiving-operand-of-initialize-control
      *> rules: [2002-SR-8.4.2.12.2-4, SR-8.4.3.12.3-3,
      *>    2014-SR-8.4.2.12.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> function-address-as-receiving-operand-of-initialize:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNADRCV-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X(8) VALUE "FNADRF".
       PROCEDURE DIVISION.
           CONTINUE
           DISPLAY "OK"
           STOP RUN.
