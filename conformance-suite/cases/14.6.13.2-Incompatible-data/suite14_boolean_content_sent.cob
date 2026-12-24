      *>--- conformance-case
      *> id: suite14_boolean_content_sent
      *> rules: [GR-14.6.13.2-1, 2014-GR-14.6.12.2-1,
      *>    2002-GR-14.5.12.2-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.2 GR1: "When the content of a boolean sending
      *> item is referenced during the execution of a statement and the
      *> content of that sending operand would evaluate to false in a
      *> boolean class condition, the result of the reference is
      *> undefined and an EC-DATA-INCOMPATIBLE exception condition is
      *> set to exist, except in the following circumstances", the
      *> first of them "a sending item is referenced in a class
      *> condition".
      *> The boolean items B and C are each the whole of a group whose
      *> VALUE clause gives it four characters: 1201 and 1101. The
      *> class condition is true if the content "consists entirely of
      *> the boolean values '0' and '1'", and 2 is not one of them. For
      *> B: 1, the class condition is false and raises nothing; 2, a
      *> MOVE of B raises the condition; 3, a boolean expression raises
      *> it. For C none of the three does. The USE procedure resumes at
      *> the next statement, so no undefined result is used.
        >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BCSNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G VALUE "1201".
           05  B PIC 1(4) USAGE DISPLAY.
       01  H VALUE "1101".
           05  C PIC 1(4) USAGE DISPLAY.
       01  R PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       INC-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       INC-P.
           DISPLAY "   " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "1201"
           DISPLAY "CLASS CONDITION"
           IF B IS BOOLEAN
               DISPLAY "   BOOLEAN"
           ELSE
               DISPLAY "   NOT BOOLEAN"
           END-IF
           DISPLAY "MOVE"
           MOVE B TO R
           DISPLAY "EXPRESSION"
           COMPUTE R = B-NOT B
           DISPLAY "NEXT"
           DISPLAY "1101"
           DISPLAY "CLASS CONDITION"
           IF C IS BOOLEAN
               DISPLAY "   BOOLEAN"
           ELSE
               DISPLAY "   NOT BOOLEAN"
           END-IF
           DISPLAY "MOVE"
           MOVE C TO R
           DISPLAY "EXPRESSION"
           COMPUTE R = B-NOT C
           DISPLAY "NEXT"
           STOP RUN.
