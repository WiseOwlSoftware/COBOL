      *>--- conformance-case
      *> id: pb849-condition-name-entry-filler-ok
      *> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24,
      *>    FMT-13.16.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb849-condition-name-entry-filler:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB849NEG88F-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
          88 A-COND VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A
           STOP RUN.
