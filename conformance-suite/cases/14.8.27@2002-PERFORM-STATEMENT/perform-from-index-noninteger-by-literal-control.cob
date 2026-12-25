      *>--- conformance-case
      *> id: perform-from-index-noninteger-by-literal-control
      *> rules: [2002-SR-14.8.27.2-6, 2014-SR-14.9.27.2-6,
      *>    SR-14.9.28.3-5, 1985-SR-VI.6.21.3-8]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-from-index-noninteger-by-literal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFFIL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY IX.
       01 N PIC 9 VALUE 1.
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 1.
           PERFORM P1 VARYING N FROM IX BY 1 UNTIL N > 2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
