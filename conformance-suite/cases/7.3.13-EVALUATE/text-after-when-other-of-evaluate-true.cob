      *>--- conformance-case
      *> id: text-after-when-other-of-evaluate-true
      *> rules: [SR-7.3.13.3-5, 2014-SR-7.3.10.2-5,
      *>    2002-SR-7.2.10.2-5, SR-7.3.13.3-6, 2014-SR-7.3.10.2-6,
      *>    2002-SR-7.2.10.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_true_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR5 (§2014:7.3.10.2, §2002:7.2.10.2): ">>WHEN
      *> OTHER shall begin on a new line and shall be specified
      *> entirely on that line." SR6 (§2014:7.3.10.2, §2002:7.2.10.2):
      *> "Text-2 shall begin on a new line." Here text-2 begins on the
      *> line of the phrase.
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
<<     >>WHEN OTHER DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
