      *>--- conformance-case
      *> id: perform-procedure-with-end-perform-control
      *> rules: [1985-SR-VI.6.21.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-procedure-with-end-perform:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFEND-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 VARYING N FROM 1 BY 1 UNTIL N > 1.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
