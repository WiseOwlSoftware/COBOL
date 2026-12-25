      *>--- conformance-case
      *> id: perform-inline-index-varying-negative-from-control
      *> rules: [1985-SR-VI.6.21.3-7, 2002-SR-14.8.27.2-5, 2014-SR-14.9.27.2-5,
      *>    SR-14.9.28.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of perform-inline-index-varying-negative-from: the
      *> same program with a positive literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINF-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 2
               DISPLAY "P"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
