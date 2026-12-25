      *>--- conformance-case
      *> id: evaluate-directive-when-in-library-text
      *> rules: [SR-7.3.13.3-9, 2014-SR-7.3.10.2-9,
      *>    2002-SR-7.2.10.2-9, FMT-7.3.13.2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_with_a_copy_statement_in_its_text
      *> files: [P3BEVW.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR9 (§2014:7.3.10.2, §2002:7.2.10.2): without
      *> text-1 and text-2 the phrases of an EVALUATE directive "shall
      *> all be specified in the same library text or all in
      *> source-text". The EVALUATE and the END-EVALUATE phrase stand
      *> in the source text, and the marked line of the library text is
      *> a WHEN phrase of the same directive.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BEVL.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 2
       >>WHEN 2
           DISPLAY "TWO"
           COPY P3BEVW.
       >>END-EVALUATE
           STOP RUN.
