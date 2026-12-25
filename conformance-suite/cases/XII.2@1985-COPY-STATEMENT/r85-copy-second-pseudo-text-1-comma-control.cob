      *>--- conformance-case
      *> id: r85-copy-second-pseudo-text-1-comma-control
      *> rules: [1985-SR-XII.2.3-9]
      *> accept: [85]
      *> files: [PDTEXT.cpy]
      *> source-format: fixed
      *>---
      *> The control of r85-copy-second-pseudo-text-1-comma: the
      *> pseudo-text-1 of the second pair is a word. No pair matches
      *> the library text, which is a DISPLAY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607CPC.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PDTEXT REPLACING ==QA== BY ==QB== ==QD== BY ==QC==.
           STOP RUN.
