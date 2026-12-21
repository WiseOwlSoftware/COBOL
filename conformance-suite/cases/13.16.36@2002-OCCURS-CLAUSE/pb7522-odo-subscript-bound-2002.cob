      *>--- conformance-case
      *> id: pb7522-odo-subscript-bound-2002
      *> rules: [2002-GR-13.16.36.3-7, 2002-GR-8.4.1.2.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - the subscript of the OCCURS DEPENDING ON object
      *> CNT(I) is evaluated, and range-tested (§2002:8.4.1.2.3 GR2,
      *> EC-BOUND-SUBSCRIPT), at each reference to the table
      *> (§2002:13.16.36.3 GR7) and nowhere else: I holds 9 when the
      *> program starts and while statements that do not reference the
      *> table run. The MOVE with I = 1 uses CNT(1) = 2; the MOVE with
      *> I = 9 raises EC-BOUND-SUBSCRIPT; the declarative shows it, and the
      *> fatal condition then ends the run unit.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522OS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNTS.
          05 CNT PIC 9 OCCURS 2.
       01 I PIC 9 VALUE 9.
       01 G.
          05 E PIC X(3) OCCURS 1 TO 5 DEPENDING ON CNT (I).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SUB-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       SUB-PARA.
           DISPLAY "SUB " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 2 TO CNT (1)
           MOVE 3 TO CNT (2)
           DISPLAY "START"
           MOVE 1 TO I
           MOVE "ABCDEF" TO G
           DISPLAY "I=1 [" G "]"
           MOVE 9 TO I
           MOVE SPACES TO G
           DISPLAY "NOT REACHED"
           STOP RUN.
