      *>--- conformance-case
      *> id: when-directive-after-other-text
      *> rules: [SR-7.3.13.3-3, 2014-SR-7.3.10.2-3, 2002-SR-7.2.10.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR3 (§2014:7.3.10.2, §2002:7.2.10.2): ">>WHEN
      *> operand-2 [THROUGH operand-3] shall begin on a new line and
      *> shall be specified entirely on that line." Here it follows a
      *> statement on one line.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 1 + 1
       >>WHEN 3 THROUGH 4
<<         DISPLAY "MORE" >>WHEN 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
