      *>--- conformance-case
      *> id: perform-inline-varying-with-after
      *> rules: [1985-SR-VI.6.21.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: perform-inline-varying-with-after-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINAF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM VARYING N FROM 1 BY 1 UNTIL N > 1 AFTER M
           FROM 1 BY 1 UNTIL M > 1 DISPLAY "A" END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
