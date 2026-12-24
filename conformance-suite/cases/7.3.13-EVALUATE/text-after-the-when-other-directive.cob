      *>--- conformance-case
      *> id: text-after-the-when-other-directive
      *> rules: [SR-7.3.13.3-5, SR-7.3.13.3-6, 2014-SR-7.3.10.2-5,
      *>    2002-SR-7.2.10.2-5, 2014-SR-7.3.10.2-6, 2002-SR-7.2.10.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR5: ">>WHEN OTHER shall begin on a new line and
      *> shall be specified entirely on that line." SR6: "Text-2 shall
      *> begin on a new line." Here it follows the word OTHER.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 1 + 1
       >>WHEN 3 THROUGH 4
           DISPLAY "MORE"
       >>WHEN 2
           DISPLAY "TWO"
<<     >>WHEN OTHER DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
