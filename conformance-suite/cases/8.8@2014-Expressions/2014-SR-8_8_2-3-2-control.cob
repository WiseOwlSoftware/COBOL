      *>--- conformance-case
      *> id: 2014-SR-8_8_2-3-2-control
      *> rules: [2014-SR-8.8.2-3, 2002-SR-8.8.2-3, SR-8.8.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_2-3-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BS4-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       01 N1 PIC 9(4) VALUE 1010.
       PROCEDURE DIVISION.
           COMPUTE BR = (B1) B-AND (B2)
           DISPLAY "DONE"
           STOP RUN.
