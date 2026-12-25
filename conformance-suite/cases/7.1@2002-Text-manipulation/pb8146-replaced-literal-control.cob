      *>--- conformance-case
      *> id: pb8146-replaced-literal-control
      *> rules: [2002-SR-7.1-p2, SR-8.3.5-5, 2002-SR-8.3.2-5,
      *>    2014-SR-8.3.2-5, 2014-SR-7.2-p2, SR-7.2.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb8146-replaced-literal: a space separates the
      *> word TAG from the literal, and the REPLACE statement takes the
      *> word away.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8146RK.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           REPLACE ==TAG== BY ====.
           DISPLAY TAG "A".
           REPLACE OFF.
           STOP RUN.
