      *>--- conformance-case
      *> id: 2002-SR-7_1-p2-falsepath-indicator-flagged
      *> rules: [2002-SR-7.1-p2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-7_1-p2-falsepath-indicator-control
      *> source-format: fixed
      *>---
      *> §2002:7.1: "The following elements and the separators required
      *> to distinguish them shall be syntactically correct in the
      *> initial source text and library text: ... fixed and floating
      *> indicators". The false path of the >>IF directive is initial
      *> source text. The marked line has X in the indicator area, which
      *> is none of the fixed indicators (§2002:6.1.1).
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMFPIND.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 2
<<    X    DISPLAY "BAD".
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
