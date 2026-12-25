      *>--- conformance-case
      *> id: word-after-end-evaluate-of-evaluate-true
      *> rules: [SR-7.3.13.3-7, 2014-SR-7.3.10.2-7,
      *>    2002-SR-7.2.10.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_true_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR7 (§2014:7.3.10.2, §2002:7.2.10.2):
      *> ">>END-EVALUATE shall be specified on a new line and shall be
      *> specified entirely on that line." Here a word follows it on
      *> the line.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTLINES.
       PROCEDURE DIVISION.
       >>DEFINE V AS 2
       MAIN-P.
       >>EVALUATE TRUE
       >>WHEN V = 3
           DISPLAY "THREE"
       >>WHEN V = 1
           DISPLAY "ONE"
       >>WHEN OTHER
           DISPLAY "OTHER"
<<     >>END-EVALUATE JUNK
           STOP RUN.
