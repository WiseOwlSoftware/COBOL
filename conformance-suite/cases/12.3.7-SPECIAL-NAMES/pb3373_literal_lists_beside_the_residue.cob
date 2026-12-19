      *>--- conformance-case
      *> id: pb3373_literal_lists_beside_the_residue
      *> rules: [FMT-12.3.5.2, FMT-12.3.6.2, FMT-12.3.7.2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> kb/Work PB3373 - the error production of a closed clause list now opens at a literal as it
      *> does at a word, so a literal LIST that a clause of the list owns (an ALPHABET or CLASS clause's
      *> literals, a level-88 entry's VALUES) could also be read as the clause's end and a foreign run.
      *> The reading that keeps the literals in their clause wins, so this LEGAL program means what it
      *> says.  Under ALPHABET AL-REV, "Z" "Y" and then "X" THRU "A" (ISO 12.3.7.4 GR7 k) 5: the
      *> consecutive native characters, "in either ascending or descending sequence"), B collates
      *> AFTER Y, so B > Y is true; the CLASS HEXDIG set holds 0 to 9 and A to F of the native set
      *> (GR12), so F, its end, is in it under every native set; B is no
      *> vowel and is one of A B C. B > Y holds under every native set: Y
      *> is listed second, and B follows it inside the X THRU A run or in
      *> the residue after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3373PS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL-REV.
       SPECIAL-NAMES.
           ALPHABET AL-REV IS "Z" "Y" "X" THRU "A"
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-C PIC X VALUE "B".
          88 W-VOWEL VALUES "A" "E" "I" "O" "U".
          88 W-EARLY VALUES "A" "B" "C".
       01 W-Y PIC X VALUE "Y".
       01 W-H PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-VOWEL
               DISPLAY "P3373PS VOWEL"
           ELSE
               DISPLAY "P3373PS CONSONANT"
           END-IF.
           IF W-EARLY
               DISPLAY "P3373PS EARLY"
           ELSE
               DISPLAY "P3373PS LATE"
           END-IF.
           IF W-H IS HEXDIG
               DISPLAY "P3373PS HEX"
           ELSE
               DISPLAY "P3373PS NOT-HEX"
           END-IF.
           IF W-C > W-Y
               DISPLAY "P3373PS REVERSED"
           ELSE
               DISPLAY "P3373PS NATIVE"
           END-IF.
           STOP RUN.
