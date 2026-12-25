      *>--- conformance-case
      *> id: pb7029-symbolic-characters-class-currency-85
      *> rules: [1985-SR-VI.4.5.3-5, 1985-SR-VI.4.5.3-7, 1985-SR-VI.4.5.3-8,
      *>    1985-SR-VI.4.5.3-9, 1985-SR-VI.4.5.3-10, 1985-SR-VI.4.5.3-11,
      *>    1985-SR-VI.4.5.3-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR8, "The first symbolic-character-1 is paired with the first integer-1; the second
      *> symbolic-character-1 is paired with the second integer-1", SR9, one integer-1 for each
      *> symbolic-character-1, SR7, each symbolic-character-1 appears once, SR10, "The ordinal position
      *> specified by integer-1 must exist in the native character set. If the IN phrase is specified, the
      *> ordinal position must exist in the character set named by alphabet-name-2". §1985:VI.4.5.4 GR8,
      *> without IN the symbolic character is the character at ordinal position integer-1 of the native
      *> character set; with IN, integer-1 is the ordinal position in alphabet-name-2's set, and
      *> §1985:VI.4.5.4 GR4d 1 and 2, in an alphabet named by literals the order of the literals gives
      *> the ordinal numbers: AB below is "X" 1, "Y" 2, "Z" 3. §1985:VI.4.5.3 SR5, no literal of the
      *> ALPHABET and CLASS clauses is a symbolic-character figurative constant; SR11 a, CLASS literals,
      *> if numeric, unsigned integers from one to the size of the native set, and b, a nonnumeric
      *> literal with THRU one character long; SR12, literal-6 of CURRENCY SIGN is not a figurative
      *> constant.
      *> Expected values:
      *> - SC-1 and SC-2 are ordinal positions 1 and 2, positions every native set has, and two ordinal
      *>   positions are two characters: a field holding SC-1 differs from one holding SC-2, "POS-OK".
      *> - SC-Y SC-Z are ordinals 2 and 3 of AB, "Y" and "Z", the characters named by the literals of AB,
      *>   and SC-P SC-Q, written in the reverse order 3 1, are "Z" and "X": pairing by position gives
      *>   "[YZ]" and "[ZX]".
      *> - SC-M IS 3 SC-N IS 1 are two groups of one clause: "Z" and "X" of AB, "[GROUPS]". A compiler
      *>   that starts again with the first integer for the second group gives SC-N "Z".
      *> - W3 holds SC-1 and SC-2, both of class LOW-ORD (ordinals 1 THRU 2): "ORD-CLASS-OK".
      *> - "A" and "C" are the end characters of the class ENDS ("A" THRU "C"): "ENDS-OK".
      *> - the currency symbol "#" of PIC #99 shows before the digits: 5 edits to "#05".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYMCLSCUR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AB IS "X" "Y" "Z"
           SYMBOLIC CHARACTERS SC-1 SC-2 ARE 1 2
           SYMBOLIC CHARACTERS SC-Y SC-Z IS 2 3 IN AB
           SYMBOLIC CHARACTERS SC-P SC-Q ARE 3 1 IN AB
           SYMBOLIC CHARACTERS SC-M IS 3 SC-N IS 1 IN AB
           CLASS LOW-ORD IS 1 THRU 2
           CLASS ENDS IS "A" THRU "C"
           CURRENCY SIGN IS "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X.
       01  W2 PIC X.
       01  W3 PIC XX.
       01  ED PIC #99.
       PROCEDURE DIVISION.
       P1.
           MOVE SC-1 TO W1.
           MOVE SC-2 TO W2.
           IF W1 NOT = W2
               DISPLAY "POS-OK"
           ELSE
               DISPLAY "POS-BAD".
           MOVE SC-Y TO W1.
           MOVE SC-Z TO W2.
           IF W1 = "Y" AND W2 = "Z"
               DISPLAY "[YZ]"
           ELSE
               DISPLAY "[YZ] BAD".
           MOVE SC-1 TO W3 (1:1).
           MOVE SC-2 TO W3 (2:1).
           IF W3 IS LOW-ORD
               DISPLAY "ORD-CLASS-OK"
           ELSE
               DISPLAY "ORD-CLASS-BAD".
           MOVE SC-P TO W1.
           MOVE SC-Q TO W2.
           IF W1 = "Z" AND W2 = "X"
               DISPLAY "[ZX]"
           ELSE
               DISPLAY "[ZX] BAD".
           MOVE SC-M TO W1.
           MOVE SC-N TO W2.
           IF W1 = "Z" AND W2 = "X"
               DISPLAY "[GROUPS]"
           ELSE
               DISPLAY "[GROUPS] BAD".
           MOVE "AC" TO W3.
           IF W3 IS ENDS
               DISPLAY "ENDS-OK"
           ELSE
               DISPLAY "ENDS-BAD".
           MOVE 5 TO ED.
           DISPLAY ED.
           STOP RUN.
