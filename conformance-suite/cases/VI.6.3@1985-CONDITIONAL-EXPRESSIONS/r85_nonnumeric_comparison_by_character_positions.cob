      *>--- conformance-case
      *> id: r85_nonnumeric_comparison_by_character_positions
      *> rules: [1985-GR-VI.6.3.1.1.2-L2.1, 1985-GR-VI.6.3.1.1.2-L2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.2 GRL2.1: "The first encountered pair of
      *> unequal characters is compared to determine their relative
      *> position in the collating sequence. The operand that contains
      *> the character that is positioned higher in the collating
      *> sequence is considered to be the greater operand."
      *> §1985:VI.6.3.1.1.2 GRL2.2: "If the operands are of unequal
      *> size, comparison proceeds as though the shorter operand were
      *> extended on the right by sufficient spaces to make the
      *> operands of equal size."
      *> The alphabet places C below B, B below A and A below the
      *> space, so CAB is below BCC by its first pair, whatever
      *> follows; BC and BC followed by a space are equal, and BC is
      *> greater than BCA, whose third character is below the space. The
      *> same two relations stand again with the shorter operand as the
      *> object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85E01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ALF.
       SPECIAL-NAMES.
           ALPHABET ALF IS "C" "B" "A" " ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X(3) VALUE "CAB".
       01  X2 PIC X(3) VALUE "BCC".
       01  X3 PIC X(3) VALUE "CAB".
       01  X4 PIC X(3) VALUE "CAA".
       01  X5 PIC X(3) VALUE "BC".
       01  X6 PIC X(2) VALUE "BC".
       01  X7 PIC X(3) VALUE "BCA".
       PROCEDURE DIVISION.
       M.
           IF X1 = X3 DISPLAY "EQUAL SIZE, ALL PAIRS EQUAL".
           IF X1 < X2 DISPLAY "THE FIRST PAIR DECIDES".
           IF X1 < X4 DISPLAY "THE THIRD PAIR DECIDES".
           IF X6 = X5 DISPLAY "THE SHORTER IS EXTENDED BY SPACES".
           IF X6 > X7 DISPLAY "THE SPACE DECIDES".
           IF X5 = X6 DISPLAY "THE SHORTER OBJECT IS EXTENDED".
           IF X7 < X6 DISPLAY "THE SPACE DECIDES FOR THE OBJECT".
           IF X1 > X2 OR X1 > X4 OR X1 NOT = X3 OR X6 NOT = X5
               OR X6 < X7 DISPLAY "WRONG".
           STOP RUN.
