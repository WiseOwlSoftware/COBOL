      *>--- conformance-case
      *> id: 2014-FMT-7_3_8_1-control
      *> rules: [FMT-7.3.9.2, 2014-FMT-7.3.8.1, 2002-FMT-7.2.8.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-FMT-7_3_8_1: the directive has the operand
      *> COBOL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28CCK.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>CALL-CONVENTION COBOL
           DISPLAY "OK"
           STOP RUN.
