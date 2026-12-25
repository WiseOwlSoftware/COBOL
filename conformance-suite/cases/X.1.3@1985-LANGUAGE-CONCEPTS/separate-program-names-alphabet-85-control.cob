      *>--- conformance-case
      *> id: separate-program-names-alphabet-85-control
      *> rules: [1985-SR-X.1.3.8-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of separate-program-names-alphabet-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCFAAC.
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
       END PROGRAM XCFAAC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCFAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           .
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "E".
       PROCEDURE DIVISION.
       P-2.
           MOVE "V" TO W.
           DISPLAY "SECOND " W.
           EXIT PROGRAM.
       END PROGRAM XCFAB.
