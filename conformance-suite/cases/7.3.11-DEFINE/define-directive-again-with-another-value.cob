      *>--- conformance-case
      *> id: define-directive-again-with-another-value
      *> rules: [SR-7.3.11.3-2, 2014-SR-7.3.9.2-2, 2002-SR-7.2.9.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: define_directive_again_with_override
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.3 SR2: without OFF and OVERRIDE the name "shall
      *> not have been declared previously within the same compilation
      *> group", or the last DEFINE directive of it had OFF or "the same
      *> value". The marked line gives another value.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFTWICE.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
<<     >>DEFINE V AS 2
       >>IF V = 2
           DISPLAY "TWO"
       >>ELSE
           DISPLAY "NOT TWO"
       >>END-IF
           STOP RUN.
