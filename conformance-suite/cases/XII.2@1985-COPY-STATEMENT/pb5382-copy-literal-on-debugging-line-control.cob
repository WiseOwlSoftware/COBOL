      *>--- conformance-case
      *> id: pb5382-copy-literal-on-debugging-line-control
      *> rules: [1985-GR-XII.2.4-9]
      *> files: [PB5382LL.cpy]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5382-copy-literal-on-debugging-line: the same
      *> program with a literal that fits on the debugging line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5382KC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           COPY PB5382LL REPLACING ==XLIT== BY
           =="AB"==.
           STOP RUN.
