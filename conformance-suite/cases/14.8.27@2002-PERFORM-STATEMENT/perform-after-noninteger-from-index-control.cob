      *>--- conformance-case
      *> id: perform-after-noninteger-from-index-control
      *> rules: [1985-SR-VI.6.21.3-8, 2002-SR-14.8.27.2-6,
      *>    2014-SR-14.9.27.2-6, SR-14.9.28.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-after-noninteger-from-index:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFAFI-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY IX.
       01 N PIC 9 VALUE 1.
       01 M PIC 9 VALUE 1.
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 1.
           PERFORM P1 VARYING N FROM 1 BY 1 UNTIL N > 2
               AFTER M FROM IX BY 1 UNTIL M > 2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
