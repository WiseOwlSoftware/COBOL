      *>--- conformance-case
      *> id: pb8237-unselected-cobol-words-no-such-word
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. The word that
      *> UNDEFINE names "shall be a reserved word, a
      *> context-sensitive word, or an intrinsic function name"
      *> (§2023:7.3.10.3 SR3), and WIBBLE is none. The COBOL-WORDS
      *> directive stands before the program, in the false path of an
      *> IF directive. It is the one violation; the control is
      *> pb8237_unselected_directives_of_2023.
       >>IF 1 = 2
       >>COBOL-WORDS UNDEFINE "WIBBLE"
       >>END-IF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237P.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "OK".
           STOP RUN.
