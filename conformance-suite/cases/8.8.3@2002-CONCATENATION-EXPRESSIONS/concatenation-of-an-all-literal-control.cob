      *>--- conformance-case
      *> id: concatenation-of-an-all-literal-control
      *> rules: [2002-SR-8.8.3.2-1, 2014-SR-8.8.3.2-1, SR-8.8.3.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of concatenation-of-an-all-literal: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATALL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "AB" & SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY W.
           DISPLAY "OK".
           STOP RUN.
