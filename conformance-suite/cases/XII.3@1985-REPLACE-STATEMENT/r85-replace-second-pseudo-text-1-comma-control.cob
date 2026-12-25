      *>--- conformance-case
      *> id: r85-replace-second-pseudo-text-1-comma-control
      *> rules: [1985-SR-XII.3.3-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-replace-second-pseudo-text-1-comma: the
      *> pseudo-text-1 of the second pair is a word, which the
      *> DISPLAY statement holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607RPC.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==QA== BY ==QB== ==QD== BY =="DONE"==.
           DISPLAY QD.
           STOP RUN.
