      *>--- conformance-case
      *> id: if-directive-closed-in-library-text
      *> rules: [SR-7.3.16.3-7, 2014-SR-7.3.14.2-7,
      *>    2002-SR-7.2.13.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: if_directive_with_a_copy_statement_in_its_text
      *> files: [P3BIFX.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR7 (§2014:7.3.14.2, §2002:7.2.13.2): "The
      *> phrases of a given IF directive shall be specified all in the
      *> same library text or all in source-text." The directive begins
      *> in the source text, and the marked line of the library text
      *> ends it.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BIFL.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 1
           DISPLAY "TRUE"
           COPY P3BIFX.
           STOP RUN.
