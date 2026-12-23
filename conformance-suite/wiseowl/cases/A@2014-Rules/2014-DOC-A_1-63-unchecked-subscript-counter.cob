      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-counter
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-SUBSCRIPT, the sum counter of a repeating report
      *>   item. An occurrence out of range reads zero, and a store
      *>   into it is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63RC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "d14a63rc.dat".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01 I PIC S9.
       01 K PIC 9(3).
       01 A PIC 99 VALUE 11.
       01 B PIC 99 VALUE 22.
       REPORT SECTION.
       RD R CONTROL IS FINAL.
       01 DET TYPE DE LINE PLUS 1.
          05 CELL COLUMN 1 PIC 99 OCCURS 2 TIMES STEP 3
             SOURCE A B.
       01 CFF TYPE CF FINAL LINE PLUS 1.
          05 TOT COLUMN 1 PIC 999 OCCURS 2 TIMES STEP 4 SUM CELL.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DET.
           PERFORM SHOW VARYING I FROM -1 BY 1 UNTIL I > 4.
           MOVE 0 TO I.
           MOVE 7 TO TOT (I).
           MOVE 3 TO I.
           MOVE 7 TO TOT (I).
           ADD 7 TO TOT (I).
           DISPLAY "THEN".
           PERFORM SHOW VARYING I FROM 1 BY 1 UNTIL I > 3.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
       SHOW.
           MOVE TOT (I) TO K.
           DISPLAY I " " K.
