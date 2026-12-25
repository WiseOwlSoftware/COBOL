      *>--- conformance-case
      *> id: copy-national-literal-for-the-library
      *> rules: [SR-7.2.3.3-5, 2014-SR-7.2.2.2-5, 2002-SR-7.1.2.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_library_named_by_a_literal
      *> files: [S23TXT.cpy]
      *> libraries: {LIBA: [S23TXT.cpy], LIBB: [S23TXT.cpy]}
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR5 (§2014:7.2.2.2 SR5, §2002:7.1.2.2 SR5):
      *> "Literal-1 and literal-2 shall be alphanumeric literals." The
      *> marked line writes a national literal as literal-2.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYLIT2.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY S23TXT.
<<         COPY S23TXT OF N"LIBA".
           COPY S23TXT IN "LIBB".
           STOP RUN.
