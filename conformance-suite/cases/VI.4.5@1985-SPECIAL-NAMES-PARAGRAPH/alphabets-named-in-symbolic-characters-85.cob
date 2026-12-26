      *>--- conformance-case
      *> id: alphabets-named-in-symbolic-characters-85
      *> rules: [1985-GR-VI.4.5.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR4: an alphabet that the SYMBOLIC CHARACTERS
      *> clause names "specifies a character code set".
      *> GR4b: "If the NATIVE phrase is specified, the native character
      *> code set or native collating sequence is used." Position 2 of
      *> NAT is position 2 of the native set, the one that a clause
      *> without IN names (GR8), and not Y, the second character of the
      *> program collating sequence.
      *> GR4d5: the characters from literal-1 to literal-2 "are each
      *> assigned" "a successive ascending ordinal number in the
      *> character code set being specified". B, C and D stand next to
      *> each other in ASCII and in EBCDIC, so positions 1 to 5 of TH
      *> are X, B, C, D and A. Fails if B THRU D is one position (the
      *> second is B or D and the third A) or its two ends alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYMALPH8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "Z" "Y"
           ALPHABET NAT IS NATIVE
           ALPHABET TH IS "X" "B" THRU "D" "A"
           SYMBOLIC CHARACTERS P2 IS 2
           SYMBOLIC CHARACTERS P2N IS 2 IN NAT
           SYMBOLIC CHARACTERS S1 S2 S3 S4 S5
               ARE 1 2 3 4 5 IN TH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "1".
       01  X2 PIC X VALUE "2".
       01  SHOWN.
           05  C1 PIC X.
           05  C2 PIC X.
           05  C3 PIC X.
           05  C4 PIC X.
           05  C5 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE P2 TO X1.
           MOVE P2N TO X2.
           IF X1 = X2 AND X2 NOT = "Y"
               DISPLAY "NATIVE POSITION 2"
           ELSE
               DISPLAY "ANOTHER CHARACTER".
           MOVE S1 TO C1.
           MOVE S2 TO C2.
           MOVE S3 TO C3.
           MOVE S4 TO C4.
           MOVE S5 TO C5.
           DISPLAY "THROUGH " SHOWN.
           STOP RUN.
