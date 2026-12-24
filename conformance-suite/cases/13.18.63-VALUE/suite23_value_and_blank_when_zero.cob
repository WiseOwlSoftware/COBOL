      *>--- conformance-case
      *> id: suite23_value_and_blank_when_zero
      *> rules: [SR-13.18.63.3-8, GR-13.18.63.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR8 and §2023:13.18.63.4 GR8: with an
      *> alphanumeric or a national literal BLANK WHEN ZERO "has no
      *> effect on initialization"; their notes: with a numeric
      *> literal, ZERO included, it has. INITIALIZE TO VALUE gives
      *> each item the same again; a MOVE of zero gives spaces.
      *> Fails if a zero written as text becomes spaces, or a numeric
      *> zero does not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23VBWZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99.9 BLANK WHEN ZERO VALUE "00.0".
       01  N PIC 99.9 USAGE NATIONAL BLANK WHEN ZERO VALUE N"00.0".
       01  Z PIC 99.9 BLANK WHEN ZERO VALUE 0.
       01  F PIC 99.9 BLANK WHEN ZERO VALUE ZERO.
       01  P PIC 99.9 BLANK WHEN ZERO VALUE 1.5.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM SHOW-P.
           MOVE 0 TO A N Z F P.
           DISPLAY "ZERO MOVED   [" A "]".
           IF N = N"    "
               DISPLAY "NATIONAL SPACES"
           ELSE
               DISPLAY "NATIONAL NOT SPACES"
           END-IF.
           INITIALIZE A N Z F P ALL TO VALUE.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           DISPLAY "ALPHANUMERIC [" A "]".
           IF N = N"00.0"
               DISPLAY "NATIONAL 00.0"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF.
           DISPLAY "NUMERIC      [" Z "][" F "][" P "]".
