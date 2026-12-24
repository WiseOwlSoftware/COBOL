      *>--- conformance-case
      *> id: suite14_symbolic_character_scope_control
      *> rules: [2002-SR-8.4.5-p5, 2014-SR-8.4.5-p5, SR-8.4.6.1-p4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of suite14-symbolic-character-out-of-scope.
      *> §2014:8.4.5 (§2002:8.4.5, §2023:8.4.6.1): a symbolic-character
      *> may be referenced in the source element whose configuration
      *> section declares it "or in any source element contained within
      *> that source element".
      *> The program contained in the first one references the word the
      *> first declares. The last program, not contained, declares and
      *> references a word of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9670171.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1
           SYMBOLIC CHARACTERS ST IS 43 IN ASC.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "IW9670171"
           CALL "SW9670171"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IW9670171.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ST TO R
           DISPLAY R
           GOBACK.
       END PROGRAM IW9670171.
       END PROGRAM W9670171.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SW9670171.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AS2 IS STANDARD-1
           SYMBOLIC CHARACTERS S2 IS 44 IN AS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE S2 TO R
           DISPLAY R
           GOBACK.
       END PROGRAM SW9670171.
