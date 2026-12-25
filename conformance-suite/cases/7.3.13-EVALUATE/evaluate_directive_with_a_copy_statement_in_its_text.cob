      *>--- conformance-case
      *> id: evaluate_directive_with_a_copy_statement_in_its_text
      *> rules: [SR-7.3.13.3-9, 2014-SR-7.3.10.2-9,
      *>    2002-SR-7.2.10.2-9, FMT-7.3.13.2]
      *> accept: {from: 2002}
      *> files: [P3BEVT.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR9 (§2014:7.3.10.2, §2002:7.2.10.2): without
      *> text-1 and text-2 the phrases of an EVALUATE directive "shall
      *> all be specified in the same library text or all in
      *> source-text". All the phrases stand in the source text; the
      *> library text belongs to text-1. The control of
      *> evaluate-directive-when-in-library-text and
      *> pb1363-evaluate-closed-in-library-text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BEVL.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 2
       >>WHEN 2
           DISPLAY "TWO"
           COPY P3BEVT.
       >>END-EVALUATE
           STOP RUN.
