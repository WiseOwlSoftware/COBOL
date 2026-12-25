      *>--- conformance-case
      *> id: 2002-AR-15_14_2-2
      *> rules: [2002-AR-15.14.2-2, AR-15.16.3-2, 2014-AR-15.15.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> requires: [A.3-46, A.4.12]
      *>---
      *> §2002:15.14.2 AR2: "The value of argument-1 shall be greater
      *> than zero and less than or equal to the number of positions
      *> in the national program collating sequence." 66 and 68 give
      *> A and C, whose places in UCS-4 those are. How many
      *> positions there are is the implementor's: HIGH-VALUE is the
      *> character of the highest one, so its ordinal position, which
      *> ORD gives, is the last value allowed. Zero and one more than
      *> the last are argument errors, for which EC-ARGUMENT-FUNCTION
      *> is raised (§2002:15.2).
           >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(11) VALUE 66.
       01 LAST-POS PIC 9(11).
       01 NH PIC N(1) VALUE HIGH-VALUE.
       01 NR PIC N(1).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           IF FUNCTION CHAR-NATIONAL (I) = N"A"
               DISPLAY "FIRST OK"
           ELSE
               DISPLAY "FIRST WRONG"
           END-IF
           MOVE 68 TO I
           IF FUNCTION CHAR-NATIONAL (I) = N"C"
               DISPLAY "SECOND OK"
           ELSE
               DISPLAY "SECOND WRONG"
           END-IF
           COMPUTE LAST-POS = FUNCTION ORD (NH)
           IF FUNCTION CHAR-NATIONAL (LAST-POS) = NH
               DISPLAY "LAST POSITION OK"
           ELSE
               DISPLAY "LAST POSITION WRONG"
           END-IF
           DISPLAY "ZERO"
           MOVE 0 TO I
           MOVE FUNCTION CHAR-NATIONAL (I) TO NR
           DISPLAY "PAST THE LAST"
           COMPUTE I = LAST-POS + 1
           MOVE FUNCTION CHAR-NATIONAL (I) TO NR
           DISPLAY "END"
           STOP RUN.
