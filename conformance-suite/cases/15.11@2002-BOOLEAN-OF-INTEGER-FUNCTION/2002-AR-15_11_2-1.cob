      *>--- conformance-case
      *> id: 2002-AR-15_11_2-1
      *> rules: [2002-AR-15.11.2-1, 2002-AR-15.11.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.11.2 AR1: "Argument-1 shall be a positive integer."
      *> AR2: "Argument-2 shall be a positive nonzero integer." 5 in
      *> 4 positions is 0101. An argument-1 of -1, and an argument-2
      *> of 0 or -3, do not meet the rules, and EC-ARGUMENT-FUNCTION
      *> is raised for each (§2002:15.2).
           >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOIBAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(3) VALUE 5.
       01 L PIC S9(3) VALUE 4.
       01 B PIC 1(8).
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
           IF FUNCTION BOOLEAN-OF-INTEGER (I L) = B"0101"
               DISPLAY "VALID OK"
           ELSE
               DISPLAY "VALID WRONG"
           END-IF
           MOVE -1 TO I
           MOVE 4 TO L
           DISPLAY "ARGUMENT-1 IS -1"
           MOVE FUNCTION BOOLEAN-OF-INTEGER (I L) TO B
           MOVE 5 TO I
           MOVE 0 TO L
           DISPLAY "ARGUMENT-2 IS 0"
           MOVE FUNCTION BOOLEAN-OF-INTEGER (I L) TO B
           MOVE 5 TO I
           MOVE -3 TO L
           DISPLAY "ARGUMENT-2 IS -3"
           MOVE FUNCTION BOOLEAN-OF-INTEGER (I L) TO B
           DISPLAY "END"
           STOP RUN.
