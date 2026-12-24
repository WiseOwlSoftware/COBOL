      *>--- conformance-case
      *> id: pb1557_full_alphabet_ordinals_85
      *> rules: [SR-12.3.7.3-14, GR-12.3.7.4-7, 1985-SR-VI.4.5.3-3,
      *>    1985-SR-VI.4.5.3-4]
      *> accept: [85, 2002]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: ALPHABET AREV IS 65536 THRU 1 is legal only where
      *> the native alphanumeric character set ('the computer's
      *> alphanumeric coded character set', 4.130, the implementor's
      *> choice) has at least 65,536 characters (§2002:12.2.6.2 SR14b.1
      *> and SR14b.4; §2002:12.2.6.3 GR7k.1a). WiseOwl's native set is
      *> the 65,536 UTF-16 code units; GnuCOBOL's is 256 single-byte
      *> characters, so its diagnostic 'invalid character values in
      *> alphabet AREV' is this syntax rule applied to its own native
      *> set. Every expected line (ORD-A=65471, ORD-HV=65536, ...)
      *> depends on that implementor-defined set size.
      *> kb/Work PB1557 - an ALPHABET literal phrase that names EVERY
      *> native character, used as the program collating sequence.
      *>
      *> ISO 12.3.7.3 SR14 b4 (cite.py --check OK 12.3.7.3 14)): "The
      *> number of characters specified shall not exceed the number of
      *> characters in the native alphanumeric character set" - EQUAL is
      *> legal. The native set is the 65,536 UTF-16 code units (D-N1),
      *> ordinal n = code unit n-1 (DOC-A.1-8), so 65536 THRU 1 names
      *> every character, descending (12.3.7.4 GR7 k5 - "may specify
      *> characters of the native character set in either ascending or
      *> descending sequence"; cite.py OK 12.3.7.4 7) 2.). GR7 k2 ("The
      *> order in which the literals appear ... specifies, in ascending
      *> sequence, the ordinal number of the character") puts native
      *> ordinal n at position 65537-n.
      *>
      *> WHY EACH LEG CAN FAIL: the binder counted the positions in a
      *> 16-bit counter, which wrapped 65,536 to 0, so the table claimed
      *> an EMPTY specified block. CHAR then read every position as an
      *> "unspecified" one and SYMBOLIC CHARACTERS ... IN found no
      *> ordinal at all. Before the fix this program was REJECTED
      *> (COBOL1670 on the SYMBOLIC CHARACTERS clause); without that
      *> clause it ran and printed CHAR-65471=" " and RT66=65504.
      *>
      *>   ORD("A")   (15.70.1 - "the ordinal position of argument-1 in
      *>              the program collating sequence"): "A" = native
      *>              ordinal 66 -> 65537-66           -> ORD-A=65471
      *>   CHAR(65471) (15.15.4 1) - "the character ... having the
      *>              ordinal position specified")      -> CHAR-65471=A
      *>   ORD(CHAR(66)) - the round trip              -> RT66=   66
      *>   S66 IS 66 IN AREV (12.3.7.4 GR11 b - "the coded character at
      *>              ordinal position integer-1" of AREV's set, whose
      *>              ordinals are its collating positions, DOC-A.1-186):
      *>              native ordinal 65471 (U+FFBE); its position under
      *>              AREV is 66                         -> ORD-S66=   66
      *>   "B" < "A" under AREV (8.8.4.2.7), native says N -> B-LT-A=Y
      *>   HIGH-VALUE (12.3.7.4 GR8 - "The character that has the highest
      *>              ordinal position in the program collating sequence")
      *>              = U+0000, the last position        -> ORD-HV=65536
      *>   LOW-VALUE (GR9) = U+FFFF, position 1         -> ORD-LV=    1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1557F85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS AREV.
       SPECIAL-NAMES.
           ALPHABET AREV IS 65536 THRU 1
           SYMBOLIC CHARACTERS S66 IS 66 IN AREV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC 9(5).
       01 W    PIC X.
       01 W-A  PIC X VALUE "A".
       01 W-B  PIC X VALUE "B".
       01  R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ORD("A")
           MOVE R TO R-E
           DISPLAY "ORD-A=" R-E
           MOVE FUNCTION CHAR(65471) TO W
           DISPLAY "CHAR-65471=" W
           COMPUTE R = FUNCTION ORD(FUNCTION CHAR(66))
           MOVE R TO R-E
           DISPLAY "RT66=" R-E
           MOVE S66 TO W
           COMPUTE R = FUNCTION ORD(W)
           MOVE R TO R-E
           DISPLAY "ORD-S66=" R-E
           IF W-B < W-A
               DISPLAY "B-LT-A=Y"
           ELSE
               DISPLAY "B-LT-A=N"
           END-IF
           MOVE HIGH-VALUE TO W
           COMPUTE R = FUNCTION ORD(W)
           MOVE R TO R-E
           DISPLAY "ORD-HV=" R-E
           MOVE LOW-VALUE TO W
           COMPUTE R = FUNCTION ORD(W)
           MOVE R TO R-E
           DISPLAY "ORD-LV=" R-E
           STOP RUN.
