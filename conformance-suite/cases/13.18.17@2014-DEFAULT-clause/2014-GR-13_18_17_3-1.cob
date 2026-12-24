      *>--- conformance-case
      *> id: 2014-GR-13_18_17_3-1
      *> rules: [2014-GR-13.18.17.3-1, 2014-GR-14.9.46.3-1]
      *> accept: [2014]
      *> requires: [2014-A.3-9, 2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.17.3 GR1 (DEFAULT clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR1 b): a strongly-typed group of spaces takes its default; a
      *> group not all spaces does not; a group with a non-display
      *> subordinate does not, though the bytes of 8224 (X"2020") are
      *> spaces. GR1 c): a national group not all spaces
      *> does not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFCIRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 ST-A PIC XX.
          05 ST-B PIC XX.
       01 D-ST TYPE ST-T.
       01 D1 TYPE ST-T.
       01 D2 PIC X(4) VALUE "----".
       01 D3 PIC X(4) VALUE "----".
       01 D4 PIC N(4) VALUE N"----".
       01 S1 TYPE ST-T DEFAULT D-ST DESTINATION D1.
       01 IN2.
          05 G2 DEFAULT "ABCD" DESTINATION D2.
             10 G2A PIC XX.
             10 G2B PIC XX.
       01 IN3.
          05 G3 DEFAULT "ABCD" DESTINATION D3.
             10 G3A PIC XX.
             10 G3B PIC 9(4) USAGE BINARY.
       01 IN4.
          05 G4 GROUP-USAGE IS NATIONAL DEFAULT N"WXYZ"
                DESTINATION D4.
             10 G4A PIC NN.
             10 G4B PIC NN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO ST-A OF D-ST
           MOVE "CD" TO ST-B OF D-ST
           MOVE "--" TO ST-A OF D1 ST-B OF D1
           MOVE SPACES TO ST-A OF S1 ST-B OF S1
           MOVE "  " TO G2A
           MOVE "Q " TO G2B
           MOVE SPACES TO G3A
           MOVE 8224 TO G3B
           MOVE SPACES TO G4A
           MOVE N"Q " TO G4B
           VALIDATE S1
           VALIDATE IN2
           VALIDATE IN3
           VALIDATE IN4
           DISPLAY "[" ST-A OF D1 ST-B OF D1 "]"
           DISPLAY "[" D2 "]"
           DISPLAY "[" D3 (1:2) "]"
           DISPLAY "[" D4 "]"
           STOP RUN.
