      *>--- conformance-case
      *> id: each_character_has_one_ordinal_position
      *> rules: [2002-GR-12.2.6.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.3 GR6: the implementor orders the characters
      *> of the native sets, "associating each character with an
      *> ordinal position within the character set". Which position
      *> a character has is the implementor's; that each position
      *> has its character and each character its position is not.
      *> CHAR gives the character at a position and ORD the
      *> position of a character, so ORD of CHAR of n is n. It is
      *> shown for the first position, which every set has, how
      *> many others it has being the implementor's; the same for
      *> CHAR-NATIONAL.
      *> Fails if positions are counted from zero or if CHAR and
      *> ORD do not use the same positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDPOS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION ORD (FUNCTION CHAR (1)) = 1
               DISPLAY "ALPHANUMERIC 1"
           ELSE
               DISPLAY "WRONG: ALPHANUMERIC 1"
           END-IF
           IF FUNCTION ORD (FUNCTION CHAR-NATIONAL (1)) = 1
               DISPLAY "NATIONAL 1"
           ELSE
               DISPLAY "WRONG: NATIONAL 1"
           END-IF
           STOP RUN.
