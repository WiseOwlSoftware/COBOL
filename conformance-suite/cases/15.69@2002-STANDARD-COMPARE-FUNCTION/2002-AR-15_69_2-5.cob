      *>--- conformance-case
      *> id: 2002-AR-15_69_2-5
      *> rules: [2002-AR-15.69.2-5, 2014-AR-15.79.2-6,
      *>    2002-RV-15.69.3-2]
      *> accept: [2002, 2014]
      *> requires: [A.3-25, A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.69.2 AR5: "Argument-4, if specified, shall be a
      *> positive nonzero integer." Level 1 of the ordering table
      *> compares the base letters alone, so "a" and "A" are equal at
      *> it and differ when every level is compared (§2002:15.69.3
      *> RV1). Zero is an argument error, EC-ARGUMENT-FUNCTION
      *> (§2002:15.2), and also a level the table does not define,
      *> EC-ORDER-NOT-SUPPORTED (§2002:15.69.3 RV2); which of two
      *> exceptions is raised is undefined (§2002:14.5.12.1), so
      *> either is right, and a value without an exception is wrong.
      *> -1 is no positive integer either.
      *> §2014:15.79.2 AR6 is the same rule. Fails if only zero is
      *> refused and -1 compares at some level.
           >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
           >>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCLEVEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC S9 VALUE 1.
       01 R PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION
               EC-ORDER-NOT-SUPPORTED.
       H-P.
           DISPLAY "  RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           IF FUNCTION STANDARD-COMPARE ("a" "A" 1) = "="
               DISPLAY "LEVEL 1 OK"
           ELSE
               DISPLAY "LEVEL 1 WRONG"
           END-IF
           IF FUNCTION STANDARD-COMPARE ("a" "A") NOT = "="
               DISPLAY "ALL LEVELS OK"
           ELSE
               DISPLAY "ALL LEVELS WRONG"
           END-IF
           IF FUNCTION STANDARD-COMPARE ("a" "b" L) = "<"
               DISPLAY "LEVEL ITEM OK"
           ELSE
               DISPLAY "LEVEL ITEM WRONG"
           END-IF
           MOVE 0 TO L
           DISPLAY "LEVEL 0"
           MOVE FUNCTION STANDARD-COMPARE ("a" "A" L) TO R
           MOVE -1 TO L
           DISPLAY "LEVEL -1"
           MOVE FUNCTION STANDARD-COMPARE ("a" "A" L) TO R
           DISPLAY "END"
           STOP RUN.
