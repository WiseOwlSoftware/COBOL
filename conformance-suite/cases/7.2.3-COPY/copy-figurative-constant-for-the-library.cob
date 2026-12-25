      *>--- conformance-case
      *> id: copy-figurative-constant-for-the-library
      *> rules: [SR-7.2.3.3-4, 2014-SR-7.2.2.2-4, 2002-SR-7.1.2.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_library_named_by_a_literal
      *> files: [S23TXT.cpy]
      *> libraries: {ALL: [S23TXT.cpy], LIBA: [S23TXT.cpy],
      *>    LIBB: [S23TXT.cpy]}
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR4 (§2014:7.2.2.2 SR4, §2002:7.1.2.2 SR4): "A
      *> concatenation expression or figurative constant shall not be
      *> specified for literal-1, or literal-2." (2023; the older texts
      *> name literal-3 and literal-4 too.) The marked line writes the
      *> figurative constant ALL "LIBA" as literal-2.
      *> The library ALL is there for the harness, which reads the word
      *> after OF as a library-name.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYLIT2.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY S23TXT.
<<         COPY S23TXT OF ALL "LIBA".
           COPY S23TXT IN "LIBB".
           STOP RUN.
