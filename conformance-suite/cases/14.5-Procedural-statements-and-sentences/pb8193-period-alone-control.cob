      *>--- conformance-case
      *> id: pb8193-period-alone-control
      *> rules: [1985-SR-IV.6.4.1.2-p4, 2002-SR-14.4-p6,
      *>    2014-SR-14.5-p6, SR-14.5.1-p6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb8193-period-alone: the period ends a sentence
      *> of the one statement CONTINUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRDALONC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY C.
           CONTINUE.
           STOP RUN.
