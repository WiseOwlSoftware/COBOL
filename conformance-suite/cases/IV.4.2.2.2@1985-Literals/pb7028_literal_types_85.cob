      *>--- conformance-case
      *> id: pb7028_literal_types_85
      *> rules: [1985-GR-IV.4.2.2.2-p1, 1985-SR-IV.4.2.2.2.2-1,
      *>    1985-SR-IV.4.2.2.2.3-L3.1, 1985-GR-IV.4.2.2.2.3-7,
      *>    1985-SR-IV.4.2.2.2.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.4.2.2.2 p1 (cite.py: OK): "A literal
      *> is a character-string whose value is implied by an ordered
      *> set of characters of which the literal is composed or by
      *> specification of a reserved word which references a
      *> figurative constant. Every literal belongs to one of two
      *> types: nonnumeric or numeric." §1985:IV.4.2.2.2.2 SR1
      *> (cite.py: OK): "A literal must contain at least one digit."
      *> §1985:IV.4.2.2.2.3 (cite.py: OK): "If the literal is
      *> restricted to a numeric literal, the only figurative constant
      *> permitted is ZERO (ZEROS, ZEROES)." The symbolic-character
      *> figurative constant "Represents one or more of the character
      *> specified as the value of this symbolic-character in the
      *> SYMBOLIC CHARACTERS clause of the SPECIAL-NAMES paragraph"
      *> (§1985:IV.4.2.2.2.3 GR7).
      *> The program uses the nonnumeric literal "AB", the numeric
      *> literals .5, 1.5 and +1.5 (each with a digit; the first has
      *> the decimal point first), the figurative constants ZERO,
      *> ZEROS and ZEROES where a numeric literal is required (ADD),
      *> ALL "AB", and the symbolic-character SC-B (the character at
      *> ordinal position 2 of the alphabet AL-1, B) with and without
      *> ALL.
      *> Derivation: A shows the literal AB. N receives .5 (B shows
      *> 0.5, edited by Z9.9 as space, 0, point, 5). ADD ZERO, ZEROS
      *> and ZEROES each add 0, so C still shows 0.5. ADD +1.5 gives
      *> 2.0 (D). The symbolic-character fills the receiver with its
      *> character: E shows BBBB; with ALL it is the same, BBBB (F);
      *> ALL "AB" repeated and cut to four characters is ABAB (G).
      *> In a DISPLAY statement the symbolic-character is associated
      *> with no data item, so it is one character
      *> (§1985:IV.4.2.2.2.3 GRL2.2): [B] (H).
      *> How it can fail: a compiler that rejects a numeric literal
      *> beginning with the decimal point, ZEROES or ZEROS where a
      *> numeric literal is required, or fills with only one symbolic
      *> character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028LIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL-1 IS "A" "B" "C"
           SYMBOLIC CHARACTERS SC-B IS 2 IN AL-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N    PIC 99V9 VALUE 0.
       01  ED   PIC Z9.9.
       01  FOUR PIC X(4).
       01  TWO  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO TWO.
           DISPLAY "A " TWO.
           MOVE .5 TO N.
           MOVE N TO ED.
           DISPLAY "B " ED.
           ADD ZERO TO N.
           ADD ZEROS TO N.
           ADD ZEROES TO N.
           MOVE N TO ED.
           DISPLAY "C " ED.
           ADD +1.5 TO N.
           MOVE N TO ED.
           DISPLAY "D " ED.
           MOVE SC-B TO FOUR.
           DISPLAY "E " FOUR.
           MOVE ALL SC-B TO FOUR.
           DISPLAY "F " FOUR.
           MOVE ALL "AB" TO FOUR.
           DISPLAY "G " FOUR.
           DISPLAY "H [" SC-B "]".
           STOP RUN.
