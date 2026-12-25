      *>--- conformance-case
      *> id: cobol_words_undefine_a_procedure_name
      *> rules: [GR-7.3.10.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR3: the content of literal-3 "may be used as a
      *> user-defined intrinsic name, data-name or any other
      *> user-defined word". SUBTRACT and MULTIPLY, verbs without the
      *> directives, are the names of a paragraph and of a section here.
      *> Fails if the word still begins a statement at the head of the
      *> paragraph or section, or is no procedure-name after PERFORM.
       >>COBOL-WORDS UNDEFINE "SUBTRACT"
       >>COBOL-WORDS UNDEFINE "MULTIPLY"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103CWP.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM SUBTRACT
           PERFORM MULTIPLY
           DISPLAY "END"
           STOP RUN.
       SUBTRACT.
           DISPLAY "PARAGRAPH".
       MULTIPLY SECTION.
       LAST-P.
           DISPLAY "SECTION".
