      *>--- conformance-case
      *> id: if_directive_with_a_copy_statement_in_its_text
      *> rules: [SR-7.3.16.3-7, 2014-SR-7.3.14.2-7,
      *>    2002-SR-7.2.13.2-7]
      *> accept: {from: 2002}
      *> files: [P3BIFT.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR7 (§2014:7.3.14.2, §2002:7.2.13.2): "The
      *> phrases of a given IF directive shall be specified all in the
      *> same library text or all in source-text." All the phrases
      *> stand in the source text; the library text belongs to text-1.
      *> The control of if-directive-else-in-library-text and
      *> if-directive-closed-in-library-text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BIFL.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 1
           DISPLAY "TRUE"
           COPY P3BIFT.
       >>END-IF
           STOP RUN.
