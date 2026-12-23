      *>--- conformance-case
      *> id: pb8146-library-literal-replaced
      *> rules: [2002-SR-7.1-p2,
      *>     SR-8.3.5-5,
      *>     2002-SR-8.3.2-5,
      *>     2014-SR-8.3.2-5, 2014-SR-7.2-p2]
      *> files: [PB8146T.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text". The literal of the library text PB8146T begins against
      *> the word TAG, which the REPLACING phrase of the COPY statement
      *> takes away: the library text itself is incorrect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8146L.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COPY PB8146T REPLACING ==TAG== BY ====.
           STOP RUN.
