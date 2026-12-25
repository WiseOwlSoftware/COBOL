      *>--- conformance-case
      *> id: suite14_high_value_of_shared_position
      *> rules: [GR-12.3.7.4-8, 2014-GR-12.3.6.3-8, 2002-GR-12.2.6.3-8,
      *>    GR-12.3.7.4-7, 2002-GR-12.2.6.3-12, 2002-GR-12.2.6.3-7,
      *>    GR-12.3.7.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.3 GR8: "the last character specified is associated
      *> with the figurative constant HIGH-VALUE"
      *> AL gives every native character a position: all from the third
      *> on, then the first two together at the highest. HIGH-VALUE is
      *> the last one specified there, the second native character in
      *> one program and the first in the other. HIGH-VALUE inside the
      *> ALPHABET clause is the native highest character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4VBXUB.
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
           MOVE HIGH-VALUE TO X
           IF X IS FIRST-CHAR DISPLAY "OUTER FIRST" END-IF
           IF X IS SECOND-CHAR DISPLAY "OUTER SECOND" END-IF
           CALL "W4VBXUB2"
           STOP RUN.
       END PROGRAM W4VBXUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4VBXUB2.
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
           MOVE HIGH-VALUE TO X
           IF X IS FIRST-CHAR DISPLAY "INNER FIRST" END-IF
           IF X IS SECOND-CHAR DISPLAY "INNER SECOND" END-IF
           EXIT PROGRAM.
       END PROGRAM W4VBXUB2.
