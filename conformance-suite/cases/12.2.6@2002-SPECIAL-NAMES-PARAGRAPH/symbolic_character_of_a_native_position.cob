      *>--- conformance-case
      *> id: symbolic_character_of_a_native_position
      *> rules: [2002-GR-12.2.6.3-11, 2002-SR-12.2.6.2-16, 2002-SR-12.2.6.2-17]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.3 GR11: the value of a symbolic character is the
      *> character "at ordinal position integer-1 in the native
      *> alphanumeric character set", or with NATIONAL "at ordinal
      *> position integer-1 in the native national character set".
      *> Which character stands there is the implementor's. The CLASS
      *> clause names a character by the same position (§2002:12.2.6.3
      *> GR12), so that of position 5 is in the class of 5 and not in
      *> that of 66, in each of the two sets.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYMPOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS S5 IS 5 S66 IS 66
           SYMBOLIC CHARACTERS FOR NATIONAL T5 IS 5 T66 IS 66
           CLASS K5 IS 5
           CLASS K66 IS 66
           CLASS N5 FOR NATIONAL IS 5
           CLASS N66 FOR NATIONAL IS 66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       01 N PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE S5 TO X
           IF X IS K5 AND X IS NOT K66 DISPLAY "X 5"
           ELSE DISPLAY "X NOT 5" END-IF
           MOVE S66 TO X
           IF X IS K66 AND X IS NOT K5 DISPLAY "X 66"
           ELSE DISPLAY "X NOT 66" END-IF
           MOVE T5 TO N
           IF N IS N5 AND N IS NOT N66 DISPLAY "N 5"
           ELSE DISPLAY "N NOT 5" END-IF
           MOVE T66 TO N
           IF N IS N66 AND N IS NOT N5 DISPLAY "N 66"
           ELSE DISPLAY "N NOT 66" END-IF
           STOP RUN.
