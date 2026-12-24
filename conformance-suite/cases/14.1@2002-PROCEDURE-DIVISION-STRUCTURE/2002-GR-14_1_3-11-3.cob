      *>--- conformance-case
      *> id: 2002-GR-14_1_3-11-3
      *> rules: [2002-GR-14.1.3-8, 2002-GR-14.1.3-9,
      *>    2002-GR-14.1.3-11, 2014-GR-14.2.3-8, 2014-GR-14.2.3-9,
      *>    2014-GR-14.2.3-11]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A signed numeric argument whose formal parameter is seen as
      *> characters too. SIGN SEPARATE fixes the characters the item
      *> holds: the digits, and + or - in a position of its own;
      *> without the phrase they are the implementor's, which is what
      *> pb873_signed_argument_image_carried_formal shows.
      *> §2002:14.1.3 GR8: "If the argument is passed by reference,
      *> the activated runtime element operates as if the formal
      *> parameter occupies the same storage area as the argument."
      *> -12.34 is 001234- in the called program, and SUBTRACT 1
      *> changes the argument. GR9, by content, in a program
      *> activated with no program-specifier and no NESTED phrase:
      *> the "argument is moved to this allocated record without
      *> conversion", so the sign goes with it, and the argument
      *> stays as it was. GR11: "references to data-name-1 and to
      *> data-name-2 are resolved in accordance with their
      *> description in the linkage section": the same storage is a
      *> negative number as L-S and seven characters as L-X. (In
      *> 2014, §2014:14.2.3 GR8, GR9 and GR11.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC S9(4)V99 SIGN IS TRAILING SEPARATE VALUE -12.34.
       01 S-E PIC -(4)9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SGNARGS" USING BY REFERENCE S
           MOVE S TO S-E
           DISPLAY "AFTER REFERENCE " S-E
           CALL "SGNARGS" USING BY CONTENT S
           MOVE S TO S-E
           DISPLAY "AFTER CONTENT " S-E
           STOP RUN.
       END PROGRAM SGNARG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNARGS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-S PIC S9(4)V99 SIGN IS TRAILING SEPARATE.
       01 L-X REDEFINES L-S PIC X(7).
       PROCEDURE DIVISION USING L-S.
       MAIN-P.
           DISPLAY "FORMAL " L-X
           IF L-S < 0
               DISPLAY "NEGATIVE"
           ELSE
               DISPLAY "NOT NEGATIVE"
           END-IF
           SUBTRACT 1 FROM L-S
           DISPLAY "CHANGED " L-X
           EXIT PROGRAM.
       END PROGRAM SGNARGS.
