      *>--- conformance-case
      *> id: table-value-to-subscript-control
      *> rules: [SR-13.18.63.3-19, 2014-SR-13.18.63.2-16,
      *>    2002-SR-13.16.61.2-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of table-value-to-subscript-data-name and
      *> table-value-to-subscript-noninteger: the same program without
      *> the violation. Subscript-2 is the literal 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VTOSUBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 2.
       01 A.
<<        05 E PIC X OCCURS 4 VALUE "A" FROM (1) TO (2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY E (2)
           STOP RUN.
