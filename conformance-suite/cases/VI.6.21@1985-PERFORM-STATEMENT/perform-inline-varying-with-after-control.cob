      *>--- conformance-case
      *> id: perform-inline-varying-with-after-control
      *> rules: [1985-SR-VI.6.21.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-inline-varying-with-after:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINAF-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 VARYING N FROM 1 BY 1 UNTIL N > 1 AFTER M
           FROM 1 BY 1 UNTIL M > 1 .
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
