      *>--- conformance-case
      *> id: g2023-display-directive-after-text-control
      *> rules: [SR-7.3.12.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of g2023-display-directive-after-text:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPNLNBK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
       >>DISPLAY "BBB"
           STOP RUN.
