      *>--- conformance-case
      *> id: pb8238-unselected-library-zero-length
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> files: [PB8238M.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1 (§2014:7.2; §2023:7.2.1): "The following
      *> elements and the separators required to distinguish
      *> them shall be syntactically correct in the initial
      *> source text and library text", alphanumeric, boolean,
      *> and national literals among them. It stands in library
      *> text, in the false path of an IF directive. The source
      *> holds a zero-length alphanumeric literal, which the
      *> standard has from 2014 (§2014:8.3.1.2); one of 2002
      *> has at least one character between its delimiters
      *> (§2002:8.3.1.2.1.2 SR1). It is the one violation; the
      *> control is pb8238_unselected_literals_from_2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8238E.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COPY PB8238M.
           DISPLAY "OK".
           STOP RUN.
