      *>--- conformance-case
      *> id: pb877-subscript-count-mismatch-control
      *> rules: [SR-8.4.2.3.3-3, 2014-SR-8.4.1.2.2-3,
      *>    2002-SR-8.4.1.2.2-3, 1985-SR-IV.4.3.8.2.3-2]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb877-subscript-count-mismatch:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB877COUNT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
         02 G2          OCCURS 3.
           03 X         PIC X VALUE "4".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X (1)
           STOP RUN.
