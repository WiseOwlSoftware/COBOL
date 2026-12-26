      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-24
      *> rules: [GR-13.18.63.4-29, 2002-GR-13.16.61.3-24,
      *>    2014-GR-13.18.63-p1, 2014-GR-13.18.63.3-25,
      *>    2002-SR-13.16.61.2-27, 2014-SR-13.18.63.2-30,
      *>    SR-13.18.63.3-37]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR24 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.63.4 GR29 keeps the rule. Fails if one INVALID
      *> entry replaces the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALINV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  N             PIC 9.
               88  BAD-LOW   VALUES 1 THRU 2 INVALID.
               88  BAD-HIGH  VALUE 7 INVALID.
       01  STAT              PIC X
           VALIDATE-STATUS IS "E" WHEN ERROR ON CONTENT FOR N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO N
           MOVE SPACE TO STAT
           VALIDATE REC
           DISPLAY "N1 [" STAT "]"
           MOVE 5 TO N
           MOVE SPACE TO STAT
           VALIDATE REC
           DISPLAY "N5 [" STAT "]"
           MOVE 7 TO N
           MOVE SPACE TO STAT
           VALIDATE REC
           DISPLAY "N7 [" STAT "]"
           MOVE 2 TO N
           MOVE SPACE TO STAT
           VALIDATE REC
           DISPLAY "N2 [" STAT "]"
           STOP RUN.
