      *>--- conformance-case
      *> id: 2002-GR-14_6_5-p6
      *> rules: [2002-GR-14.6.5-p6, 2014-GR-14.7.5-p6]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.6.5 p6 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRMV.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 F1 PIC X(3) VALUE "ABC".
          05 F2 PIC 9(3) VALUE 0.
          05 F2X REDEFINES F2 PIC X(3).
          05 F3 PIC X(3) VALUE "XYZ".
       01 DST.
          05 F1 PIC X(3) VALUE "---".
          05 F2 PIC 9(3) VALUE 0.
          05 F3 PIC X(3) VALUE "---".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BAD-DATA SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       BAD-DATA-PARA.
           DISPLAY "EXCEPTION " F1 OF DST " " F3 OF DST
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           MOVE "A?C" TO F2X
           MOVE CORRESPONDING SRC TO DST
           DISPLAY "NO EXCEPTION"
           STOP RUN.
