      *>--- conformance-case
      *> id: move_length_once_and_zero_length_sender
      *> rules: [2002-GR-14.8.24.3-1, 2014-GR-14.9.24.3-1,
      *>    GR-14.9.25.4-1, 2002-GR-14.8.24.3-2, 2014-GR-14.9.24.3-4,
      *>    2002-GR-13.16.36.3-8, 2014-GR-13.18.38.3-8,
      *>    GR-13.18.38.4-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR1: "The length of the data item referenced
      *> by identifier-1 is evaluated only once, immediately before
      *> the data is moved to the first of the receiving operands"
      *> and "If identifier-1 is a zero-length item, it is as if
      *> literal-1 were specified as the figurative constant SPACE."
      *> §2014:14.9.24.3 GR1 and §2023:14.9.25.4 GR1 take a
      *> zero-length literal instead, which their GR2 treats as
      *> SPACE.
      *> G holds six characters while N is 6. The first receiver is N
      *> itself, which becomes 2; a length evaluated again for W
      *> would move two characters only. Z has no character while NZ
      *> is 0, so TK is filled with spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVLEN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 6.
       01 G.
          02 TE PIC X OCCURS 1 TO 9 TIMES DEPENDING ON N.
       01 W PIC X(9) VALUE ALL "?".
       01 NZ PIC 9 VALUE 0.
       01 Z.
          02 ZE PIC X OCCURS 0 TO 5 TIMES DEPENDING ON NZ.
       01 TK PIC X(3) VALUE "XYZ".
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "2ABCDE" TO G
           MOVE G TO N W
           MOVE N TO E
           DISPLAY "N" E " W [" W "]"
           MOVE Z TO TK
           DISPLAY "TK [" TK "]"
           STOP RUN.
