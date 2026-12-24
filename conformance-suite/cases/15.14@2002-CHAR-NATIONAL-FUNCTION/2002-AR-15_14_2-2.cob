      *>--- conformance-case
      *> id: 2002-AR-15_14_2-2
      *> rules: [2002-AR-15.14.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.14.2 AR2: "The value of argument-1 shall be greater
      *> than zero and less than or equal to the number of positions
      *> in the national program collating sequence." 1 and 3 give
      *> the characters the alphabet of literals puts there. How many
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
           ALPHABET NAT-SEQ FOR NATIONAL IS N"C" N"A" ALSO N"B" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(11) VALUE 1.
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
           IF FUNCTION CHAR-NATIONAL (I) = N"C"
               DISPLAY "ONE OK"
           ELSE
               DISPLAY "ONE WRONG"
           END-IF
           MOVE 3 TO I
           IF FUNCTION CHAR-NATIONAL (I) = N"D"
               DISPLAY "THREE OK"
           ELSE
               DISPLAY "THREE WRONG"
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
