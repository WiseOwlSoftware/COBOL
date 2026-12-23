      *>--- conformance-case
      *> id: pb8183_inspect_unsigned_as_alphanumeric
      *> rules: [GR-14.9.22.4-4, 2014-GR-14.9.21.3-4, 2002-GR-14.8.21.3-3,
      *>    1985-GR-VI.6.18.4-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> An unsigned numeric item "is inspected as though it had been
      *> redefined as alphanumeric" (1985:VI.6.18.4 GR3 b, 2002:14.8.21.3
      *> GR3 b, 2014:14.9.21.3 GR4 b, 2023:14.9.22.4 GR4 b): the
      *> characters it holds are counted and replaced as they are, digits
      *> or not, in the item and in every other operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8183U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U-AREA PIC X(5).
       01 U-GROUP REDEFINES U-AREA.
          05 U PIC 9(5).
       01 P-AREA PIC X(2).
       01 P-GROUP REDEFINES P-AREA.
          05 P PIC 9(2).
       01 X PIC X(6).
       01 K PIC 9(3).
       01 KX REDEFINES K PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE "  4 2" TO U-AREA.
           MOVE 0 TO K.
           INSPECT U TALLYING K FOR ALL SPACE.
           DISPLAY "SPACES " KX.
           INSPECT U REPLACING LEADING SPACE BY "0".
           DISPLAY "LEADING [" U-AREA "]".
           INSPECT U REPLACING ALL "4" BY "*".
           DISPLAY "STAR [" U-AREA "]".
           INSPECT U CONVERTING "* 2" TO "A9B".
           DISPLAY "CONVERTING [" U-AREA "]".
           MOVE "A " TO P-AREA.
           MOVE "1A A 2" TO X.
           MOVE 0 TO K.
           INSPECT X TALLYING K FOR ALL P REPLACING ALL P BY "xy".
           DISPLAY "PATTERN " KX " [" X "]".
           INSPECT X REPLACING ALL "xy" BY P.
           DISPLAY "REPLACEMENT [" X "]".
           STOP RUN.
