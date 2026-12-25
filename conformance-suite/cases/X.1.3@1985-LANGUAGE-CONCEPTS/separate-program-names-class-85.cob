      *>--- conformance-case
      *> id: separate-program-names-class-85
      *> rules: [1985-SR-X.1.3.8-p5, 1985-GR-VI.4.5.4-1,
      *>    1985-SR-X.1.3.8-L4.2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the source text
      *>    has the class condition and no such class-name"}
      *> control: separate-program-names-class-85-control
      *>---
      *> §1985:X.1.3.8 p5: "may be referenced only by statements and
      *> entries either in that program which contains a Configuration
      *> Section or in any program contained within that program"
      *> The second program is compiled separately and names the
      *> class-name VOWEL, which only the first program declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCFCA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH IS STANDARD-1
           SYMBOLIC CHARACTERS STAR IS 43 IN ALPH
           CLASS VOWEL IS "A" "E" "I" "O" "U".
       PROCEDURE DIVISION.
       P-1.
           CALL "XCFCB".
           STOP RUN.
       END PROGRAM XCFCA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCFCB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "E".
       PROCEDURE DIVISION.
       P-2.
<<         IF W IS VOWEL MOVE "V" TO W.
           DISPLAY "SECOND " W.
           EXIT PROGRAM.
       END PROGRAM XCFCB.
