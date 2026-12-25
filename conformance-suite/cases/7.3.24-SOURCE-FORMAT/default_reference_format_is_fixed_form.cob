      *>--- conformance-case
      *> id: default_reference_format_is_fixed_form
      *> rules: [2002-GR-7.2.18.2-2, 2014-GR-7.3.19.2-2,
      *>    GR-7.3.24.3-2]
      *> accept: {from: 2002}
      *> source-format: default
      *>---
      *> §2023:7.3.24.3 GR2: "The default reference format of a
      *> compilation group is fixed form."
      *> The compiler is told no reference format and the text has no
      *> SOURCE FORMAT directive. The text is in fixed form only: the
      *> sequence number area holds words, and a comment line has its
      *> asterisk in column 7 after them.
      *> Fails if a compiler reads such a text in free form unless it
      *> is told otherwise.
STOP   IDENTIFICATION DIVISION.
RUN    PROGRAM-ID. DEFFIXED.
WORDS  PROCEDURE DIVISION.
MOVE A MAIN-P.
ZZZZZZ*    DISPLAY "A COMMENT LINE"
CLOSE      DISPLAY "FIXED FORM"
OPEN       STOP RUN.
