      *>--- conformance-case
      *> id: class_character_in_an_alphabet_is_the_character
      *> rules: [2002-GR-12.2.6.3-12, 2014-GR-12.3.6.3-12,
      *>    GR-12.3.7.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR12 (§2014:12.3.6.3 GR12, §2002:12.2.6.3
      *> GR12): the value of a literal of the CLASS clause specifies
      *> a) "When the literal is numeric, the ordinal number of a
      *> character", b) "Otherwise, the actual character within the
      *> relevant native character set or, when the IN phrase is
      *> specified, within the character set referenced by
      *> alphabet-name-4".
      *> In AL the character C has the position 1, B 2 and A 3. So
      *> CHAR-A, "A" IN AL, is the character A and no other, and ORD-1,
      *> 1 IN AL, is the character C and no other.
      *> Fails if a character written with IN goes through the position
      *> table: A would then give C, or no character of AL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSINCHR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "C" "B" "A"
           CLASS CHAR-A IS "A" IN AL
           CLASS ORD-1 IS 1 IN AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM-A PIC X VALUE "A".
       01  ITEM-C PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           IF ITEM-A IS CHAR-A
               DISPLAY "A IS THE CHARACTER A"
           ELSE
               DISPLAY "A IS NOT THE CHARACTER A"
           END-IF
           IF ITEM-C IS CHAR-A
               DISPLAY "C IS THE CHARACTER A"
           ELSE
               DISPLAY "C IS NOT THE CHARACTER A"
           END-IF
           IF ITEM-C IS ORD-1
               DISPLAY "C HAS THE POSITION 1"
           ELSE
               DISPLAY "C HAS ANOTHER POSITION"
           END-IF
           IF ITEM-A IS ORD-1
               DISPLAY "A HAS THE POSITION 1"
           ELSE
               DISPLAY "A HAS ANOTHER POSITION"
           END-IF
           STOP RUN.
