      *>--- conformance-case
      *> id: separate-program-names-alphabet-85
      *> rules: [1985-SR-X.1.3.8-p5, 1985-SR-X.1.3.8-L4.1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: separate-program-names-alphabet-85-control
      *>---
      *> §1985:X.1.3.8 p5: "may be referenced only by statements and
      *> entries either in that program which contains a Configuration
      *> Section or in any program contained within that program"
      *> The second program is compiled separately and names the
      *> alphabet-name ALPH, which only the first program declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCFAA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH IS STANDARD-1
           SYMBOLIC CHARACTERS STAR IS 43 IN ALPH
           CLASS VOWEL IS "A" "E" "I" "O" "U".
       PROCEDURE DIVISION.
       P-1.
           CALL "XCFAB".
           STOP RUN.
       END PROGRAM XCFAA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCFAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         PROGRAM COLLATING SEQUENCE IS ALPH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "E".
       PROCEDURE DIVISION.
       P-2.
           MOVE "V" TO W.
           DISPLAY "SECOND " W.
           EXIT PROGRAM.
       END PROGRAM XCFAB.
