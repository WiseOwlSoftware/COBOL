      *>--- conformance-case
      *> id: inspect-operand-usage-control
      *> rules: [1985-SR-VI.6.18.3-1, 2002-SR-14.8.21.2-1,
      *>    2014-SR-14.9.21.2-1, SR-14.9.22.3-1, 1985-SR-VI.6.18.3-2,
      *>    2002-SR-14.8.21.2-2, 2014-SR-14.9.21.2-2, SR-14.9.22.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of the tests inspect-computational-...: the same
      *> program, where the item named is of usage display.
      *> D is 1213, set again before each statement: format 2, format 3
      *> (2 ones) and format 4 each give 2223.
      *> X is A1B1. One character stands before the first 1. Then the 1
      *> after the first 1 becomes 3, each 1 becomes 4, the A becomes
      *> 1, the B (1 of them) becomes 1, and each 1 becomes 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-G.
           05  D PIC 9(4) VALUE 1213.
       01  DB PIC 9(4) USAGE COMP VALUE 1213.
       01  X PIC X(4) VALUE "A1B1".
       01  DI PIC 9 VALUE 1.
       01  CO PIC 9 USAGE COMP VALUE 1.
       01  N PIC 9 VALUE 0.
       01  M PIC 9 VALUE 0.
       01  K PIC 9 VALUE 0.
       01  NE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT D REPLACING ALL "1" BY "2".
           DISPLAY D-G.
           MOVE 1213 TO D.
           INSPECT D TALLYING N FOR ALL "1" REPLACING ALL "1" BY "2"
           MOVE N TO NE.
           DISPLAY D-G " " NE.
           MOVE 1213 TO D.
           INSPECT D CONVERTING "1" TO "2".
           DISPLAY D-G.
           INSPECT X TALLYING M FOR CHARACTERS BEFORE INITIAL DI.
           MOVE M TO NE.
           DISPLAY NE.
           INSPECT X REPLACING ALL "1" BY "3" AFTER INITIAL DI.
           DISPLAY X.
           INSPECT X REPLACING ALL DI BY "4".
           DISPLAY X.
           INSPECT X REPLACING ALL "A" BY DI.
           DISPLAY X.
           INSPECT X TALLYING K FOR ALL "B" REPLACING ALL "B" BY DI.
           MOVE K TO NE.
           DISPLAY X " " NE.
           INSPECT X CONVERTING DI TO "5".
           DISPLAY X.
           STOP RUN.
