      *>--- conformance-case
      *> id: g2002-alnum-literal-zero-length-quote
      *> rules: [2002-FMT-8.3.1.2.1.1, 2002-SR-8.3.1.2.1.2-1,
      *>    1985-SR-IV.4.2.2.2.1-p1, 1985-FMT-IV.4.2.2.2.1.1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: g2002-alnum-literal-zero-length-quote-control
      *>---
      *> §2002:8.3.1.2.1.1 writes the content of every alphanumeric
      *> literal
      *> in braces, one or more occurrences, and §2002:8.3.1.2.1.2 SR1
      *> requires its length to "be greater than zero": "" on the
      *> DISPLAY
      *> is not a COBOL-2002 literal and the program is refused (the
      *> zero-length literal is a COBOL-2014 addition).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALN02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY ""
           STOP RUN.
