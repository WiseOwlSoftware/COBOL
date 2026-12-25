      *>--- conformance-case
      *> id: 2014-SR-8_3_2-5-control
      *> rules: [2014-SR-8.3.2-5, 2002-SR-8.3.2-5, 1985-SR-IV.4.2.1-5]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_3_2-5:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPGLUE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO A.
           DISPLAY A.
           STOP RUN.
