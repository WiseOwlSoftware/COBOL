      *>--- conformance-case
      *> id: 2002-SR-8_8_2-4-control
      *> rules: [2002-SR-8.8.2-4, SR-8.8.2-4, 2014-SR-8.8.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_8_2-4:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSR4-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 BR PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
           COMPUTE BR = B1 B-AND ALL B"0"
           DISPLAY "DONE"
           STOP RUN.
