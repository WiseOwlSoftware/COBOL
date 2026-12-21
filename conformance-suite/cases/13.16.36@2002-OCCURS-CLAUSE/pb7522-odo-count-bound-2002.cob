      *>--- conformance-case
      *> id: pb7522-odo-count-bound-2002
      *> rules: [2002-GR-13.16.36.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - the OCCURS DEPENDING ON object CNT(I) is read at
      *> each reference to the table, and its value "shall fall within the
      *> bounds from integer-1 through integer-2" (§2002:13.16.36.3 GR7),
      *> else EC-BOUND-ODO. With I = 1 the count is CNT(1) = 2, in range;
      *> with I = 2 it is CNT(2) = 9, outside 1 through 5, so the MOVE to
      *> the group raises EC-BOUND-ODO; the declarative shows it, and the
      *> fatal condition then ends the run unit.
       >>TURN EC-BOUND-ODO EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522OB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNTS.
          05 CNT PIC 9 OCCURS 2.
       01 I PIC 9 VALUE 1.
       01 G.
          05 E PIC X(3) OCCURS 1 TO 5 DEPENDING ON CNT (I).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ODO-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-ODO.
       ODO-PARA.
           DISPLAY "ODO " FUNCTION EXCEPTION-STATUS.
       SUB-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       SUB-PARA.
           DISPLAY "SUB " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 2 TO CNT (1)
           MOVE 9 TO CNT (2)
           MOVE "ABCDEF" TO G
           DISPLAY "I=1 [" G "]"
           MOVE 2 TO I
           MOVE SPACES TO G
           DISPLAY "NOT REACHED"
           STOP RUN.
