      *>--- conformance-case
      *> id: copy-replacing-joins-a-copy-statement-85-control
      *> rules: [1985-GR-XII.2.4-12]
      *> accept: [85]
      *> files: [CPYJC85.cpy]
      *> source-format: fixed
      *>---
      *> The control of copy-replacing-joins-a-copy-statement-85:
      *> the replacement joins the word DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPJOIN85C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           COPY CPYJC85 REPLACING ==(4)== BY ====.
           DISPLAY "END".
           STOP RUN.
