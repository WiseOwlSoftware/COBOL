      *>--- conformance-case
      *> id: g2002-replace-pseudo-text-delimiter-split
      *> rules: [2002-SR-6.3.1-p3, 2014-SR-6.4.1-p3]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2002-replace-pseudo-text-delimiter-split-control
      *> source-format: fixed
      *>---
      *> The pseudo-text delimiter is a multiple-character separator; its
      *> two characters stand on two lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITSEP.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
<<PLACE =
 = "A" == BY ==
"B" ==.
DISPLAY "A".
STOP RUN.
