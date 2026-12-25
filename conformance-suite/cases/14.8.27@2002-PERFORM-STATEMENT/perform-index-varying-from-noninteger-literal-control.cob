      *>--- conformance-case
      *> id: perform-index-varying-from-noninteger-literal-control
      *> rules: [1985-SR-VI.6.21.3-7, 2002-SR-14.8.27.2-5,
      *>    2014-SR-14.9.27.2-5, SR-14.9.28.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-index-varying-from-noninteger-literal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFIVL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY IX.
       01 N PIC 9 VALUE 1.
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 VARYING IX FROM 1 BY 1 UNTIL IX > 2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
