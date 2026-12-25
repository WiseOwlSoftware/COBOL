      *>--- conformance-case
      *> id: perform-from-index-noninteger-by-literal
      *> rules: [2002-SR-14.8.27.2-6, 2014-SR-14.9.27.2-6,
      *>    SR-14.9.28.3-5, 1985-SR-VI.6.21.3-8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: perform-from-index-noninteger-by-literal-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFFIL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY IX.
       01 N PIC 9 VALUE 1.
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 1.
<<         PERFORM P1 VARYING N FROM IX BY 1.5 UNTIL N > 2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
