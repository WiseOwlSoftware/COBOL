      *>--- conformance-case
      *> id: pb4309-cobol-words-substitute-intrinsic-name
      *> rules: [GR-7.3.10.4-4]
      *> flag: {kind: syntax, at: {from: 2023}, why: "A
      *>    function-identifier has a function name, and LENGTH is
      *>    none"}
      *> control: cobol_words_substitute_function_name
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR4: "the content of literal-4 shall no longer
      *> be a reserved word, a context-sensitive word, nor an intrinsic
      *> function name within this compilation group."
      *> The name of the function is SIZEOF here. LENGTH is no intrinsic
      *> function name, and no function of the REPOSITORY paragraph
      *> either, so no format of a function-identifier has it.
      *> Fails if the marked line is accepted in silence.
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
<<         COMPUTE N = FUNCTION LENGTH(S)
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
