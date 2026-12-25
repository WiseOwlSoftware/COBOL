      *>--- conformance-case
      *> id: 2002-SR-7_1-p2-falsepath-directive-flagged
      *> rules: [2002-SR-7.1-p2, 2014-SR-7.2-p2, SR-7.2.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-7_1-p2-falsepath-directive-control
      *> source-format: fixed
      *>---
      *> §2002:7.1: "The following elements and the separators required
      *> to distinguish them shall be syntactically correct in the
      *> initial source text and library text: ... compiler directives".
      *> The false path of the >>IF directive is initial source text.
      *> The marked DEFINE directive has no compilation-variable-name
      *> (§2002:7.2.9.1).
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMFPDIR.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 2
<<     >>DEFINE AS 1
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
