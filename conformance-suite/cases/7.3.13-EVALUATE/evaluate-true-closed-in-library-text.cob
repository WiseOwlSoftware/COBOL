      *>--- conformance-case
      *> id: evaluate-true-closed-in-library-text
      *> rules: [SR-7.3.13.3-9, 2014-SR-7.3.10.2-9, 2002-SR-7.2.10.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_true_directive_each_phrase_on_its_line
      *> files: [P3BEVE.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR9 (§2014:7.3.10.2, §2002:7.2.10.2) stands
      *> under ALL FORMATS: without text-1 and text-2 the phrases of an
      *> EVALUATE directive "shall all be specified in the same library
      *> text or all in source-text". The EVALUATE TRUE and the WHEN
      *> phrase (format 2) stand in the source text, and the marked line
      *> of the library text ends the directive.
      *> Fails if the marked line is accepted in silence: a compiler
      *> that applies the rule to format 1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103EVT.
       PROCEDURE DIVISION.
       >>DEFINE V AS 2
       MAIN-P.
       >>EVALUATE TRUE
       >>WHEN V = 2
           DISPLAY "TWO"
           COPY P3BEVE.
           STOP RUN.
