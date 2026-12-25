      *>--- conformance-case
      *> id: g2-subscript-all-condition-name-control
      *> rules: [2002-SR-8.4.1.2.2-7, 2014-SR-8.4.1.2.2-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> g2-subscript-all-condition-name:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALL01-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E PIC 9 OCCURS 3 TIMES VALUE 1.
              88 E-ONE VALUE 1.
       PROCEDURE DIVISION.
           IF E-ONE (1) DISPLAY "X".
           STOP RUN.
