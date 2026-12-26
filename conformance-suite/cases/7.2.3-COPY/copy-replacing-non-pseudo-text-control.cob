      *>--- conformance-case
      *> id: copy-replacing-non-pseudo-text-control
      *> rules: [FMT-7.2.3.2]
      *> accept: {from: 2023}
      *> files: [D3P7CW.cpy]
      *> source-format: fixed
      *>---
      *> The control of copy-replacing-non-pseudo-text: the same
      *> operands are pseudo-text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCR01C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY D3P7CW REPLACING ==XX-A== BY ==WS-A==.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY WS-A
           STOP RUN.
