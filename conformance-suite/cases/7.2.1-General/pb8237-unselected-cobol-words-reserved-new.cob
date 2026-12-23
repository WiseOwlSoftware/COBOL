      *>--- conformance-case
      *> id: pb8237-unselected-cobol-words-reserved-new
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. The word that RESERVE
      *> names "shall not be a reserved word, a context-sensitive
      *> word, nor an intrinsic function-name" (§2023:7.3.10.3 SR4),
      *> and MOVE is reserved. The COBOL-WORDS directive stands
      *> before the program, in the false path of an IF directive. It
      *> is the one violation; the control is
      *> pb8237_unselected_directives_of_2023.
       >>IF 1 = 2
       >>COBOL-WORDS RESERVE "MOVE"
       >>END-IF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237Q.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "OK".
           STOP RUN.
