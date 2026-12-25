      *>--- conformance-case
      *> id: pb9231-all-of-an-all-literal-85-control
      *> rules: [1985-GR-IV.4.2.2.2.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb9231-all-of-an-all-literal-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231N4-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "A" TO A.
           DISPLAY A.
           STOP RUN.
