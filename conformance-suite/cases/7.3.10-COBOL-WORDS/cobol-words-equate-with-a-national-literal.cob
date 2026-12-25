      *>--- conformance-case
      *> id: cobol-words-equate-with-a-national-literal
      *> rules: [SR-7.3.10.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: cobol_words_equate_and_substitute_well_formed
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR2: "Each literal shall be an alphanumeric
      *> literal". Literal-2, the one after WITH, is national.
      *> Fails if the marked line is accepted in silence.
<<     >>COBOL-WORDS EQUATE "REMOVAL" WITH N"ZQX"
       >>COBOL-WORDS SUBSTITUTE "REWIND" BY "ZQY"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWEN.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
