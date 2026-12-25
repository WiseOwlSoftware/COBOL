      *>--- conformance-case
      *> id: perform-inline-without-end-perform-control
      *> rules: [1985-SR-VI.6.21.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-inline-without-end-perform:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFNOEND-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM 2 TIMES DISPLAY "A" END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
