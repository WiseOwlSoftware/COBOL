      *>--- conformance-case
      *> id: dde-picture-on-float-long
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: dde-picture-on-float-long-ok
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR8: the PICTURE clause shall not be specified for an
      *> item whose usage is FLOAT-LONG.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEPICFLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC 9(4) USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
