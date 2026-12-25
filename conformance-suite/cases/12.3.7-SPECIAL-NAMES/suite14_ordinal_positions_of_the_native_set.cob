      *>--- conformance-case
      *> id: suite14_ordinal_positions_of_the_native_set
      *> rules: [GR-12.3.7.4-6, 2014-GR-12.3.6.3-6, GR-12.3.7.4-12,
      *>    2014-GR-12.3.6.3-12, 2014-GR-12.3.6.3-11, GR-12.3.7.4-11, 2014-SR-12.3.6.2-16, SR-12.3.7.3-16, 2014-SR-12.3.6.2-17, SR-12.3.7.3-17]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.3 GR6: "The implementor shall define the order
      *> of characters within the native alphanumeric coded character
      *> set and the native national coded character set, associating
      *> each character with an ordinal position within the character
      *> set."
      *> Which character stands at a position is the implementor's.
      *> That one does, and the same one each time, is shown with two
      *> clauses that name a character by its position: a
      *> symbolic-character (§2014:12.3.6.3 GR11 b, c) and a class
      *> (§2014:12.3.6.3 GR12 a). The character of position 5 is in
      *> the class of position 5 and not in that of position 66.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ORDPS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS K5 IS 5
           CLASS K66 IS 66
           CLASS N5 FOR NATIONAL IS 5
           CLASS N66 FOR NATIONAL IS 66
           SYMBOLIC CHARACTERS S5 IS 5 S66 IS 66
           SYMBOLIC CHARACTERS FOR NATIONAL T5 IS 5 T66 IS 66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       01 N PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE S5 TO X
           IF X IS K5 AND X IS NOT K66 DISPLAY "X POSITION 5"
           ELSE DISPLAY "X NOT POSITION 5" END-IF
           MOVE S66 TO X
           IF X IS K66 AND X IS NOT K5 DISPLAY "X POSITION 66"
           ELSE DISPLAY "X NOT POSITION 66" END-IF
           MOVE T5 TO N
           IF N IS N5 AND N IS NOT N66 DISPLAY "N POSITION 5"
           ELSE DISPLAY "N NOT POSITION 5" END-IF
           MOVE T66 TO N
           IF N IS N66 AND N IS NOT N5 DISPLAY "N POSITION 66"
           ELSE DISPLAY "N NOT POSITION 66" END-IF
           STOP RUN.
