      *>--- conformance-case
      *> id: table-value-alphanumeric-literal
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of table-value-numeric-literal-alphanumeric: the
      *> literal is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TABVALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  X PIC X(2) OCCURS 2 VALUES "12" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X (1) X (2)
           STOP RUN.
