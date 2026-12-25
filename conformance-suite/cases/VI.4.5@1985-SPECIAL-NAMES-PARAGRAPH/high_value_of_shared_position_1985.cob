      *>--- conformance-case
      *> id: high_value_of_shared_position_1985
      *> rules: [1985-GR-VI.4.5.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR5: HIGH-VALUE is the character with the
      *> highest ordinal position in the program collating sequence,
      *> "except when this figurative constant is specified as a
      *> literal in the SPECIAL-NAMES paragraph. If more than one
      *> character has the highest position in the program collating
      *> sequence, the last character specified is associated with the
      *> figurative constant HIGH-VALUE." AL gives every native
      *> character a position: all from the third on, then the first
      *> two together at the highest. HIGH-VALUE is the last one
      *> specified there, the second native character in one program
      *> and the first in the other. HIGH-VALUE inside the ALPHABET
      *> clause is the native highest character (GR7), so the range of
      *> the third to the highest is complete. Fails if HIGH-VALUE is
      *> the native highest character, or the first of the two, or if
      *> the literal is not the native one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85HVA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS 3 THRU HIGH-VALUE 1 ALSO 2
           CLASS FIRST-CHAR IS 1
           CLASS SECOND-CHAR IS 2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE HIGH-VALUE TO X.
           IF X IS FIRST-CHAR DISPLAY "A FIRST".
           IF X IS SECOND-CHAR DISPLAY "A SECOND".
           CALL "S85HVB".
           STOP RUN.
       END PROGRAM S85HVA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85HVB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS 3 THRU HIGH-VALUE 2 ALSO 1
           CLASS FIRST-CHAR IS 1
           CLASS SECOND-CHAR IS 2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE HIGH-VALUE TO X.
           IF X IS FIRST-CHAR DISPLAY "B FIRST".
           IF X IS SECOND-CHAR DISPLAY "B SECOND".
       LAST-P.
           EXIT PROGRAM.
       END PROGRAM S85HVB.
