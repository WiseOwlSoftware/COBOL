      *>--- conformance-case
      *> id: g2002-replace-pseudo-text-delimiter-split-control
      *> rules: [2002-SR-6.3.1-p3, 2014-SR-6.4.1-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2002-replace-pseudo-text-delimiter-split:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITSEPK.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
REPLACE ==
 "A" == BY ==
"B" ==.
DISPLAY "A".
STOP RUN.
