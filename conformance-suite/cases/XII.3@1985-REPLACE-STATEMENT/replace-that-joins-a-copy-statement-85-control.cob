      *>--- conformance-case
      *> id: replace-that-joins-a-copy-statement-85-control
      *> rules: [1985-GR-XII.3.4-5]
      *> accept: [85]
      *> files: [RPLCPYT.cpy]
      *> source-format: fixed
      *>---
      *> The control of replace-that-joins-a-copy-statement-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLCPYC.
       PROCEDURE DIVISION.
           REPLACE ==(4)== BY ====.
       P-1.
           DISPLAY "START".
<<         DISPL(4)AY "CONTROL".
           DISPLAY "END".
           STOP RUN.
