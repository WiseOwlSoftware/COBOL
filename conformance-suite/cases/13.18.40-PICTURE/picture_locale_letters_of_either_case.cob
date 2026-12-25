      *>--- conformance-case
      *> id: picture_locale_letters_of_either_case
      *> rules: [SR-13.18.40.3-3, 2014-SR-13.18.40.2-3,
      *>    2002-SR-13.16.38.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The rule of the lowercase letters stands under ALL FORMATS;
      *> here it is applied to format 2, the one with the LOCALE phrase.
      *> §2002:13.16.38.2 SR3: "All lowercase letters in
      *> character-string-1 are equivalent to their corresponding
      *> uppercase representations." §2023:13.18.40.3 SR3 and
      *> §2014:13.18.40.2 SR3 state it for the currency symbol, whose
      *> equivalence is that of the SPECIAL-NAMES paragraph (u is the
      *> basic letter U), and for "picture symbols other than currency
      *> symbols". A letter of format 2 is Z or the currency symbol. A
      *> is written zz9.99 and B ZZ9.99, C is written u99 and D U99:
      *> each pair has the same content. E is zz9 with 3 positions, so
      *> its leading zeros are spaces. Fails if a lowercase letter is
      *> refused beside LOCALE, or is taken for text or for another
      *> symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLLOW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC zz9.99 LOCALE SIZE IS 12.
       01  B PIC ZZ9.99 LOCALE SIZE IS 12.
       01  C PIC u99 LOCALE SIZE IS 20.
       01  D PIC U99 LOCALE SIZE IS 20.
       01  E PIC zz9 LOCALE SIZE IS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5.5 TO A B.
           IF A = B AND A NOT = SPACES
               DISPLAY "THE SAME Z"
           ELSE
               DISPLAY "ANOTHER Z"
           END-IF.
           MOVE 42 TO C D.
           IF C = D AND C NOT = SPACES
               DISPLAY "THE SAME CURRENCY SYMBOL"
           ELSE
               DISPLAY "ANOTHER CURRENCY SYMBOL"
           END-IF.
           MOVE 5 TO E.
           DISPLAY "[" E "]".
           STOP RUN.
