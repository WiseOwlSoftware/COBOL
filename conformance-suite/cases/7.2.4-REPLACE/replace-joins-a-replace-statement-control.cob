      *>--- conformance-case
      *> id: replace-joins-a-replace-statement-control
      *> rules: [2002-GR-7.1.3.3-9, 2014-GR-7.2.3.3-9, GR-7.2.4.4-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of replace-joins-a-replace-statement:
      *> the replacement joins the word DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPJOINRC.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==(4)== BY ====.
           DISPLAY "START".
<<         DISPL(4)AY "CONTROL".
           DISPLAY "END".
           STOP RUN.
