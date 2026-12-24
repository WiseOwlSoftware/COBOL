      *>--- conformance-case
      *> id: suite23-one-word-in-two-cobol-words-directives
      *> rules: [SR-7.3.10.3-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: SR-7_3_10_3-5
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR5: "The same COBOL word shall not be contained
      *> in a literal in more than one COBOL-WORDS directive within a
      *> single compilation group." The second directive has the word of
      *> the first. The control has another word there.
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS UNDEFINE "REMOVAL"
<<     >>COBOL-WORDS UNDEFINE "REMOVAL"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWORDS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REMOVAL PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY REMOVAL
           STOP RUN.
