      *>--- conformance-case
      *> id: 2002-GR-3_3-2
      *> rules: [2002-GR-3.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:3.3 GR2 (Conformance to this International Standard). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONFRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 123.
       01 B PIC 9(3) VALUE 0.
       01 X PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 7 TO A GIVING B
           DISPLAY B
           MOVE "AB" TO X
           DISPLAY "[" X "]"
           STOP RUN.
