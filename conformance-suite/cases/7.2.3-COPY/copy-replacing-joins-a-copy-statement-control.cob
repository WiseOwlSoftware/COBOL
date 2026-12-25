      *>--- conformance-case
      *> id: copy-replacing-joins-a-copy-statement-control
      *> rules: [GR-7.2.3.4-13, 2014-GR-7.2.2.3-14, 2002-GR-7.1.2.3-15]
      *> accept: {from: 2002}
      *> files: [CPYJOINC.cpy]
      *> source-format: fixed
      *>---
      *> The control of copy-replacing-joins-a-copy-statement:
      *> the replacement joins the word DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPJOINC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           COPY CPYJOINC REPLACING ==(4)== BY ====.
           DISPLAY "END".
           STOP RUN.
