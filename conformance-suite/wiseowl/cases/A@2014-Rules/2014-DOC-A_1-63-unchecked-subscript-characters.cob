      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-characters
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-SUBSCRIPT, the table of a record that a REDEFINES
      *>   clause or a CALL reaches. The occurrence out of range is no
      *>   storage: it reads as no character and as 0, a store is lost,
      *>   and no neighbouring item is read or changed, wherever the
      *>   occurrence would stand. A CALL passes a blank area, and a
      *>   store in the called program changes nothing here (kb/Work
      *>   PB8251).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63A2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 BEF PIC X(3) VALUE "xyz".
          05 E3 PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3) VALUE "uvw".
       01 R REDEFINES G PIC X(9).
       01 NG VALUE "123456789".
          05 NB PIC 9(3).
          05 N PIC 9 OCCURS 3 TIMES.
          05 NA PIC 9(3).
       01 NR REDEFINES NG PIC X(9).
       01 I PIC S99 VALUE 0.
       01 K PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO R (4:3).
           MOVE 0 TO I.
           DISPLAY "0 [" E3 (I) "] " N (I).
           MOVE -2 TO I.
           DISPLAY "-2 [" E3 (I) "] " N (I).
           MOVE 6 TO I.
           DISPLAY "6 [" E3 (I) "] " N (I).
           MOVE -4 TO I.
           DISPLAY "-4 [" E3 (I) "] " N (I).
           MOVE "#" TO E3 (I).
           MOVE 0 TO N (I).
           MOVE 7 TO I.
           MOVE N (I) TO K.
           DISPLAY "7 [" E3 (I) "] " K.
           MOVE "#" TO E3 (I).
           MOVE 0 TO N (I).
           DISPLAY "OUTSIDE " R " " NR.
           MOVE 0 TO I.
           MOVE "#" TO E3 (I).
           MOVE 0 TO N (I).
           MOVE 4 TO I.
           MOVE "#" TO E3 (I).
           MOVE 0 TO N (I).
           DISPLAY "INSIDE " R " " NR.
           MOVE 5 TO I.
           CALL "D14A63C2" USING E3 (I).
           DISPLAY "CALL " R.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63C2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING A.
       S-P.
           DISPLAY "ARGUMENT [" A "]".
           MOVE "S" TO A.
           GOBACK.
       END PROGRAM D14A63C2.
       END PROGRAM D14A63A2.
