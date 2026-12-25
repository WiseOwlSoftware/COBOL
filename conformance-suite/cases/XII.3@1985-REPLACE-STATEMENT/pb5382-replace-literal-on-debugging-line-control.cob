      *>--- conformance-case
      *> id: pb5382-replace-literal-on-debugging-line-control
      *> rules: [1985-GR-XII.3.4-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5382-replace-literal-on-debugging-line: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5382LC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
           REPLACE ==XLIT== BY
           =="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "BBBBBBBBBBBBBBBBBBBB"==.
       MAIN-PARA.
           DISPLAY "START".
           DISPLAY XLIT.
           STOP RUN.
