      *>--- conformance-case
      *> id: pb8237-unselected-library-exponentiation
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> files: [PB8237M.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. "The exponentiation
      *> operator shall not be specified." (§2023:7.3.6.2 SR1a;
      *> §2014:7.3.5.1 SR1a; §2002:7.2.5.1 SR1a) The DEFINE directive
      *> stands in the false path of an IF directive of the library
      *> text that PB8237M holds. It is the one violation; the
      *> control is pb8237_unselected_operands_well_formed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237L.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COPY PB8237M.
           DISPLAY "OK".
           STOP RUN.
