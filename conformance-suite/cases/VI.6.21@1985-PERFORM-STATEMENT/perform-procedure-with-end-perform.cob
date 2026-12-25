      *>--- conformance-case
      *> id: perform-procedure-with-end-perform
      *> rules: [1985-SR-VI.6.21.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: perform-procedure-with-end-perform-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM P1 VARYING N FROM 1 BY 1 UNTIL N > 1 END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
