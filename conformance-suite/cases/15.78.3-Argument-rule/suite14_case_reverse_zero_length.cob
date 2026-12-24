*>--- conformance-case
*> id: suite14_case_reverse_zero_length
*> rules: [AR-15.78.3-1, AR-15.97.3-1, AR-15.57.3-1,
*>    2014-AR-15.53.2-1, 2014-AR-15.73.2-1, 2014-AR-15.90.2-1]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
      *> Argument-1 of REVERSE, UPPER-CASE and LOWER-CASE has at least
      *> one character position (§2014:15.53.2, 15.73.2, 15.90.2;
      *> §2023:15.57.3, 15.78.3, 15.97.3). A group that holds only a
      *> table with no occurrences is a zero-length item, so with
      *> checking on each reference raises EC-ARGUMENT-FUNCTION. With
      *> three occurrences each returns three characters.
      *> The result with checking off is the implementor's and is not
      *> shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CRZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01 V.
          05 E PIC X OCCURS 0 TO 5 DEPENDING ON CNT.
01  FN-LENGTH-E1 PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH (V) TO FN-LENGTH-E1
           DISPLAY "LEN=" FN-LENGTH-E1
           MOVE 3 TO CNT
           MOVE "ABC" TO V
           DISPLAY "REVERSE-THREE=[" FUNCTION REVERSE(V) "]"
           MOVE 3 TO CNT
           MOVE "abc" TO V
           DISPLAY "UPPER-CASE-THREE=[" FUNCTION UPPER-CASE(V) "]"
           MOVE 3 TO CNT
           MOVE "ABC" TO V
           DISPLAY "LOWER-CASE-THREE=[" FUNCTION LOWER-CASE(V) "]"
           CALL "S14CRZN"
           STOP RUN.
       END PROGRAM S14CRZL.

       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CRZN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01 V.
          05 E PIC X OCCURS 0 TO 5 DEPENDING ON CNT.
       01 R PIC X(5) VALUE "?????".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 0 TO CNT
           DISPLAY "REVERSE-ON"
           MOVE FUNCTION REVERSE(V) TO R
           MOVE 3 TO CNT
           MOVE "ABC" TO V
           MOVE FUNCTION REVERSE(V) TO R
           DISPLAY "REVERSE-ON-THREE=" R
           MOVE 0 TO CNT
           DISPLAY "UPPER-CASE-ON"
           MOVE FUNCTION UPPER-CASE(V) TO R
           MOVE 3 TO CNT
           MOVE "abc" TO V
           MOVE FUNCTION UPPER-CASE(V) TO R
           DISPLAY "UPPER-CASE-ON-THREE=" R
           MOVE 0 TO CNT
           DISPLAY "LOWER-CASE-ON"
           MOVE FUNCTION LOWER-CASE(V) TO R
           MOVE 3 TO CNT
           MOVE "ABC" TO V
           MOVE FUNCTION LOWER-CASE(V) TO R
           DISPLAY "LOWER-CASE-ON-THREE=" R
           GOBACK.
       END PROGRAM S14CRZN.
