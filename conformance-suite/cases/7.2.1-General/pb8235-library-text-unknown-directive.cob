      *>--- conformance-case
      *> id: pb8235-library-text-unknown-directive
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> files: [PB8235L.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives and floating indicators among
      *> them. WIBBLE is no compiler-directive word (§2023:8.12;
      *> §2014:8.12; §2002:8.12), so the line is no directive. It
      *> stands in the false path of an IF directive of the library
      *> text that PB8235L holds. It is the one violation; the
      *> control is pb8235_unselected_text_is_not_read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235G.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COPY PB8235L.
           DISPLAY "OK".
           STOP RUN.
