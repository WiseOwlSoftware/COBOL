      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-23
      *> rules: [GR-13.18.63.4-28, 2002-GR-13.16.61.3-23,
      *>    2014-SR-13.18.63.2-32, 2014-GR-13.18.63.3-24]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR23 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.63.4 GR28 keeps the rule. Fails if one VALID entry
      *> replaces the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALUNION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-REC.
           05  W-CODE         PIC 99 VALUE 0.
               88  CODE-LOW   VALUES 1 THRU 3 VALID.
               88  CODE-SEVEN VALUE 7 VALID.
       01  W-STAT             PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON CONTENT
                   FOR W-CODE
               VALIDATE-STATUS IS "N" WHEN NO ERROR ON CONTENT
                   FOR W-CODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO W-CODE
           MOVE SPACE TO W-STAT
           VALIDATE W-REC
           DISPLAY "CODE 02 " W-STAT
           MOVE 7 TO W-CODE
           MOVE SPACE TO W-STAT
           VALIDATE W-REC
           DISPLAY "CODE 07 " W-STAT
           MOVE 5 TO W-CODE
           MOVE SPACE TO W-STAT
           VALIDATE W-REC
           DISPLAY "CODE 05 " W-STAT
           STOP RUN.
