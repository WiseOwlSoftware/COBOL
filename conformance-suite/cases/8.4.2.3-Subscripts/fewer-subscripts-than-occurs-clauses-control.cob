      *>--- conformance-case
      *> id: fewer-subscripts-than-occurs-clauses-control
      *> rules: [SR-8.4.2.3.3-3, 2014-SR-8.4.1.2.2-3,
      *>    2002-SR-8.4.1.2.2-3, 1985-SR-IV.4.3.8.2.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of fewer-subscripts-than-occurs-clauses: the
      *> reference has two subscripts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEWSUBS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALUE PIC X(4) VALUE "WXYZ".
       01  T REDEFINES T-VALUE.
           05  A OCCURS 2 TIMES.
               10  B PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY B (2 1).
           STOP RUN.
