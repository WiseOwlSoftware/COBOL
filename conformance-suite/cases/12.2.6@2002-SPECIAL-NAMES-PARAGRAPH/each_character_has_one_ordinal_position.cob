      *>--- conformance-case
      *> id: each_character_has_one_ordinal_position
      *> rules: [2002-GR-12.2.6.3-6]
      *> accept: [2002]
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.3 GR6: the implementor defines the order of
      *> the characters of the native sets, "associating each
      *> character with an ordinal position within the character
      *> set". Which character has which position is the
      *> implementor's; that the positions are counted from 1 and
      *> that each has its own character is not.
      *> LOW-VALUE is the character of the lowest position (GR9),
      *> so its ORD is 1. ORD of HIGH-VALUE is the number of
      *> positions; for each of them, ORD of CHAR of it is the
      *> position itself (§2002:15.13.3, §2002:15.57.3). The same
      *> for the national set.
      *> Fails if positions are counted from zero, or if two
      *> positions have one character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I PIC 9(9) BINARY.
       01  HIGHEST PIC 9(9) BINARY.
       01  WRONG PIC 9(9) BINARY VALUE 0.
       01  N PIC N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION ORD (LOW-VALUE) = 1
               DISPLAY "FIRST POSITION IS 1"
           ELSE
               DISPLAY "WRONG: FIRST POSITION IS 1"
           END-IF
           MOVE LOW-VALUE TO N
           IF FUNCTION ORD (N) = 1
               DISPLAY "FIRST NATIONAL POSITION IS 1"
           ELSE
               DISPLAY "WRONG: FIRST NATIONAL POSITION IS 1"
           END-IF
           COMPUTE HIGHEST = FUNCTION ORD (HIGH-VALUE)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > HIGHEST
               IF FUNCTION ORD (FUNCTION CHAR (I)) NOT = I
                   ADD 1 TO WRONG
               END-IF
           END-PERFORM
           IF WRONG = 0
               DISPLAY "EACH POSITION HAS ITS OWN CHARACTER"
           ELSE
               DISPLAY "WRONG: EACH POSITION HAS ITS OWN CHARACTER"
           END-IF
           MOVE HIGH-VALUE TO N
           COMPUTE HIGHEST = FUNCTION ORD (N)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > HIGHEST
               IF FUNCTION ORD (FUNCTION CHAR-NATIONAL (I)) NOT = I
                   ADD 1 TO WRONG
               END-IF
           END-PERFORM
           IF WRONG = 0
               DISPLAY "EACH NATIONAL POSITION TOO"
           ELSE
               DISPLAY "WRONG: EACH NATIONAL POSITION TOO"
           END-IF
           STOP RUN.
