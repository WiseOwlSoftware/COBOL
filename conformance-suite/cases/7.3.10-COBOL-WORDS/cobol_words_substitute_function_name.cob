      *>--- conformance-case
      *> id: cobol_words_substitute_function_name
      *> rules: [GR-7.3.10.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR4: "the COBOL word that is the content of
      *> literal-5 shall be used in any syntax where the COBOL word that
      *> is the content of literal-4 is documented as required or
      *> optional." LENGTH is the name of an intrinsic function; SIZEOF
      *> names it here. S has 4 characters.
      *> The control of pb4309-cobol-words-substitute-intrinsic-name.
       >>COBOL-WORDS SUBSTITUTE "LENGTH" BY "SIZEOF"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWSUBFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4).
       01 N PIC 9.
       01 N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION SIZEOF(S)
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
