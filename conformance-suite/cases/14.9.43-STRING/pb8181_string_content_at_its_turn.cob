*>--- conformance-case
*> id: pb8181_string_content_at_its_turn
*> rules: [GR-14.9.43.4-8, GR-14.6.13.2-p2, GR-14.6.13.2-2, GR-14.6.13.2-1,
*>    2014-GR-14.9.39.3-8, 2002-GR-14.8.39.3-8, 2002-GR-14.5.12.2-p2,
*>    2014-GR-14.6.12.2-p2]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
      *> PB8181 - the content of a STRING sending operand is referenced at its own turn.
      *> 14.9.43.4 GR8 (2014 14.9.39.3 GR8, 2002 14.8.39.3 GR8) moves "no further data" once the
      *> position is below 1 or past identifier-3, so an operand after that point is not referenced,
      *> and 14.6.13.2 (2014 14.6.12.2, 2002 14.5.12.2) says "If the content of a sending operand is
      *> not referenced by a given execution of a statement, any incompatible data in that operand is
      *> not detected."  U1 to U7 have an operand that holds no digits, or no boolean values, and is
      *> never reached: no condition is raised.
      *> R1 to R3 reach such an operand: the condition is raised at its turn, after the characters of
      *> the operands before it were moved and the pointer was advanced (GR6), and RESUME abandons the
      *> rest of the statement.
      *> V1: identifier-3 is a receiving operand; its NOTE 2 says its content is not referenced.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8181.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "ABCDE".
       01 T PIC X(3).
       01 PT PIC 99.
       01 G PIC X(3).
       01 GN REDEFINES G.
          05 N PIC 9(3).
       01 H1 PIC X.
       01 H1N REDEFINES H1.
          05 N1 PIC 9.
       01 GB PIC X(3).
       01 GBR REDEFINES GB.
          05 B PIC 1(3) USAGE DISPLAY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       HP.
           DISPLAY "RAISED [" T "]".
           IF PT = 3 DISPLAY "POINTER IS 3".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "ABC" TO G GB.
           MOVE "Q" TO H1.
           MOVE 0 TO PT.
           DISPLAY "U1 POINTER 0".
           STRING N DELIMITED BY SIZE INTO T POINTER PT
               ON OVERFLOW DISPLAY "   OVERFLOW" END-STRING.
           DISPLAY "U2 POINTER PAST THE RECEIVER".
           MOVE 9 TO PT.
           STRING N DELIMITED BY SIZE INTO T POINTER PT
               ON OVERFLOW DISPLAY "   OVERFLOW" END-STRING.
           DISPLAY "U3 AFTER THE OVERFLOW".
           STRING X N DELIMITED BY SIZE INTO T
               ON OVERFLOW DISPLAY "   OVERFLOW [" T "]" END-STRING.
           DISPLAY "U4 DELIMITER OF AN UNREACHED SENDER".
           STRING X DELIMITED BY SIZE X DELIMITED BY N1 INTO T
               ON OVERFLOW DISPLAY "   OVERFLOW [" T "]" END-STRING.
           DISPLAY "U5 LITERAL DELIMITER".
           STRING X N DELIMITED BY "Z" INTO T
               ON OVERFLOW DISPLAY "   OVERFLOW [" T "]" END-STRING.
           DISPLAY "U6 RECEIVER EXACTLY FULL".
           STRING "XYZ" N DELIMITED BY SIZE INTO T
               ON OVERFLOW DISPLAY "   OVERFLOW [" T "]" END-STRING.
           DISPLAY "U7 BOOLEAN SENDER".
           STRING X B DELIMITED BY SIZE INTO T
               ON OVERFLOW DISPLAY "   OVERFLOW [" T "]" END-STRING.
           DISPLAY "R1 SECOND SENDER".
           MOVE SPACE TO T.
           MOVE 2 TO PT.
           STRING "Z" N DELIMITED BY SIZE INTO T POINTER PT
               ON OVERFLOW DISPLAY "   WRONG" NOT ON OVERFLOW DISPLAY "   WRONG"
           END-STRING.
           DISPLAY "R2 FIRST SENDER".
           MOVE SPACE TO T.
           MOVE 1 TO PT.
           STRING B DELIMITED BY SIZE INTO T POINTER PT.
           DISPLAY "R3 DELIMITER".
           STRING X DELIMITED BY N1 INTO T POINTER PT.
           IF PT = 1 DISPLAY "   POINTER IS 1".
           DISPLAY "V1 RECEIVER".
           STRING "12" DELIMITED BY SIZE INTO N.
           DISPLAY "   [" G "]".
           STOP RUN.
