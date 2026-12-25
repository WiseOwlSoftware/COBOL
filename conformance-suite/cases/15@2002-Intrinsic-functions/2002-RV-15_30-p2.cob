      *>--- conformance-case
      *> id: 2002-RV-15_30-p2
      *> rules: [2002-RV-15.33-T1.4, 2014-RV-15.39-T1.4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type numeric of HIGHEST-ALGEBRAIC for a numeric argument
      *> (§2002:15.33 Table 1 row 4): the extreme of S99V9 is 99.9, so
      *> 0.1 more is 100.0. Of type integer the value is 99 and the
      *> line 099.1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T30.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S99V9 VALUE 1.
       01 R PIC 999V9.
       01 D PIC 999.9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION HIGHEST-ALGEBRAIC (A) + 0.1
           MOVE R TO D
           DISPLAY D
           STOP RUN.
