      *>--- conformance-case
      *> id: perform-inline-without-end-perform
      *> rules: [1985-SR-VI.6.21.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: perform-inline-without-end-perform-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFNOEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM 2 TIMES DISPLAY "A".
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
