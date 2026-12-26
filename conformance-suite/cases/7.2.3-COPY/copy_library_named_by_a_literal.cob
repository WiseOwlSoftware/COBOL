      *>--- conformance-case
      *> id: copy_library_named_by_a_literal
      *> rules: [FMT-7.2.3.2, 2014-FMT-7.2.2.1, 2002-FMT-7.1.2.1,
      *>    SR-7.2.3.3-5, 2014-SR-7.2.2.2-5, 2002-SR-7.1.2.2-5,
      *>    SR-7.2.3.3-4, 2014-SR-7.2.2.2-4, 2002-SR-7.1.2.2-4,
      *>    2002-GR-7.1.2.3-3, 2014-GR-7.2.2.3-3, GR-7.2.3.4-3]
      *> accept: {from: 2002}
      *> files: [S23TXT.cpy]
      *> libraries: {LIBA: [S23TXT.cpy], LIBB: [S23TXT.cpy]}
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.2 (§2014:7.2.2.1, §2002:7.1.2.1): OF or IN
      *> literal-2, an alphanumeric literal, names the COBOL library.
      *> Three libraries hold a text of the same name, each with a line
      *> of its own.
      *> Fails if literal-2 is refused, or if it is ignored (the default
      *> library each time). The control of the tests that write another
      *> literal there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYLIT2.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY S23TXT.
           COPY S23TXT OF "LIBA".
           COPY S23TXT IN "LIBB".
           STOP RUN.
